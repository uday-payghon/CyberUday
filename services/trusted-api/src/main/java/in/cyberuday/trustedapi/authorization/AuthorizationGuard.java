package in.cyberuday.trustedapi.authorization;

import org.springframework.stereotype.Component;
import in.cyberuday.trustedapi.audit.AuthorizationAuditContext;
import in.cyberuday.trustedapi.audit.AuthorizationAuditRecorder;

@Component
public final class AuthorizationGuard {

    private final AuthorizationPolicyEvaluator policyEvaluator;
    private final AuthorizationAuditRecorder auditRecorder;

    public AuthorizationGuard(AuthorizationPolicyEvaluator policyEvaluator, AuthorizationAuditRecorder auditRecorder) {
        this.policyEvaluator = policyEvaluator;
        this.auditRecorder = auditRecorder;
    }

    public void requireAllowed(AuthorizationRequest request, AuthorizationAuditContext auditContext) {
        AuthorizationDecision decision = policyEvaluator.evaluate(request);
        auditRecorder.record(request, auditContext, decision);
        if (!decision.isAllowed()) {
            throw new AuthorizationDeniedException();
        }
    }

    public void requireAllowedWithAudit(AuthorizationRequest request, AuthorizationAuditContext auditContext) {
        AuthorizationDecision decision = policyEvaluator.evaluate(request);
        if (!decision.isAllowed()) {
            auditRecorder.record(request, auditContext, decision);
            throw new AuthorizationDeniedException();
        }
        auditRecorder.recordRequired(request, auditContext, decision);
    }
}
