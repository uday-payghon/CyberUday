package in.cyberuday.trustedapi.audit;

import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import in.cyberuday.trustedapi.auth.TrustedRole;
import in.cyberuday.trustedapi.authorization.AuthorizationDecision;
import in.cyberuday.trustedapi.authorization.AuthorizationRequest;
import java.time.Instant;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

/** Converts already-determined authorization results into bounded observational events. */
@Component
public final class AuthorizationAuditRecorder {
    private static final Logger LOGGER = LoggerFactory.getLogger(AuthorizationAuditRecorder.class);

    private final AuthorizationAuditWriter writer;

    public AuthorizationAuditRecorder(AuthorizationAuditWriter writer) {
        this.writer = writer;
    }

    public void record(AuthorizationRequest request, AuthorizationAuditContext context, AuthorizationDecision decision) {
        AuthorizationAuditEvent event = eventFor(request, context, decision);
        try {
            writer.append(event);
        } catch (RuntimeException exception) {
            LOGGER.warn("Authorization audit write failed: eventType={}, resource={}, action={}, correlationId={}",
                    event.eventType(), event.resource(), event.action(), event.correlationId());
        }
    }

    public void recordRequired(AuthorizationRequest request, AuthorizationAuditContext context,
            AuthorizationDecision decision) {
        writer.append(eventFor(request, context, decision));
    }

    AuthorizationAuditEvent eventFor(
            AuthorizationRequest request,
            AuthorizationAuditContext context,
            AuthorizationDecision decision
    ) {
        AuthenticationContext authentication = request == null ? null : request.authentication();
        AuditActor actor = actorFor(authentication);
        return new AuthorizationAuditEvent(
                UUID.randomUUID().toString(),
                decision.isAllowed() ? AuthorizationAuditEventType.AUTHORIZATION_ALLOWED
                        : AuthorizationAuditEventType.AUTHORIZATION_DENIED,
                Instant.now(),
                actor.type(),
                actor.identity(),
                actor.role(),
                request == null ? null : request.resource(),
                context.resourceId(),
                request == null ? null : request.action(),
                request == null ? null : request.requiredPurpose(),
                request == null || request.metadata() == null ? null : request.metadata().sensitivity(),
                decision.outcome(),
                decision.isAllowed() ? null : decision.reason(),
                context.correlationId());
    }

    private AuditActor actorFor(AuthenticationContext context) {
        if (context == null) {
            return new AuditActor(AuditActorType.UNAUTHENTICATED, null, null);
        }
        return switch (context.state()) {
            case AUTHENTICATED_CITIZEN -> new AuditActor(AuditActorType.CITIZEN, context.uid(), TrustedRole.CITIZEN);
            case AUTHENTICATED_STAFF -> new AuditActor(AuditActorType.STAFF, context.uid(), TrustedRole.STAFF);
            case AUTHENTICATED_EXTERNAL_REVIEWER -> new AuditActor(
                    AuditActorType.EXTERNAL_REVIEWER, context.uid(), TrustedRole.EXTERNAL_REVIEWER);
            case AUTHENTICATED_BACKEND -> new AuditActor(
                    AuditActorType.BACKEND, serviceIdentity(context.uid()), TrustedRole.BACKEND);
            case UNAUTHENTICATED -> new AuditActor(AuditActorType.UNAUTHENTICATED, null, null);
        };
    }

    private String serviceIdentity(String uid) {
        return uid != null && uid.startsWith("backend:") ? uid.substring("backend:".length()) : null;
    }

    private record AuditActor(AuditActorType type, String identity, TrustedRole role) { }
}
