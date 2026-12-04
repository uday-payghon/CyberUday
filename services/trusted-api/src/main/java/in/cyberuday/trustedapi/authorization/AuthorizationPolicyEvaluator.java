package in.cyberuday.trustedapi.authorization;

import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import in.cyberuday.trustedapi.auth.TrustedRole;
import org.springframework.stereotype.Component;

/** Deterministic, fail-closed authorization policy evaluator. */
@Component
public final class AuthorizationPolicyEvaluator {

    public AuthorizationDecision evaluate(AuthorizationRequest request) {
        try {
            if (request == null || request.authentication() == null) {
                return deny(AuthorizationDecision.Reason.MISSING_AUTH_CONTEXT);
            }
            if (!isAuthenticated(request.authentication())) {
                return deny(AuthorizationDecision.Reason.INVALID_AUTHENTICATION_STATE);
            }
            if (request.resource() == null || request.action() == null) {
                return deny(AuthorizationDecision.Reason.UNKNOWN_RESOURCE_OR_ACTION);
            }
            if (request.policy() == null || request.metadata() == null || request.requiredPurpose() == null) {
                return deny(AuthorizationDecision.Reason.MISSING_POLICY_CONTEXT);
            }
            if (request.metadata().purpose() == null || request.metadata().purpose() != request.requiredPurpose()) {
                return deny(AuthorizationDecision.Reason.PURPOSE_MISMATCH);
            }
            if (request.metadata().sensitivity() == null) {
                return deny(AuthorizationDecision.Reason.MISSING_SENSITIVITY);
            }
            return switch (request.policy()) {
                case OWNER_ONLY -> evaluateOwner(request);
                case STAFF_ONLY -> evaluateStaff(request);
                case ASSIGNED_STAFF -> evaluateAssignedStaff(request);
                case SYSTEM_ONLY, BACKEND_ONLY -> evaluateBackend(request);
                case REFERRAL_SCOPE -> evaluateReferral(request);
            };
        } catch (RuntimeException exception) {
            return deny(AuthorizationDecision.Reason.POLICY_EVALUATION_ERROR);
        }
    }

    private AuthorizationDecision evaluateOwner(AuthorizationRequest request) {
        TrustedResourceMetadata metadata = request.metadata();
        if (metadata.ownershipAmbiguous() || metadata.ownerUid() == null) {
            return deny(AuthorizationDecision.Reason.MISSING_OR_AMBIGUOUS_OWNERSHIP);
        }
        if (!metadata.ownerUid().equals(request.authentication().uid())) {
            return deny(AuthorizationDecision.Reason.OWNERSHIP_MISMATCH);
        }
        if (metadata.sensitivity() == DataSensitivity.HIGH || metadata.sensitivity() == DataSensitivity.CRITICAL) {
            return deny(AuthorizationDecision.Reason.SENSITIVITY_REQUIRES_STRICTER_POLICY);
        }
        return AuthorizationDecision.allow();
    }

    private AuthorizationDecision evaluateReferral(AuthorizationRequest request) {
        var scope = request.metadata().referralScope();
        var auth = request.authentication();
        if (auth.issuedAt().isAfter(java.time.Instant.now()) || !auth.expiresAt().isAfter(java.time.Instant.now())) {
            return deny(AuthorizationDecision.Reason.INVALID_AUTHENTICATION_STATE);
        }
        if (request.resource() != AuthorizationResource.REFERRAL || scope == null ||
                scope.incidentId() == null || scope.teamOrganization() == null ||
                scope.receivingOrganization() == null || scope.grantedOrganization() == null ||
                !scope.incidentId().equals(scope.grantedIncident()) || !auth.uid().equals(scope.grantedActor())) {
            return deny(AuthorizationDecision.Reason.MISSING_POLICY_CONTEXT);
        }
        boolean team = scope.actorType() == ReferralScope.ActorType.TEAM &&
                auth.state() == AuthenticationState.AUTHENTICATED_STAFF && hasRole(auth, TrustedRole.STAFF) &&
                scope.teamOrganization().equals(scope.grantedOrganization()) &&
                (request.action() == AuthorizationAction.READ || request.action() == AuthorizationAction.CREATE ||
                        request.action() == AuthorizationAction.UPDATE);
        boolean reviewer = scope.actorType() == ReferralScope.ActorType.EXTERNAL_REVIEWER &&
                auth.state() == AuthenticationState.AUTHENTICATED_EXTERNAL_REVIEWER &&
                hasRole(auth, TrustedRole.EXTERNAL_REVIEWER) &&
                scope.receivingOrganization().equals(scope.grantedOrganization()) &&
                (request.action() == AuthorizationAction.READ || request.action() == AuthorizationAction.REVIEW);
        return team || reviewer ? AuthorizationDecision.allow()
                : deny(AuthorizationDecision.Reason.UNKNOWN_OR_INSUFFICIENT_ROLE);
    }

    private AuthorizationDecision evaluateStaff(AuthorizationRequest request) {
        if (!hasRole(request.authentication(), TrustedRole.STAFF)) {
            return deny(AuthorizationDecision.Reason.UNKNOWN_OR_INSUFFICIENT_ROLE);
        }
        if (request.metadata().sensitivity() == DataSensitivity.HIGH
                || request.metadata().sensitivity() == DataSensitivity.CRITICAL) {
            return deny(AuthorizationDecision.Reason.SENSITIVITY_REQUIRES_STRICTER_POLICY);
        }
        return AuthorizationDecision.allow();
    }

    private AuthorizationDecision evaluateAssignedStaff(AuthorizationRequest request) {
        if (!hasRole(request.authentication(), TrustedRole.STAFF)) {
            return deny(AuthorizationDecision.Reason.UNKNOWN_OR_INSUFFICIENT_ROLE);
        }
        TrustedResourceMetadata metadata = request.metadata();
        if (metadata.assignmentAmbiguous() || metadata.assignedTo() == null) {
            return deny(AuthorizationDecision.Reason.MISSING_OR_AMBIGUOUS_ASSIGNMENT);
        }
        if (!metadata.assignedTo().equals(request.authentication().uid())) {
            return deny(AuthorizationDecision.Reason.ASSIGNMENT_MISMATCH);
        }
        return AuthorizationDecision.allow();
    }

    private AuthorizationDecision evaluateBackend(AuthorizationRequest request) {
        if (!hasRole(request.authentication(), TrustedRole.BACKEND)
                || request.authentication().state() != AuthenticationState.AUTHENTICATED_BACKEND) {
            return deny(AuthorizationDecision.Reason.BACKEND_IDENTITY_REQUIRED);
        }
        return AuthorizationDecision.allow();
    }

    private boolean isAuthenticated(AuthenticationContext context) {
        return context.state() == AuthenticationState.AUTHENTICATED_CITIZEN
                || context.state() == AuthenticationState.AUTHENTICATED_STAFF
                || context.state() == AuthenticationState.AUTHENTICATED_BACKEND
                || context.state() == AuthenticationState.AUTHENTICATED_EXTERNAL_REVIEWER;
    }

    private boolean hasRole(AuthenticationContext context, TrustedRole role) {
        return context.roles().contains(role);
    }

    private AuthorizationDecision deny(AuthorizationDecision.Reason reason) {
        return AuthorizationDecision.deny(reason);
    }
}
