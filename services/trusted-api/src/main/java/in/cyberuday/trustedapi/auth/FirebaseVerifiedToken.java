package in.cyberuday.trustedapi.auth;

import java.time.Instant;
import java.util.Map;

/** Token data returned only after Firebase Admin SDK verification succeeds. */
public record FirebaseVerifiedToken(
        String uid,
        Map<String, Object> claims,
        Instant issuedAt,
        Instant expiresAt
) {
    public FirebaseVerifiedToken {
        if (uid == null || uid.isBlank() || claims == null || issuedAt == null || expiresAt == null) {
            throw new IllegalArgumentException("Firebase verified token is incomplete.");
        }
        claims = Map.copyOf(claims);
    }
}
