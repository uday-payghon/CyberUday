package in.cyberuday.trustedapi.web;

import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.BearerTokenAuthenticationFilter;
import in.cyberuday.trustedapi.audit.AuthorizationAuditContext;
import in.cyberuday.trustedapi.authorization.AccessPolicy;
import in.cyberuday.trustedapi.authorization.AuthorizationAction;
import in.cyberuday.trustedapi.authorization.AuthorizationPurpose;
import in.cyberuday.trustedapi.authorization.AuthorizationRequest;
import in.cyberuday.trustedapi.authorization.AuthorizationResource;
import in.cyberuday.trustedapi.authorization.AuthorizationGuard;
import in.cyberuday.trustedapi.resource.ResourceMetadataRepository;
import in.cyberuday.trustedapi.idempotency.LocalIdempotentTestOperation;
import in.cyberuday.trustedapi.idempotency.RequestFingerprint;
import in.cyberuday.trustedapi.idempotency.RequestSecurityContext;
import in.cyberuday.trustedapi.persistence.TransactionResult;
import java.time.Instant;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RestController;
import in.cyberuday.trustedapi.authorization.AuthorizationDeniedException;

/** Local-profile-only endpoints that prove the authentication boundary. */
@RestController
@Profile("local")
public final class NonProductionTestController {
    private static final String OWNER_PROFILE_ID = "local-citizen-profile";
    private static final String ASSIGNED_INCIDENT_ID = "local-assigned-incident";
    private static final String STAFF_CONFIGURATION_ID = "local-staff-configuration";
    private static final String BACKEND_CONFIGURATION_ID = "local-backend-configuration";
    private static final String UNKNOWN_RESOURCE_ID = "local-unknown-resource";

    private final AuthorizationGuard authorizationGuard;
    private final ResourceMetadataRepository resourceMetadataRepository;
    private final LocalIdempotentTestOperation idempotentTestOperation;

    public NonProductionTestController(
            AuthorizationGuard authorizationGuard,
            ResourceMetadataRepository resourceMetadataRepository,
            LocalIdempotentTestOperation idempotentTestOperation
    ) {
        this.authorizationGuard = authorizationGuard;
        this.resourceMetadataRepository = resourceMetadataRepository;
        this.idempotentTestOperation = idempotentTestOperation;
    }

