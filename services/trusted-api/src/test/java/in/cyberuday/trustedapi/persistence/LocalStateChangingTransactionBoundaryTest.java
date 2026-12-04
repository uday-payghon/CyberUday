package in.cyberuday.trustedapi.persistence;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import in.cyberuday.trustedapi.auth.TrustedRole;
import in.cyberuday.trustedapi.idempotency.RequestFingerprint;
import in.cyberuday.trustedapi.idempotency.RequestSecurityContext;
import java.time.Instant;
import java.util.Set;
import org.junit.jupiter.api.Test;

class LocalStateChangingTransactionBoundaryTest {

    @Test
    void firstMutationAndExactReplayHaveDeterministicResults() {
        LocalStateChangingOperationRepository repository = new LocalStateChangingOperationRepository();
        LocalStateChangingTransactionBoundary boundary = new LocalStateChangingTransactionBoundary(repository);
        RequestSecurityContext request = request("local-staff", "123e4567-e89b-42d3-a456-426614174000");

        TransactionResult first = boundary.execute(request, fingerprint("PROFILE_NOTE"));
        TransactionResult replay = boundary.execute(request, fingerprint("PROFILE_NOTE"));

        assertEquals(TransactionResult.Outcome.CREATED, first.outcome());
        assertTrue(first.mutated());
        assertEquals(TransactionResult.Outcome.DUPLICATE, replay.outcome());
        assertFalse(replay.mutated());
        assertEquals(1, repository.mutationCount());
    }

    @Test
    void conflictingKeyDoesNotCreateAnotherMutation() {
        LocalStateChangingOperationRepository repository = new LocalStateChangingOperationRepository();
        LocalStateChangingTransactionBoundary boundary = new LocalStateChangingTransactionBoundary(repository);
        RequestSecurityContext request = request("local-staff", "223e4567-e89b-42d3-a456-426614174000");

        boundary.execute(request, fingerprint("PROFILE_NOTE"));
        TransactionResult conflict = boundary.execute(request, fingerprint("PROFILE_FLAG"));

        assertEquals(TransactionResult.Outcome.CONFLICT, conflict.outcome());
        assertFalse(conflict.mutated());
        assertEquals(1, repository.mutationCount());
    }

    @Test
    void failedMutationClearsReservationAndLeavesNoMutation() {
        LocalStateChangingOperationRepository repository = new LocalStateChangingOperationRepository();
        LocalStateChangingTransactionBoundary boundary = new LocalStateChangingTransactionBoundary(repository);
        RequestSecurityContext request = request("local-staff", "323e4567-e89b-42d3-a456-426614174000");
        repository.failNextCreate();

        TransactionResult failure = boundary.execute(request, fingerprint("PROFILE_NOTE"));
        TransactionResult retry = boundary.execute(request, fingerprint("PROFILE_NOTE"));

        assertEquals(TransactionResult.Outcome.FAILURE, failure.outcome());
        assertFalse(failure.mutated());
        assertEquals(TransactionResult.Outcome.CREATED, retry.outcome());
        assertTrue(retry.mutated());
        assertEquals(1, repository.mutationCount());
    }

    @Test
    void scopesRemainIsolatedForDifferentTrustedActors() {
        LocalStateChangingOperationRepository repository = new LocalStateChangingOperationRepository();
        LocalStateChangingTransactionBoundary boundary = new LocalStateChangingTransactionBoundary(repository);
        String key = "423e4567-e89b-42d3-a456-426614174000";

        TransactionResult first = boundary.execute(request("local-staff", key), fingerprint("PROFILE_NOTE"));
        TransactionResult second = boundary.execute(request("local-other-staff", key), fingerprint("PROFILE_NOTE"));

        assertEquals(TransactionResult.Outcome.CREATED, first.outcome());
        assertEquals(TransactionResult.Outcome.CREATED, second.outcome());
        assertEquals(2, repository.mutationCount());
    }

    private RequestSecurityContext request(String actor, String idempotencyKey) {
        Instant now = Instant.now();
        AuthenticationContext authentication = new AuthenticationContext(actor, AuthenticationState.AUTHENTICATED_STAFF,
                Set.of(TrustedRole.CITIZEN, TrustedRole.STAFF), now.minusSeconds(1), now.plusSeconds(60));
        return RequestSecurityContext.authenticated(authentication, "12345678-1234-4234-8234-123456789abc", now)
                .withIdempotencyKey(idempotencyKey);
    }

    private RequestFingerprint fingerprint(String operation) {
        return RequestFingerprint.forOperation("local-staff-configuration", "REVIEW", operation);
    }
}
