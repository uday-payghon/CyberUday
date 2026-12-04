package in.cyberuday.trustedapi.referral;

import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.BearerTokenAuthenticationFilter;
import in.cyberuday.trustedapi.authorization.AuthorizationDeniedException;
import in.cyberuday.trustedapi.idempotency.RequestSecurityContext;
import in.cyberuday.trustedapi.web.RequestCorrelationIdFilter;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.http.converter.HttpMessageNotReadableException;

/** No grant provisioning, raw attachment/narrative input, or public staff registration. */
@RestController
@RequestMapping("/api/referrals")
@Profile("referrals-local")
public final class ReferralController {
    private final ReferralService service;
    public ReferralController(ReferralService service) { this.service = service; }
    public record Create(UUID incidentId) { }
    public record Change(Referral.Action action, long expectedVersion) { }

    @PostMapping
    public Referral create(@RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE) AuthenticationContext actor,
            @RequestAttribute(RequestCorrelationIdFilter.CORRELATION_ID_ATTRIBUTE) String correlation,
            @RequestHeader(value="Idempotency-Key", required=false) String key, @RequestBody Create input) {
        if (input.incidentId() == null) throw new IllegalArgumentException("Invalid input.");
        return service.create(actor, request(actor, correlation, key), input.incidentId());
    }

    @GetMapping
    public List<Referral> list(@RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE) AuthenticationContext actor,
            @RequestAttribute(RequestCorrelationIdFilter.CORRELATION_ID_ATTRIBUTE) String correlation) {
        return service.list(actor, correlation);
    }

    @GetMapping("/{id}")
    public Referral read(@RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE) AuthenticationContext actor,
            @RequestAttribute(RequestCorrelationIdFilter.CORRELATION_ID_ATTRIBUTE) String correlation, @PathVariable UUID id) {
        return service.read(actor, id, correlation);
    }

    @GetMapping("/session")
    public ReferralService.SessionAccess session(
            @RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE) AuthenticationContext actor,
            @RequestAttribute(RequestCorrelationIdFilter.CORRELATION_ID_ATTRIBUTE) String correlation) {
        return service.access(actor, correlation);
    }

    @PostMapping("/{id}/actions")
    public Referral change(@RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE) AuthenticationContext actor,
            @RequestAttribute(RequestCorrelationIdFilter.CORRELATION_ID_ATTRIBUTE) String correlation,
            @RequestHeader(value="Idempotency-Key", required=false) String key, @PathVariable UUID id, @RequestBody Change input) {
        return service.change(actor, request(actor, correlation, key), id, input.action(), input.expectedVersion());
    }

    @GetMapping("/{id}/activity")
    public List<Referral.Activity> history(@RequestAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE) AuthenticationContext actor,
            @RequestAttribute(RequestCorrelationIdFilter.CORRELATION_ID_ATTRIBUTE) String correlation, @PathVariable UUID id) {
        return service.history(actor, id, correlation);
    }

    private RequestSecurityContext request(AuthenticationContext actor, String correlation, String key) {
        return RequestSecurityContext.authenticated(actor, correlation, Instant.now()).withIdempotencyKey(key);
    }

    @ExceptionHandler(AuthorizationDeniedException.class)
    public ResponseEntity<Map<String,String>> denied() { return ResponseEntity.status(403).body(Map.of("error", "forbidden")); }

    @ExceptionHandler(ReferralService.OperationException.class)
    public ResponseEntity<Map<String,String>> operation(ReferralService.OperationException exception) {
        return switch (exception.outcome()) {
            case CONFLICT -> ResponseEntity.status(409).body(Map.of("error", "operation_conflict"));
            case REJECTED -> ResponseEntity.badRequest().body(Map.of("error", "invalid_operation"));
            default -> unavailable();
        };
    }

    @ExceptionHandler({IllegalArgumentException.class, MethodArgumentTypeMismatchException.class, HttpMessageNotReadableException.class})
    public ResponseEntity<Map<String,String>> invalid() { return ResponseEntity.badRequest().body(Map.of("error", "invalid_request")); }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String,String>> unavailable() { return ResponseEntity.status(503).body(Map.of("error", "referral_unavailable")); }
}
