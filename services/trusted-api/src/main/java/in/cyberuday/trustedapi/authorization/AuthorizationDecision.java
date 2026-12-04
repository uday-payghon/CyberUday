package in.cyberuday.trustedapi.authorization;

/** Internal policy result. HTTP handlers intentionally return only a generic 403 on denial. */
public record AuthorizationDecision(Outcome outcome, Reason reason) {
    public enum Outcome { ALLOW, DENY }

    public enum Reason {
        ALLOWED,
        MISSING_AUTH_CONTEXT,
        INVALID_AUTHENTICATION_STATE,
        UNKNOWN_OR_INSUFFICIENT_ROLE,
        UNKNOWN_RESOURCE_OR_ACTION,
        MISSING_POLICY_CONTEXT,
        PURPOSE_MISMATCH,
        MISSING_OR_AMBIGUOUS_OWNERSHIP,
        OWNERSHIP_MISMATCH,
        MISSING_OR_AMBIGUOUS_ASSIGNMENT,
        ASSIGNMENT_MISMATCH,
        MISSING_SENSITIVITY,
        SENSITIVITY_REQUIRES_STRICTER_POLICY,
        BACKEND_IDENTITY_REQUIRED,
        POLICY_EVALUATION_ERROR
    }

    public AuthorizationDecision {
        if (outcome == null || reason == null) {
            throw new IllegalArgumentException("Authorization decision is incomplete.");
        }
    }

    public boolean isAllowed() {
        return outcome == Outcome.ALLOW;
    }

    public static AuthorizationDecision allow() {
        return new AuthorizationDecision(Outcome.ALLOW, Reason.ALLOWED);
    }

    public static AuthorizationDecision deny(Reason reason) {
        return new AuthorizationDecision(Outcome.DENY, reason);
    }
}
