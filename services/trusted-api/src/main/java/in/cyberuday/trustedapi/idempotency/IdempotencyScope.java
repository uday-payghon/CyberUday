package in.cyberuday.trustedapi.idempotency;

import in.cyberuday.trustedapi.auth.AuthenticationState;

/** Scope derives exclusively from verified server-side identity. */
public record IdempotencyScope(AuthenticationState identityType, String actorIdentity) {
    public IdempotencyScope {
        if (identityType == null || identityType == AuthenticationState.UNAUTHENTICATED
                || actorIdentity == null || actorIdentity.isBlank() || actorIdentity.length() > 128) {
            throw new IllegalArgumentException("Idempotency scope is invalid.");
        }
    }

    public static IdempotencyScope from(RequestSecurityContext context) {
        return new IdempotencyScope(context.identityType(), context.verifiedActorIdentity());
    }
}
