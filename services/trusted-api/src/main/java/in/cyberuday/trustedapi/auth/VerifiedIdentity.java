package in.cyberuday.trustedapi.auth;

import java.time.Instant;
import java.util.Set;

public record VerifiedIdentity(
        String uid,
        Set<String> claims,
        Instant issuedAt,
        Instant expiresAt
) {
    public VerifiedIdentity {
        if (uid == null || uid.isBlank() || claims == null || issuedAt == null || expiresAt == null) {
            throw new IllegalArgumentException("Verified identity is incomplete.");
        }
        if (!expiresAt.isAfter(issuedAt)) {
            throw new IllegalArgumentException("Verified identity has invalid token timing.");
        }
        claims = Set.copyOf(claims);
    }
}
