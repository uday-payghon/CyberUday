package in.cyberuday.trustedapi.idempotency;

/** Atomic reservation boundary; production persistence is intentionally not provided. */
public interface IdempotencyStore {
    IdempotencyOutcome reserve(IdempotencyScope scope, IdempotencyKey key, RequestFingerprint fingerprint);
}
