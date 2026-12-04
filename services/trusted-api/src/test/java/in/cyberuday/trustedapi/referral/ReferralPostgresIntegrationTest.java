package in.cyberuday.trustedapi.referral;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import com.fasterxml.jackson.databind.ObjectMapper;
import in.cyberuday.trustedapi.audit.AuthorizationAuditRecorder;
import in.cyberuday.trustedapi.auth.*;
import in.cyberuday.trustedapi.authorization.*;
import in.cyberuday.trustedapi.idempotency.RequestSecurityContext;
import in.cyberuday.trustedapi.persistence.StateChangingTransactionBoundary;
import in.cyberuday.trustedapi.persistence.TransactionResult;
import java.time.Instant;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.Supplier;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.http.MediaType;

/** Runs only with an explicit isolated localhost database accepted by the existing validator. */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles({"local", "postgres-local", "referrals-local"})
@EnabledIfEnvironmentVariable(named="CYBER_UDAY_TRUSTED_API_POSTGRES_URL", matches=".+")
class ReferralPostgresIntegrationTest {
    private static final UUID CASE = UUID.fromString("10000000-0000-4000-8000-000000000001");
    private static final UUID OTHER_CASE = UUID.fromString("10000000-0000-4000-8000-000000000002");
    private static final UUID TEAM = UUID.fromString("20000000-0000-4000-8000-000000000001");
    private static final UUID CELL = UUID.fromString("20000000-0000-4000-8000-000000000002");
    private static final UUID OTHER_ORG = UUID.fromString("20000000-0000-4000-8000-000000000003");
    private static final UUID EVIDENCE = UUID.fromString("30000000-0000-4000-8000-000000000001");
    @Autowired JdbcTemplate jdbc;
    @Autowired ReferralService service;
    @Autowired AuthorizationGuard guard;
    @Autowired StateChangingTransactionBoundary transactions;
    @Autowired PostgresReferralRepository repository;
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;

    @BeforeEach void seedDisposableTestDatabaseOnly() {
        jdbc.execute("TRUNCATE trusted_local_passkey, trusted_referral_activity, trusted_referral, trusted_referral_grant, "
                + "trusted_referral_incident, trusted_api_idempotency, trusted_api_authorization_audit_event, "
                + "trusted_organization_membership, trusted_principal");
        incident(CASE, "PARTIAL"); incident(OTHER_CASE, "NOT_CONFIGURED");
        grant("local-staff", CASE, TEAM, "TEAM"); grant("local-reviewer", CASE, CELL, "EXTERNAL_REVIEWER");
        grant("other-staff", OTHER_CASE, TEAM, "TEAM");
        grant("local-unassigned-staff", CASE, OTHER_ORG, "TEAM");
    }

    private void incident(UUID id, String analysis) {
        jdbc.update("INSERT INTO trusted_referral_incident (incident_id, team_organization, receiving_organization, "
                + "analysis_status, severity, priority, evidence_references) VALUES (?, ?, ?, ?, 'UNKNOWN', 'URGENT', ARRAY[?]::uuid[])",
                id, TEAM, CELL, analysis, EVIDENCE);
    }
    private void grant(String actor, UUID incident, UUID org, String role) {
        jdbc.update("INSERT INTO trusted_principal (principal_uid,state,provenance) VALUES (?,'ACTIVE',?) ON CONFLICT DO NOTHING", actor, UUID.randomUUID());
        jdbc.update("INSERT INTO trusted_organization_membership (principal_uid,organization_id,operational_role,state,provenance) "
                + "VALUES (?,?,?,'ACTIVE',?) ON CONFLICT DO NOTHING", actor, org, role, UUID.randomUUID());
        jdbc.update("INSERT INTO trusted_referral_grant (actor_uid,incident_id,organization_id,actor_type,state,provenance) "
                + "VALUES (?,?,?,?,'ACTIVE',?)", actor, incident, org, role, UUID.randomUUID());
    }
    private AuthenticationContext actor(String uid, boolean reviewer) {
        return new AuthenticationContext(uid, reviewer ? AuthenticationState.AUTHENTICATED_EXTERNAL_REVIEWER : AuthenticationState.AUTHENTICATED_STAFF,
                Set.of(reviewer ? TrustedRole.EXTERNAL_REVIEWER : TrustedRole.STAFF), Instant.now().minusSeconds(5), Instant.now().plusSeconds(300));
    }
    private AuthenticationContext team() { return actor("local-staff", false); }
    private AuthenticationContext reviewer() { return actor("local-reviewer", true); }
    private RequestSecurityContext request(AuthenticationContext actor, String key) {
        return RequestSecurityContext.authenticated(actor, UUID.randomUUID().toString(), Instant.now()).withIdempotencyKey(key);
    }
    private RequestSecurityContext request(AuthenticationContext actor) { return request(actor, UUID.randomUUID().toString()); }
    private Referral create() { return service.create(team(), request(team()), CASE); }
    private int count(String table) { return jdbc.queryForObject("SELECT COUNT(*) FROM " + table, Integer.class); }

