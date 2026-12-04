package in.cyberuday.trustedapi.persistence;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import in.cyberuday.trustedapi.audit.AuditActorType;
import in.cyberuday.trustedapi.audit.AuthorizationAuditEvent;
import in.cyberuday.trustedapi.audit.AuthorizationAuditEventType;
import in.cyberuday.trustedapi.audit.AuthorizationAuditRecorder;
import in.cyberuday.trustedapi.audit.AuthorizationAuditWriter;
import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import in.cyberuday.trustedapi.auth.TrustedRole;
import in.cyberuday.trustedapi.authorization.AccessPolicy;
import in.cyberuday.trustedapi.authorization.AuthorizationAction;
import in.cyberuday.trustedapi.authorization.AuthorizationDecision;
import in.cyberuday.trustedapi.authorization.AuthorizationGuard;
import in.cyberuday.trustedapi.authorization.AuthorizationPurpose;
import in.cyberuday.trustedapi.authorization.AuthorizationRequest;
import in.cyberuday.trustedapi.authorization.AuthorizationResource;
import in.cyberuday.trustedapi.authorization.DataSensitivity;
import in.cyberuday.trustedapi.authorization.TrustedResourceMetadata;
import in.cyberuday.trustedapi.idempotency.RequestFingerprint;
import in.cyberuday.trustedapi.idempotency.RequestSecurityContext;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.support.TransactionOperations;

