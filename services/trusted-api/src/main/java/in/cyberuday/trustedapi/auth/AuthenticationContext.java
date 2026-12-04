package in.cyberuday.trustedapi.auth;

import java.time.Instant;
import java.util.Set;

/** Immutable, token-derived context. It intentionally excludes raw token material. */
public record AuthenticationContext(
        String uid,
        AuthenticationState state,
        Set<TrustedRole> roles,
        Instant issuedAt,
        Instant expiresAt
) {
    public AuthenticationContext {
        if (uid == null || uid.isBlank() || state == null || roles == null || issuedAt == null || expiresAt == null) {
            throw new IllegalArgumentException("Authentication context is incomplete.");
        }
        roles = Set.copyOf(roles);
    }

    public static AuthenticationContext from(VerifiedIdentity identity) {
        Set<TrustedRole> roles = resolveRoles(identity.claims());
        AuthenticationState state = roles.contains(TrustedRole.EXTERNAL_REVIEWER)
                ? AuthenticationState.AUTHENTICATED_EXTERNAL_REVIEWER
                : roles.contains(TrustedRole.STAFF)
                ? AuthenticationState.AUTHENTICATED_STAFF
                : AuthenticationState.AUTHENTICATED_CITIZEN;
        return new AuthenticationContext(identity.uid(), state, roles, identity.issuedAt(), identity.expiresAt());
    }

    public static AuthenticationContext from(BackendIdentity identity) {
        return new AuthenticationContext(
                "backend:" + identity.serviceName(),
                AuthenticationState.AUTHENTICATED_BACKEND,
                Set.of(TrustedRole.BACKEND),
                identity.issuedAt(),
                identity.expiresAt());
    }

    private static Set<TrustedRole> resolveRoles(Set<String> claims) {
        if (claims.contains("local-fixture-external-reviewer") && !claims.contains("staff")) {
            return Set.of(TrustedRole.EXTERNAL_REVIEWER);
        }
        if (claims.contains("staff")) {
            return Set.of(TrustedRole.CITIZEN, TrustedRole.STAFF);
        }
        return Set.of(TrustedRole.CITIZEN);
    }
}
