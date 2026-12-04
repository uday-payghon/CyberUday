package in.cyberuday.trustedapi.persistence;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doReturn;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import in.cyberuday.trustedapi.auth.TrustedRole;
import in.cyberuday.trustedapi.idempotency.RequestFingerprint;
import in.cyberuday.trustedapi.idempotency.RequestSecurityContext;
import java.time.Instant;
import java.util.Set;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.support.SimpleTransactionStatus;
import org.springframework.transaction.support.TransactionCallback;
import org.springframework.transaction.support.TransactionOperations;

class PostgresStateChangingTransactionBoundaryTest {
    private final JdbcTemplate jdbcTemplate = org.mockito.Mockito.mock(JdbcTemplate.class);
    private final StateChangingOperationRepository repository = org.mockito.Mockito.mock(StateChangingOperationRepository.class);
    private final TransactionOperations transactions = new TransactionOperations() {
        @Override
        public <T> T execute(TransactionCallback<T> callback) {
            return callback.doInTransaction(new SimpleTransactionStatus());
        }
    };

    @Test
    void newlyReservedRequestCreatesOneMutation() {
        RequestFingerprint fingerprint = fingerprint("PROFILE_NOTE");
        doReturn(1).when(jdbcTemplate).update(anyString(), any(), any(), any(), any());
        when(repository.create(fingerprint)).thenReturn(new StateChangingOperationRepository.MutationRecord(1));

        TransactionResult result = boundary().execute(request("123e4567-e89b-42d3-a456-426614174000"), fingerprint);

        assertEquals(TransactionResult.Outcome.CREATED, result.outcome());
        assertTrue(result.mutated());
        verify(repository).create(fingerprint);
    }

    @Test
    void exactReplayDoesNotCreateAnotherMutation() {
        RequestFingerprint fingerprint = fingerprint("PROFILE_NOTE");
        doReturn(0).when(jdbcTemplate).update(anyString(), any(), any(), any(), any());
        when(jdbcTemplate.queryForObject(anyString(), eq(String.class), any(), any(), any()))
                .thenReturn(fingerprint.value());

        TransactionResult result = boundary().execute(request("223e4567-e89b-42d3-a456-426614174000"), fingerprint);

        assertEquals(TransactionResult.Outcome.DUPLICATE, result.outcome());
        assertFalse(result.mutated());
        verify(repository, org.mockito.Mockito.never()).create(any());
    }

    @Test
    void conflictingFingerprintDoesNotCreateMutation() {
        doReturn(0).when(jdbcTemplate).update(anyString(), any(), any(), any(), any());
        when(jdbcTemplate.queryForObject(anyString(), eq(String.class), any(), any(), any()))
                .thenReturn(fingerprint("PROFILE_FLAG").value());

        TransactionResult result = boundary().execute(
                request("323e4567-e89b-42d3-a456-426614174000"), fingerprint("PROFILE_NOTE"));

        assertEquals(TransactionResult.Outcome.CONFLICT, result.outcome());
        assertFalse(result.mutated());
        verify(repository, org.mockito.Mockito.never()).create(any());
    }

    @Test
    void failedMutationEscapesTransactionAndReturnsFailure() {
        RequestFingerprint fingerprint = fingerprint("PROFILE_NOTE");
        doReturn(1).when(jdbcTemplate).update(anyString(), any(), any(), any(), any());
        when(repository.create(fingerprint)).thenThrow(new IllegalStateException("simulated mutation failure"));

        TransactionResult result = boundary().execute(request("423e4567-e89b-42d3-a456-426614174000"), fingerprint);

        assertEquals(TransactionResult.Outcome.FAILURE, result.outcome());
        assertFalse(result.mutated());
    }

    private PostgresStateChangingTransactionBoundary boundary() {
        return new PostgresStateChangingTransactionBoundary(jdbcTemplate, repository, transactions);
    }

    private RequestSecurityContext request(String idempotencyKey) {
        Instant now = Instant.now();
        AuthenticationContext authentication = new AuthenticationContext("local-staff",
                AuthenticationState.AUTHENTICATED_STAFF, Set.of(TrustedRole.CITIZEN, TrustedRole.STAFF),
                now.minusSeconds(1), now.plusSeconds(60));
        return RequestSecurityContext.authenticated(authentication, "12345678-1234-4234-8234-123456789abc", now)
                .withIdempotencyKey(idempotencyKey);
    }

    private RequestFingerprint fingerprint(String operation) {
        return RequestFingerprint.forOperation("local-staff-configuration", "REVIEW", operation);
    }
}
