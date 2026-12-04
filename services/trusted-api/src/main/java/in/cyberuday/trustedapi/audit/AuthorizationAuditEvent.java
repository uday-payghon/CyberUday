package in.cyberuday.trustedapi.audit;

import in.cyberuday.trustedapi.auth.TrustedRole;
import in.cyberuday.trustedapi.authorization.AuthorizationAction;
import in.cyberuday.trustedapi.authorization.AuthorizationDecision;
import in.cyberuday.trustedapi.authorization.AuthorizationPurpose;
import in.cyberuday.trustedapi.authorization.AuthorizationResource;
import in.cyberuday.trustedapi.authorization.DataSensitivity;
import java.time.Instant;

/** Immutable bounded audit metadata. It deliberately contains no secrets or request content. */
public record AuthorizationAuditEvent(
        String eventId,
        AuthorizationAuditEventType eventType,
        Instant occurredAt,
        AuditActorType actorType,
        String actorIdentity,
        TrustedRole role,
        AuthorizationResource resource,
        String resourceId,
        AuthorizationAction action,
        AuthorizationPurpose purpose,
        DataSensitivity sensitivity,
        AuthorizationDecision.Outcome decision,
        AuthorizationDecision.Reason denialReason,
        String correlationId
) {
    private static final int MAX_ID_LENGTH = 128;

    public AuthorizationAuditEvent {
        requireBounded(eventId, "eventId");
        if (eventType == null || occurredAt == null || actorType == null || decision == null) {
            throw new IllegalArgumentException("Authorization audit event is incomplete.");
        }
        requireBounded(correlationId, "correlationId");
        validateOptionalBounded(actorIdentity, "actorIdentity");
        validateOptionalBounded(resourceId, "resourceId");
        if (decision == AuthorizationDecision.Outcome.ALLOW && denialReason != null) {
            throw new IllegalArgumentException("Allowed events cannot have a denial reason.");
        }
        if (decision == AuthorizationDecision.Outcome.DENY && denialReason == null) {
            throw new IllegalArgumentException("Denied events require a reason category.");
        }
    }

    private static void requireBounded(String value, String field) {
        if (value == null || value.isBlank() || value.length() > MAX_ID_LENGTH) {
            throw new IllegalArgumentException(field + " is invalid.");
        }
    }

    private static void validateOptionalBounded(String value, String field) {
        if (value != null && (value.isBlank() || value.length() > MAX_ID_LENGTH)) {
            throw new IllegalArgumentException(field + " is invalid.");
        }
    }
}
