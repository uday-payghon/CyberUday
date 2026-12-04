package in.cyberuday.trustedapi.auth;

import java.time.Instant;

/** Immutable, verifier-derived service identity. It intentionally has no client claims. */
public record BackendIdentity(
        String serviceName,
        BackendIdentityType identityType,
        String environment,
        Instant issuedAt,
        Instant expiresAt
) {
    public BackendIdentity {
        if (serviceName == null || serviceName.isBlank() || identityType != BackendIdentityType.BACKEND
                || environment == null || environment.isBlank() || issuedAt == null || expiresAt == null
                || !expiresAt.isAfter(issuedAt)) {
            throw new IllegalArgumentException("Backend identity is incomplete.");
        }
    }
}
