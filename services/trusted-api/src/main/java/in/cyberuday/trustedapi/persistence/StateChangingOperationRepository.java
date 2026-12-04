package in.cyberuday.trustedapi.persistence;

import in.cyberuday.trustedapi.idempotency.RequestFingerprint;

/**
 * Server-side persistence boundary for a protected state-changing operation.
 * Durable database implementations are intentionally deferred.
 */
public interface StateChangingOperationRepository {

    MutationRecord create(RequestFingerprint fingerprint);

    void rollback(MutationRecord record);

    record MutationRecord(long sequence) {
        public MutationRecord {
            if (sequence < 1) {
                throw new IllegalArgumentException("Mutation record is invalid.");
            }
        }
    }
}
