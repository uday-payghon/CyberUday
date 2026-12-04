package in.cyberuday.trustedapi.audit;

import java.util.UUID;

/** Server-generated correlation data paired with a server-selected resource identity. */
public record AuthorizationAuditContext(String resourceId, String correlationId) {
    public AuthorizationAuditContext {
        if (resourceId == null || resourceId.isBlank() || resourceId.length() > 128
                || correlationId == null || correlationId.isBlank() || correlationId.length() > 128) {
            throw new IllegalArgumentException("Authorization audit context is invalid.");
        }
    }

    public static AuthorizationAuditContext forTrustedResource(String resourceId) {
        return forTrustedResource(resourceId, newCorrelationId());
    }

    public static AuthorizationAuditContext forTrustedResource(String resourceId, String correlationId) {
        return new AuthorizationAuditContext(resourceId, correlationId);
    }

    public static String newCorrelationId() {
        return UUID.randomUUID().toString();
    }
}
