package in.cyberuday.trustedapi.idempotency;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;

/** Fingerprints only bounded, allowlisted operation metadata; never request content. */
public record RequestFingerprint(String value) {
    public RequestFingerprint {
        if (value == null || !value.matches("[0-9a-f]{64}")) {
            throw new IllegalArgumentException("Request fingerprint is invalid.");
        }
    }

    public static RequestFingerprint forOperation(String resourceId, String action, String operation) {
        if (!boundedToken(resourceId) || !boundedToken(action) || !boundedToken(operation)) {
            throw new IllegalArgumentException("Operation metadata is invalid.");
        }
        String descriptor = resourceId + "\n" + action + "\n" + operation;
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(descriptor.getBytes(StandardCharsets.UTF_8));
            return new RequestFingerprint(HexFormat.of().formatHex(digest));
        } catch (NoSuchAlgorithmException exception) {
            throw new IllegalStateException("SHA-256 is unavailable.", exception);
        }
    }

    private static boolean boundedToken(String value) {
        return value != null && value.matches("[A-Za-z0-9_-]{1,64}");
    }
}
