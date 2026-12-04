package in.cyberuday.trustedapi.idempotency;

import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import java.time.Instant;
import java.util.Optional;

/** Immutable request metadata built only after authentication has been verified. */
public record RequestSecurityContext(
        String correlationId,
        AuthenticationState identityType,
        String verifiedActorIdentity,
        Instant receivedAt,
        Optional<IdempotencyKey> idempotencyKey
) {
    public RequestSecurityContext {
        if (correlationId == null || !correlationId.matches("[0-9a-fA-F-]{36}")
                || identityType == null || identityType == AuthenticationState.UNAUTHENTICATED
                || verifiedActorIdentity == null || verifiedActorIdentity.isBlank()
                || verifiedActorIdentity.length() > 128 || receivedAt == null || idempotencyKey == null) {
            throw new IllegalArgumentException("Request security context is invalid.");
        }
        idempotencyKey = java.util.Objects.requireNonNull(idempotencyKey, "idempotencyKey");
    }

    public static RequestSecurityContext authenticated(
            AuthenticationContext authentication, String correlationId, Instant receivedAt
    ) {
        if (authentication == null || authentication.state() == AuthenticationState.UNAUTHENTICATED) {
            throw new IllegalArgumentException("Verified authentication is required.");
        }
        return new RequestSecurityContext(correlationId, authentication.state(), authentication.uid(), receivedAt,
                Optional.empty());
    }

    public RequestSecurityContext withIdempotencyKey(String rawKey) {
        if (rawKey == null) {
            throw new IllegalArgumentException("Idempotency key is required.");
        }
        return new RequestSecurityContext(correlationId, identityType, verifiedActorIdentity, receivedAt,
                Optional.of(new IdempotencyKey(rawKey)));
    }
}
