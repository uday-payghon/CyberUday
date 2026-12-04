package in.cyberuday.trustedapi.web;

import in.cyberuday.trustedapi.audit.AuthorizationAuditContext;
import in.cyberuday.trustedapi.audit.AuthorizationAuditWriteException;
import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import in.cyberuday.trustedapi.auth.BearerTokenAuthenticationFilter;
import in.cyberuday.trustedapi.authorization.*;
import in.cyberuday.trustedapi.config.HostedPilotConfiguration.PilotEnrollment;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("hosted-pilot")
@RequestMapping("/api/pilot")
public final class HostedPilotController {
    private final AuthorizationGuard guard;
    private final PilotEnrollment enrollment;

    public HostedPilotController(AuthorizationGuard guard, PilotEnrollment enrollment) {
        this.guard = guard;
        this.enrollment = enrollment;
    }

    @GetMapping("/session")
    ResponseEntity<Map<String, ?>> session(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE) AuthenticationContext identity,
            @RequestAttribute(RequestCorrelationIdFilter.CORRELATION_ID_ATTRIBUTE) String correlation) {
        authorize(identity, correlation, "pilot-session");
        return ResponseEntity.ok().cacheControl(CacheControl.noStore())
                .body(Map.of("status", "authenticated", "scope", "pilot-read-only"));
    }

    @GetMapping("/capabilities")
    ResponseEntity<Map<String, ?>> capabilities(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE) AuthenticationContext identity,
            @RequestAttribute(RequestCorrelationIdFilter.CORRELATION_ID_ATTRIBUTE) String correlation) {
        authorize(identity, correlation, "pilot-capabilities");
        return ResponseEntity.ok().cacheControl(CacheControl.noStore())
                .body(Map.of("incidentSubmission", false, "staffOperations", false));
    }

    private void authorize(AuthenticationContext identity, String correlation, String resource) {
        String owner = identity.state() == AuthenticationState.AUTHENTICATED_CITIZEN
                && enrollment.uids().contains(identity.uid()) ? identity.uid() : null;
        var purpose = AuthorizationPurpose.SELF_SERVICE;
        var metadata = TrustedResourceMetadata.fromTrustedSource(owner, null, null, DataSensitivity.LOW,
                purpose, false, false);
        guard.requireAllowedWithAudit(new AuthorizationRequest(identity, AuthorizationResource.USER_PROFILE,
                AuthorizationAction.READ, AccessPolicy.OWNER_ONLY, metadata, purpose),
                AuthorizationAuditContext.forTrustedResource(resource, correlation));
    }

    @ExceptionHandler(AuthorizationDeniedException.class)
    ResponseEntity<Map<String, String>> denied() {
        return ResponseEntity.status(403).cacheControl(CacheControl.noStore()).body(Map.of("error", "forbidden"));
    }

    @ExceptionHandler(AuthorizationAuditWriteException.class)
    ResponseEntity<Map<String, String>> unavailable() {
        return ResponseEntity.status(503).cacheControl(CacheControl.noStore()).body(Map.of("error", "unavailable"));
    }
}