/**
 * Opt-in real PostgreSQL validation. It runs only with explicit disposable
 * database environment values; ordinary Maven validation never contacts a database.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.NONE)
@ActiveProfiles({"local", "postgres-local"})
@EnabledIfEnvironmentVariable(named = "CYBER_UDAY_TRUSTED_API_POSTGRES_URL", matches = ".+")
class PostgresPersistenceIntegrationTest {
    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Autowired
    private StateChangingTransactionBoundary transactions;

    @Autowired
    private AuthorizationAuditWriter auditWriter;

    @Autowired
    private TransactionOperations transactionOperations;

    @BeforeEach
    void resetDisposableDatabase() {
        jdbcTemplate.execute("TRUNCATE TABLE trusted_api_authorization_audit_event, "
                + "trusted_api_test_mutation, trusted_api_idempotency RESTART IDENTITY");
    }

    @AfterEach
    void clearDisposableDatabase() {
        resetDisposableDatabase();
    }

    @Test
    void firstRequestReplayConflictAndActorIsolationUseDurableTables() {
        String key = UUID.randomUUID().toString();
        RequestFingerprint first = fingerprint("FIRST");

        TransactionResult created = transactions.execute(request("actor-one", key), first);
        TransactionResult replay = transactions.execute(request("actor-one", key), first);
        TransactionResult conflict = transactions.execute(request("actor-one", key), fingerprint("CONFLICT"));
        TransactionResult independent = transactions.execute(request("actor-two", key), first);

        assertEquals(TransactionResult.Outcome.CREATED, created.outcome());
        assertTrue(created.mutated());
        assertEquals(TransactionResult.Outcome.DUPLICATE, replay.outcome());
        assertFalse(replay.mutated());
        assertEquals(TransactionResult.Outcome.CONFLICT, conflict.outcome());
        assertFalse(conflict.mutated());
        assertEquals(TransactionResult.Outcome.CREATED, independent.outcome());
        assertEquals(2, count("trusted_api_test_mutation"));
        assertEquals(2, count("trusted_api_idempotency"));
    }

    @Test
    void concurrentDuplicateRequestsCreateOnlyOneMutation() throws Exception {
        String key = UUID.randomUUID().toString();
        RequestFingerprint fingerprint = fingerprint("CONCURRENT");
        CountDownLatch ready = new CountDownLatch(2);
        CountDownLatch start = new CountDownLatch(1);
        ExecutorService executor = Executors.newFixedThreadPool(2);
        try {
            List<Future<TransactionResult>> results = List.of(
                    executor.submit(() -> executeWhenStarted(ready, start, request("actor-one", key), fingerprint)),
                    executor.submit(() -> executeWhenStarted(ready, start, request("actor-one", key), fingerprint)));
            ready.await();
            start.countDown();

            List<TransactionResult.Outcome> outcomes = List.of(results.get(0).get().outcome(), results.get(1).get().outcome());
            assertTrue(outcomes.contains(TransactionResult.Outcome.CREATED));
            assertTrue(outcomes.contains(TransactionResult.Outcome.DUPLICATE));
            assertEquals(1, count("trusted_api_test_mutation"));
            assertEquals(1, count("trusted_api_idempotency"));
        } finally {
            executor.shutdownNow();
        }
    }

    @Test
    void mutationFailureRollsBackReservationAndMutation() {
        StateChangingOperationRepository failingRepository = new StateChangingOperationRepository() {
            @Override
            public MutationRecord create(RequestFingerprint fingerprint) {
                throw new IllegalStateException("simulated mutation failure");
            }

            @Override
            public void rollback(MutationRecord record) {
                // No record exists after the simulated failure.
            }
        };
        PostgresStateChangingTransactionBoundary failingBoundary = new PostgresStateChangingTransactionBoundary(
                jdbcTemplate, failingRepository, transactionOperations);

        TransactionResult result = failingBoundary.execute(
                request("actor-one", UUID.randomUUID().toString()), fingerprint("ROLLBACK"));

        assertEquals(TransactionResult.Outcome.FAILURE, result.outcome());
        assertFalse(result.mutated());
        assertEquals(0, count("trusted_api_test_mutation"));
        assertEquals(0, count("trusted_api_idempotency"));
    }

    @Test
    void allowAndDenyEventsPersistAndAuditFailureDoesNotGrantAccess() {
        auditWriter.append(auditEvent(AuthorizationDecision.Outcome.ALLOW, null));
        auditWriter.append(auditEvent(
                AuthorizationDecision.Outcome.DENY, AuthorizationDecision.Reason.OWNERSHIP_MISMATCH));
        assertEquals(2, count("trusted_api_authorization_audit_event"));
        assertEquals(1, jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM trusted_api_authorization_audit_event "
                        + "WHERE decision = 'DENY' AND denial_reason = 'OWNERSHIP_MISMATCH'",
                Integer.class));

        int persistedBeforeFailure = count("trusted_api_authorization_audit_event");
        AuthorizationGuard guard = new AuthorizationGuard(
                new in.cyberuday.trustedapi.authorization.AuthorizationPolicyEvaluator(),
                new AuthorizationAuditRecorder(event -> { throw new IllegalStateException("simulated audit failure"); }));
        guard.requireAllowed(allowedRequest(),
                in.cyberuday.trustedapi.audit.AuthorizationAuditContext.forTrustedResource("profile-1"));

        assertEquals(persistedBeforeFailure, count("trusted_api_authorization_audit_event"));
    }

    private TransactionResult executeWhenStarted(
            CountDownLatch ready,
            CountDownLatch start,
            RequestSecurityContext request,
            RequestFingerprint fingerprint
    ) throws InterruptedException {
        ready.countDown();
        start.await();
        return transactions.execute(request, fingerprint);
    }

    private int count(String table) {
        Integer count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM " + table, Integer.class);
        return count == null ? 0 : count;
    }

    private RequestSecurityContext request(String actor, String key) {
        Instant now = Instant.now();
        AuthenticationContext authentication = new AuthenticationContext(
                actor, AuthenticationState.AUTHENTICATED_STAFF, Set.of(TrustedRole.CITIZEN, TrustedRole.STAFF),
                now.minusSeconds(1), now.plusSeconds(60));
        return RequestSecurityContext.authenticated(authentication, UUID.randomUUID().toString(), now)
                .withIdempotencyKey(key);
    }

    private RequestFingerprint fingerprint(String operation) {
        return RequestFingerprint.forOperation("test-resource", "REVIEW", operation);
    }

    private AuthorizationAuditEvent auditEvent(
            AuthorizationDecision.Outcome outcome,
            AuthorizationDecision.Reason denialReason
    ) {
        boolean allowed = outcome == AuthorizationDecision.Outcome.ALLOW;
        return new AuthorizationAuditEvent(
                UUID.randomUUID().toString(), allowed ? AuthorizationAuditEventType.AUTHORIZATION_ALLOWED
                        : AuthorizationAuditEventType.AUTHORIZATION_DENIED,
                Instant.now(), AuditActorType.CITIZEN, "actor-one", TrustedRole.CITIZEN,
                AuthorizationResource.USER_PROFILE, "profile-1", AuthorizationAction.READ,
                AuthorizationPurpose.SELF_SERVICE, DataSensitivity.LOW, outcome, denialReason,
                UUID.randomUUID().toString());
    }

    private AuthorizationRequest allowedRequest() {
        Instant now = Instant.now();
        AuthenticationContext authentication = new AuthenticationContext(
                "actor-one", AuthenticationState.AUTHENTICATED_CITIZEN, Set.of(TrustedRole.CITIZEN),
                now.minusSeconds(1), now.plusSeconds(60));
        return new AuthorizationRequest(
                authentication, AuthorizationResource.USER_PROFILE, AuthorizationAction.READ, AccessPolicy.OWNER_ONLY,
                TrustedResourceMetadata.fromTrustedSource(
                        "actor-one", "integration-test", null, DataSensitivity.LOW,
                        AuthorizationPurpose.SELF_SERVICE, false, false),
                AuthorizationPurpose.SELF_SERVICE);
    }
}