    @Test void fullHttpWorkflowPersistsStatusSafeActivityAndAuthorizationAudit() throws Exception {
        String key = UUID.randomUUID().toString();
        String body = "{\"incidentId\":\"" + CASE + "\",\"severity\":\"LOW\",\"ownerUid\":\"forged\",\"receivingOrganization\":\"forged\"}";
        String created = mvc.perform(post("/api/referrals").header("Authorization", "Bearer local-test-staff-token")
                .header("Idempotency-Key", key).contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isOk()).andExpect(jsonPath("$.analysisStatus").value("PARTIAL"))
                .andExpect(jsonPath("$.severity").value("UNKNOWN")).andExpect(jsonPath("$.priority").value("URGENT"))
                .andExpect(jsonPath("$.receivingOrganization").value(CELL.toString()))
                .andReturn().getResponse().getContentAsString();
        String id = json.readTree(created).get("referralId").asText();
        mvc.perform(get("/api/referrals").header("Authorization", "Bearer local-test-reviewer-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$[0].referralId").value(id));
        httpAction(id, "local-test-reviewer-token", "START_REVIEW", 1).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("UNDER_REVIEW"));
        httpAction(id, "local-test-reviewer-token", "REQUEST_INFORMATION", 2).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("INFORMATION_REQUESTED"));
        httpAction(id, "local-test-staff-token", "RECORD_RESPONSE", 3).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("RESPONSE_RECORDED"));
        mvc.perform(get("/api/referrals/"+id+"/activity").header("Authorization", "Bearer local-test-staff-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.length()").value(4))
                .andExpect(jsonPath("$[0].action").value("RECORD_RESPONSE"));
        assertEquals(4, count("trusted_referral_activity"));
        assertTrue(jdbc.queryForObject("SELECT COUNT(*) FROM trusted_api_authorization_audit_event WHERE actor_type='EXTERNAL_REVIEWER' AND decision='ALLOW'", Integer.class) > 0);
    }
    private org.springframework.test.web.servlet.ResultActions httpAction(String id, String token, String action, int version) throws Exception {
        return mvc.perform(post("/api/referrals/"+id+"/actions").header("Authorization", "Bearer "+token)
                .header("Idempotency-Key", UUID.randomUUID().toString()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"action\":\""+action+"\",\"expectedVersion\":"+version+"}"));
    }

    @Test void duplicateKeysReplaysAndUniqueIncidentCannotDoubleCreate() {
        var req = request(team());
        var first = service.create(team(), req, CASE);
        assertEquals(first.referralId(), service.create(team(), req, CASE).referralId());
        assertEquals(1, count("trusted_referral")); assertEquals(1, count("trusted_referral_activity"));
        var duplicate = assertThrows(ReferralService.OperationException.class, () -> service.create(team(), request(team()), CASE));
        assertEquals(TransactionResult.Outcome.CONFLICT, duplicate.outcome());
        incident(UUID.fromString("10000000-0000-4000-8000-000000000003"), "UNKNOWN");
        UUID third = UUID.fromString("10000000-0000-4000-8000-000000000003");
        grant("local-staff", third, TEAM, "TEAM");
        assertEquals(TransactionResult.Outcome.CONFLICT,
                assertThrows(ReferralService.OperationException.class, () -> service.create(team(), req, third)).outcome());
        assertEquals(1, count("trusted_api_idempotency"));
    }

    @Test void citizensWrongOrganizationCrossCaseMissingMetadataAndForgedHeadersAreDenied() throws Exception {
        var ref = create();
        var foreign = service.create(actor("other-staff", false), request(actor("other-staff", false)), OTHER_CASE);
        mvc.perform(get("/api/referrals").header("Authorization", "Bearer local-test-staff-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.length()").value(1));
        for (String token : List.of("local-test-citizen-token", "local-test-unassigned-staff-token")) {
            mvc.perform(get("/api/referrals/"+ref.referralId()).header("Authorization", "Bearer "+token)
                    .header("X-Role", "STAFF").header("X-Organization", TEAM).header("X-Owner-Uid", "local-staff"))
                    .andExpect(status().isForbidden());
        }
        for (String token : List.of("local-test-staff-token", "local-test-reviewer-token")) {
            mvc.perform(get("/api/referrals/"+foreign.referralId()).header("Authorization", "Bearer "+token)).andExpect(status().isForbidden());
            mvc.perform(get("/api/referrals/"+UUID.randomUUID()).header("Authorization", "Bearer "+token)).andExpect(status().isForbidden());
        }
        mvc.perform(post("/api/referrals").header("Authorization", "Bearer local-test-citizen-token")
                .header("Idempotency-Key", UUID.randomUUID()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"incidentId\":\""+CASE+"\",\"role\":\"STAFF\",\"ownerUid\":\"local-staff\"}"))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/referrals")).andExpect(status().isUnauthorized());
        assertEquals(2, count("trusted_referral"));
        assertTrue(jdbc.queryForObject("SELECT COUNT(*) FROM trusted_api_authorization_audit_event WHERE decision='DENY'", Integer.class) > 0);
    }

    @Test void roleSpecificActionsAndInvalidTransitionsFailWithoutMutating() throws Exception {
        var ref = create(); String id = ref.referralId().toString();
        httpAction(id, "local-test-staff-token", "START_REVIEW", 1).andExpect(status().isForbidden());
        httpAction(id, "local-test-reviewer-token", "RECORD_RESPONSE", 1).andExpect(status().isForbidden());
        httpAction(id, "local-test-reviewer-token", "REQUEST_INFORMATION", 1).andExpect(status().isConflict());
        assertEquals(1, repository.find(ref.referralId()).orElseThrow().workflowVersion());
        assertEquals(1, count("trusted_api_idempotency"));
        assertEquals(1, count("trusted_referral_activity"));
    }

    @Test void concurrentDuplicateSubmissionsHaveOneDurableMutation() throws Exception {
        var req = request(team());
        var results = concurrently(() -> service.create(team(), req, CASE));
        assertEquals(results.getFirst().referralId(), results.getLast().referralId());
        assertEquals(1, count("trusted_referral")); assertEquals(1, count("trusted_api_idempotency"));
        assertEquals(1, count("trusted_referral_activity"));
    }

    @Test void concurrentVersionsHaveOneWinnerAndReplayDoesNotRepeatMutation() throws Exception {
        var ref = create(); var successes = new AtomicInteger(); var conflicts = new AtomicInteger();
        concurrently(() -> {
            try { service.change(reviewer(), request(reviewer()), ref.referralId(), Referral.Action.START_REVIEW, 1); successes.incrementAndGet(); }
            catch (ReferralService.OperationException e) { assertEquals(TransactionResult.Outcome.CONFLICT, e.outcome()); conflicts.incrementAndGet(); }
            return true;
        });
        assertEquals(1, successes.get()); assertEquals(1, conflicts.get());
        assertEquals(2, repository.find(ref.referralId()).orElseThrow().workflowVersion());
        var req = request(reviewer());
        service.change(reviewer(), req, ref.referralId(), Referral.Action.REQUEST_INFORMATION, 2);
        service.change(reviewer(), req, ref.referralId(), Referral.Action.REQUEST_INFORMATION, 2);
        assertEquals(3, count("trusted_referral_activity"));
        assertEquals(3, repository.find(ref.referralId()).orElseThrow().workflowVersion());
    }

    private <T> List<T> concurrently(Supplier<T> work) throws Exception {
        try (var pool = Executors.newFixedThreadPool(2)) {
            var ready = new CountDownLatch(2); var start = new CountDownLatch(1);
            Callable<T> task = () -> { ready.countDown(); assertTrue(start.await(10, TimeUnit.SECONDS)); return work.get(); };
            var a = pool.submit(task); var b = pool.submit(task);
            assertTrue(ready.await(10, TimeUnit.SECONDS)); start.countDown();
            return List.of(a.get(20, TimeUnit.SECONDS), b.get(20, TimeUnit.SECONDS));
        }
    }

    private ReferralService failingService() {
        return new ReferralService(new PostgresReferralRepository(jdbc) {
            @Override protected void appendActivity(UUID id, Referral.Action action, String actor, String correlation) {
                super.appendActivity(id, action, actor, correlation);
                throw new IllegalStateException("Simulated failure after all writes.");
            }
        }, guard, transactions);
    }

    @Test void creationFailureRollsBackReferralActivityAndReservationAndAllowsRetry() {
        var req = request(team());
        assertEquals(TransactionResult.Outcome.FAILURE,
                assertThrows(ReferralService.OperationException.class, () -> failingService().create(team(), req, CASE)).outcome());
        assertEquals(0, count("trusted_referral")); assertEquals(0, count("trusted_referral_activity"));
        assertEquals(0, count("trusted_api_idempotency"));
        service.create(team(), req, CASE);
        assertEquals(1, count("trusted_referral"));
    }

    @Test void aLostReservationCannotCommitCallbackMutations() {
        var req = request(team());
        var fingerprint = in.cyberuday.trustedapi.idempotency.RequestFingerprint.forOperation(CASE.toString(), "CREATE", "REFERRAL_V1");
        var result = transactions.execute(req, fingerprint, () -> {
            String id = repository.create(CASE, team().uid(), req.correlationId());
            jdbc.update("DELETE FROM trusted_api_idempotency WHERE actor_identity=?", team().uid());
            return id;
        });
        assertEquals(TransactionResult.Outcome.FAILURE, result.outcome());
        assertEquals(0, count("trusted_referral"));
        assertEquals(0, count("trusted_referral_activity"));
        assertEquals(0, count("trusted_api_idempotency"));
    }

    @Test void transitionFailureRollsBackStatusVersionHistoryAndReservation() {
        var ref = create(); var req = request(reviewer());
        assertThrows(ReferralService.OperationException.class,
                () -> failingService().change(reviewer(), req, ref.referralId(), Referral.Action.START_REVIEW, 1));
        var current = repository.find(ref.referralId()).orElseThrow();
        assertEquals(Referral.Status.SUBMITTED, current.status()); assertEquals(1, current.workflowVersion());
        assertEquals(1, count("trusted_referral_activity")); assertEquals(1, count("trusted_api_idempotency"));
        service.change(reviewer(), req, ref.referralId(), Referral.Action.START_REVIEW, 1);
    }

    @Test void silentlySuppressedActivityWriteCannotReportSuccessfulMutation() {
        jdbc.execute("CREATE FUNCTION s41_skip_activity() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RETURN NULL; END $$");
        jdbc.execute("CREATE TRIGGER s41_skip_activity BEFORE INSERT ON trusted_referral_activity FOR EACH ROW EXECUTE FUNCTION s41_skip_activity()");
        try {
            assertEquals(TransactionResult.Outcome.FAILURE,
                    assertThrows(ReferralService.OperationException.class, () -> create()).outcome());
            assertEquals(0, count("trusted_referral"));
            assertEquals(0, count("trusted_referral_activity"));
            assertEquals(0, count("trusted_api_idempotency"));
        } finally {
            jdbc.execute("DROP TRIGGER s41_skip_activity ON trusted_referral_activity");
            jdbc.execute("DROP FUNCTION s41_skip_activity()");
        }
    }

    @Test void revocationAndWrongReviewerOrganizationDenyEvenAnExactReplay() {
        var req = request(team()); var ref = service.create(team(), req, CASE);
        jdbc.update("DELETE FROM trusted_referral_grant WHERE actor_uid='local-staff'");
        assertThrows(AuthorizationDeniedException.class, () -> service.create(team(), req, CASE));
        jdbc.update("UPDATE trusted_referral_grant SET organization_id=? WHERE actor_uid='local-reviewer'", OTHER_ORG);
        assertThrows(AuthorizationDeniedException.class, () -> service.read(reviewer(), ref.referralId(), UUID.randomUUID().toString()));
        assertEquals(1, count("trusted_referral"));
    }

    @Test void everyUncertaintyStatusAndOpaqueEvidenceSnapshotPersistsUnchanged() {
        for (var status : Referral.AnalysisStatus.values()) {
            var id = UUID.randomUUID(); incident(id, status.name()); grant("local-staff", id, TEAM, "TEAM");
            var ref = service.create(team(), request(team()), id);
            assertEquals(status, ref.analysisStatus()); assertEquals(Referral.Severity.UNKNOWN, ref.severity());
            assertEquals(Referral.Priority.URGENT, ref.priority()); assertEquals(List.of(EVIDENCE), ref.evidenceReferences());
        }
        assertThrows(DataAccessException.class, () -> jdbc.update("UPDATE trusted_referral_incident SET evidence_references=array_fill(?::uuid, ARRAY[17]) WHERE incident_id=?", EVIDENCE, CASE));
        assertThrows(DataAccessException.class, () -> jdbc.update("UPDATE trusted_referral_incident SET evidence_references=ARRAY['https://invalid.example']::uuid[] WHERE incident_id=?", CASE));
        assertThrows(DataAccessException.class, () -> jdbc.update("UPDATE trusted_referral_incident SET severity='LOW' WHERE incident_id=?", CASE));
    }

    @Test void auditFailureNeverGrantsDeniedAccessAndDoesNotFalselyPersistAnObservation() {
        var recorder = new AuthorizationAuditRecorder(event -> { throw new IllegalStateException("Simulated writer failure"); });
        var auditedService = new ReferralService(repository, new AuthorizationGuard(new AuthorizationPolicyEvaluator(), recorder), transactions);
        var citizen = new AuthenticationContext("local-citizen", AuthenticationState.AUTHENTICATED_CITIZEN, Set.of(TrustedRole.CITIZEN),
                Instant.now().minusSeconds(1), Instant.now().plusSeconds(60));
        assertThrows(AuthorizationDeniedException.class, () -> auditedService.create(citizen, request(citizen), CASE));
        assertEquals(0, count("trusted_referral"));
        auditedService.create(team(), request(team()), CASE);
        assertEquals(0, count("trusted_api_authorization_audit_event"));
        assertEquals(1, count("trusted_referral_activity"));
    }

    @Test void invalidHttpInputDoesNotEchoContentOrCreateReservations() throws Exception {
        mvc.perform(post("/api/referrals").header("Authorization", "Bearer local-test-staff-token")
                .contentType(MediaType.APPLICATION_JSON).content("{\"incidentId\":\"not-an-opaque-id\"}"))
                .andExpect(status().isBadRequest()).andExpect(content().json("{\"error\":\"invalid_request\"}"));
        mvc.perform(post("/api/referrals").header("Authorization", "Bearer local-test-staff-token")
                .contentType(MediaType.APPLICATION_JSON).content("{\"incidentId\":\""+CASE+"\"}"))
                .andExpect(status().isBadRequest());
        assertEquals(0, count("trusted_api_idempotency"));
    }
}
