package in.cyberuday.trustedapi.idempotency;

import static org.junit.jupiter.api.Assertions.assertEquals;
import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import in.cyberuday.trustedapi.auth.TrustedRole;
import in.cyberuday.trustedapi.persistence.LocalStateChangingOperationRepository;
import in.cyberuday.trustedapi.persistence.LocalStateChangingTransactionBoundary;
import in.cyberuday.trustedapi.persistence.TransactionResult;
import java.time.Instant;
import java.util.Set;
import org.junit.jupiter.api.Test;

class LocalIdempotentTestOperationTest {

    @Test
    void storeFailureNeverExecutesOperation() {
        LocalStateChangingOperationRepository repository = new LocalStateChangingOperationRepository();
        repository.failNextCreate();
        LocalIdempotentTestOperation operation = new LocalIdempotentTestOperation(
                new LocalStateChangingTransactionBoundary(repository));
        RequestSecurityContext context = requestContext("223e4567-e89b-42d3-a456-426614174000");

        LocalIdempotentTestOperation.Result result = operation.execute(
                context, fingerprint("PROFILE_NOTE"));

        assertEquals(TransactionResult.Outcome.FAILURE, result.outcome());
        assertEquals(false, result.executed());
        assertEquals(0, result.totalExecutions());
    }

    @Test
    void localStoreIsBoundedAndDifferentiatesDuplicateAndConflict() {
        LocalStateChangingOperationRepository repository = new LocalStateChangingOperationRepository();
        LocalIdempotentTestOperation operation = new LocalIdempotentTestOperation(
                new LocalStateChangingTransactionBoundary(repository));
        RequestSecurityContext context = requestContext("323e4567-e89b-42d3-a456-426614174000");

        assertEquals(TransactionResult.Outcome.CREATED, operation.execute(context, fingerprint("PROFILE_NOTE")).outcome());
        assertEquals(TransactionResult.Outcome.DUPLICATE, operation.execute(context, fingerprint("PROFILE_NOTE")).outcome());
        assertEquals(TransactionResult.Outcome.CONFLICT, operation.execute(context, fingerprint("PROFILE_FLAG")).outcome());
    }

    private RequestSecurityContext requestContext(String key) {
        Instant now = Instant.now();
        AuthenticationContext auth = new AuthenticationContext(
                "local-staff", AuthenticationState.AUTHENTICATED_STAFF,
                Set.of(TrustedRole.CITIZEN, TrustedRole.STAFF), now.minusSeconds(1), now.plusSeconds(60));
        return RequestSecurityContext.authenticated(auth, "12345678-1234-4234-8234-123456789abc", now)
                .withIdempotencyKey(key);
    }

    private RequestFingerprint fingerprint(String operation) {
        return RequestFingerprint.forOperation("local-staff-configuration", "REVIEW", operation);
    }
}