    @GetMapping("/api/test/authenticated")
    public Map<String, String> authenticated(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE)
            AuthenticationContext context
    ) {
        return Map.of("state", context.state().name());
    }

    @GetMapping("/api/test/staff")
    public Map<String, String> staff(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE)
            AuthenticationContext context
    ) {
        authorize(context, AuthorizationResource.ADMIN_CONFIGURATION, STAFF_CONFIGURATION_ID,
                AuthorizationAction.REVIEW, AccessPolicy.STAFF_ONLY, AuthorizationPurpose.ADMINISTRATION);
        return Map.of("status", "authorized");
    }

    /** Request payload is deliberately ignored; resource metadata is server-created. */
    @GetMapping("/api/test/owner")
    public Map<String, String> owner(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE)
            AuthenticationContext context
    ) {
        return ownerOnly(context);
    }

    /** Proves a client JSON body cannot supply ownership or reduce sensitivity. */
    @PostMapping("/api/test/owner")
    public Map<String, String> ownerPost(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE)
            AuthenticationContext context
    ) {
        return ownerOnly(context);
    }

    @GetMapping("/api/test/assigned-staff")
    public Map<String, String> assignedStaff(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE)
            AuthenticationContext context
    ) {
        authorize(context, AuthorizationResource.CYBER_INCIDENT, ASSIGNED_INCIDENT_ID,
                AuthorizationAction.REVIEW, AccessPolicy.ASSIGNED_STAFF, AuthorizationPurpose.INCIDENT_INVESTIGATION);
        return Map.of("status", "authorized");
    }

    /** Request payload is ignored; staff assignment comes from the repository only. */
    @PostMapping("/api/test/assigned-staff")
    public Map<String, String> assignedStaffPost(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE)
            AuthenticationContext context
    ) {
        return assignedStaff(context);
    }

    @GetMapping("/api/test/backend")
    public Map<String, String> backend(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE)
            AuthenticationContext context
    ) {
        authorize(context, AuthorizationResource.ADMIN_CONFIGURATION, BACKEND_CONFIGURATION_ID,
                AuthorizationAction.CONFIGURE, AccessPolicy.BACKEND_ONLY, AuthorizationPurpose.SYSTEM_ANALYSIS);
        return Map.of("status", "authorized");
    }

    /** Request payload is ignored; only the backend identity verifier can establish BACKEND. */
    @PostMapping("/api/test/backend")
    public Map<String, String> backendPost(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE)
            AuthenticationContext context
    ) {
        return backend(context);
    }

    @GetMapping("/api/test/unknown-resource")
    public Map<String, String> unknownResource(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE)
            AuthenticationContext context
    ) {
        authorize(context, AuthorizationResource.USER_PROFILE, UNKNOWN_RESOURCE_ID,
                AuthorizationAction.READ, AccessPolicy.OWNER_ONLY, AuthorizationPurpose.SELF_SERVICE);
        return Map.of("status", "authorized");
    }

    /** Local-only operation counter used to verify idempotency without a business mutation. */
    @PostMapping("/api/test/idempotent-operation")
    public ResponseEntity<Map<String, Object>> idempotentOperation(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE)
            AuthenticationContext authentication,
            @RequestAttribute(RequestCorrelationIdFilter.CORRELATION_ID_ATTRIBUTE)
            String correlationId,
            @RequestHeader(value = "Idempotency-Key", required = false)
            String rawIdempotencyKey,
            @RequestParam TestOperation operation
    ) {
        RequestSecurityContext requestContext = RequestSecurityContext.authenticated(
                authentication, correlationId, Instant.now());
        authorize(authentication, AuthorizationResource.ADMIN_CONFIGURATION, STAFF_CONFIGURATION_ID,
                AuthorizationAction.REVIEW, AccessPolicy.STAFF_ONLY, AuthorizationPurpose.ADMINISTRATION,
                AuthorizationAuditContext.forTrustedResource(STAFF_CONFIGURATION_ID, requestContext.correlationId()));

        try {
            requestContext = requestContext.withIdempotencyKey(rawIdempotencyKey);
        } catch (IllegalArgumentException exception) {
            return ResponseEntity.badRequest().body(Map.of("error", "invalid_idempotency_key"));
        }

        RequestFingerprint fingerprint = RequestFingerprint.forOperation(
                STAFF_CONFIGURATION_ID, AuthorizationAction.REVIEW.name(), operation.name());
        LocalIdempotentTestOperation.Result result = idempotentTestOperation.execute(requestContext, fingerprint);
        return switch (result.outcome()) {
            case CREATED -> ResponseEntity.status(HttpStatus.CREATED)
                    .body(Map.of("status", "accepted", "executed", result.executed(),
                            "correlationId", requestContext.correlationId()));
            case DUPLICATE -> ResponseEntity.ok()
                    .body(Map.of("status", "duplicate", "executed", false,
                            "correlationId", requestContext.correlationId()));
            case CONFLICT -> ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(Map.of("error", "idempotency_conflict", "correlationId", requestContext.correlationId()));
            case REJECTED -> ResponseEntity.badRequest()
                    .body(Map.of("error", "invalid_idempotency_key", "correlationId", requestContext.correlationId()));
            case FAILURE -> ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE)
                    .body(Map.of("error", "idempotency_unavailable", "correlationId", requestContext.correlationId()));
        };
    }

    private Map<String, String> ownerOnly(AuthenticationContext context) {
        authorize(context, AuthorizationResource.USER_PROFILE, OWNER_PROFILE_ID,
                AuthorizationAction.READ, AccessPolicy.OWNER_ONLY, AuthorizationPurpose.SELF_SERVICE);
        return Map.of("status", "authorized");
    }

    private void authorize(
            AuthenticationContext context,
            AuthorizationResource resource,
            String resourceId,
            AuthorizationAction action,
            AccessPolicy policy,
            AuthorizationPurpose purpose
    ) {
        authorize(context, resource, resourceId, action, policy, purpose,
                AuthorizationAuditContext.forTrustedResource(resourceId));
    }

    private void authorize(
            AuthenticationContext context,
            AuthorizationResource resource,
            String resourceId,
            AuthorizationAction action,
            AccessPolicy policy,
            AuthorizationPurpose purpose,
            AuthorizationAuditContext auditContext
    ) {
        var metadata = resourceMetadataRepository.find(resource, resourceId).orElse(null);
        authorizationGuard.requireAllowed(
                new AuthorizationRequest(context, resource, action, policy, metadata, purpose),
                auditContext);
    }

    public enum TestOperation {
        PROFILE_NOTE,
        PROFILE_FLAG
    }

    @ExceptionHandler(AuthorizationDeniedException.class)
    @org.springframework.web.bind.annotation.ResponseStatus(HttpStatus.FORBIDDEN)
    public Map<String, String> denied() {
        return Map.of("error", "forbidden");
    }
}
