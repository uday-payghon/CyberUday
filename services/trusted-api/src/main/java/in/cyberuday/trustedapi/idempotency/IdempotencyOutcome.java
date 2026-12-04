package in.cyberuday.trustedapi.idempotency;

public enum IdempotencyOutcome {
    NEW,
    DUPLICATE_SAME_REQUEST,
    CONFLICTING_REQUEST,
    STORE_UNAVAILABLE
}
