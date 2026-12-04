package in.cyberuday.trustedapi.idempotency;

/** Opaque client-supplied deduplication key; it never conveys identity or authority. */
public record IdempotencyKey(String value) {
    private static final String UUID_FORMAT = "(?i)[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}";

    public IdempotencyKey {
        if (value == null || value.length() != 36 || !value.matches(UUID_FORMAT)) {
            throw new IllegalArgumentException("Idempotency key is missing or invalid.");
        }
    }
}
