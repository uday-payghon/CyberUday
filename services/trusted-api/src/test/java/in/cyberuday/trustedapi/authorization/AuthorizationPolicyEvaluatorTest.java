package in.cyberuday.trustedapi.authorization;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import in.cyberuday.trustedapi.auth.TrustedRole;
import java.time.Instant;
import java.util.Set;
import org.junit.jupiter.api.Test;

class AuthorizationPolicyEvaluatorTest {
    private final AuthorizationPolicyEvaluator evaluator = new AuthorizationPolicyEvaluator();

    @Test
    void missingAuthenticationContextFailsClosed() {
        assertDenied(evaluator.evaluate(request(null, AccessPolicy.OWNER_ONLY, metadata("citizen", null, DataSensitivity.LOW,
                AuthorizationPurpose.SELF_SERVICE, false, false), AuthorizationPurpose.SELF_SERVICE)),
                AuthorizationDecision.Reason.MISSING_AUTH_CONTEXT);
    }

    @Test
    void invalidAuthenticationStateFailsClosed() {
        AuthenticationContext unauthenticated = context("citizen", AuthenticationState.UNAUTHENTICATED, Set.of(TrustedRole.CITIZEN));
        assertDenied(evaluator.evaluate(request(unauthenticated, AccessPolicy.OWNER_ONLY, metadata("citizen", null,
                DataSensitivity.LOW, AuthorizationPurpose.SELF_SERVICE, false, false), AuthorizationPurpose.SELF_SERVICE)),
                AuthorizationDecision.Reason.INVALID_AUTHENTICATION_STATE);
    }

    @Test
    void citizenCanReadOwnLowSensitivityResource() {
        assertTrue(evaluator.evaluate(request(citizen(), AccessPolicy.OWNER_ONLY, metadata("citizen", null,
                DataSensitivity.LOW, AuthorizationPurpose.SELF_SERVICE, false, false), AuthorizationPurpose.SELF_SERVICE)).isAllowed());
    }

    @Test
    void citizenCannotReadAnotherOwnersResource() {
        assertDenied(evaluator.evaluate(request(citizen(), AccessPolicy.OWNER_ONLY, metadata("other", null,
                DataSensitivity.LOW, AuthorizationPurpose.SELF_SERVICE, false, false), AuthorizationPurpose.SELF_SERVICE)),
                AuthorizationDecision.Reason.OWNERSHIP_MISMATCH);
    }

    @Test
    void missingOrAmbiguousOwnerFailsClosed() {
        assertDenied(evaluator.evaluate(request(citizen(), AccessPolicy.OWNER_ONLY, metadata(null, null,
                DataSensitivity.LOW, AuthorizationPurpose.SELF_SERVICE, false, false), AuthorizationPurpose.SELF_SERVICE)),
                AuthorizationDecision.Reason.MISSING_OR_AMBIGUOUS_OWNERSHIP);
        assertDenied(evaluator.evaluate(request(citizen(), AccessPolicy.OWNER_ONLY, metadata("citizen", null,
                DataSensitivity.LOW, AuthorizationPurpose.SELF_SERVICE, true, false), AuthorizationPurpose.SELF_SERVICE)),
                AuthorizationDecision.Reason.MISSING_OR_AMBIGUOUS_OWNERSHIP);
    }

    @Test
    void highAndCriticalOwnerResourcesNeedStricterPolicy() {
        assertDenied(evaluator.evaluate(request(citizen(), AccessPolicy.OWNER_ONLY, metadata("citizen", null,
                DataSensitivity.HIGH, AuthorizationPurpose.SELF_SERVICE, false, false), AuthorizationPurpose.SELF_SERVICE)),
                AuthorizationDecision.Reason.SENSITIVITY_REQUIRES_STRICTER_POLICY);
        assertDenied(evaluator.evaluate(request(citizen(), AccessPolicy.OWNER_ONLY, metadata("citizen", null,
                DataSensitivity.CRITICAL, AuthorizationPurpose.SELF_SERVICE, false, false), AuthorizationPurpose.SELF_SERVICE)),
                AuthorizationDecision.Reason.SENSITIVITY_REQUIRES_STRICTER_POLICY);
    }

    @Test
    void staffOnlyRequiresTrustedStaffRoleAndLowOrMediumSensitivity() {
        assertDenied(evaluator.evaluate(request(citizen(), AccessPolicy.STAFF_ONLY, metadata(null, null,
                DataSensitivity.LOW, AuthorizationPurpose.ADMINISTRATION, false, false), AuthorizationPurpose.ADMINISTRATION)),
                AuthorizationDecision.Reason.UNKNOWN_OR_INSUFFICIENT_ROLE);
        assertTrue(evaluator.evaluate(request(staff(), AccessPolicy.STAFF_ONLY, metadata(null, null,
                DataSensitivity.MEDIUM, AuthorizationPurpose.ADMINISTRATION, false, false), AuthorizationPurpose.ADMINISTRATION)).isAllowed());
        assertDenied(evaluator.evaluate(request(staff(), AccessPolicy.STAFF_ONLY, metadata(null, null,
                DataSensitivity.HIGH, AuthorizationPurpose.ADMINISTRATION, false, false), AuthorizationPurpose.ADMINISTRATION)),
                AuthorizationDecision.Reason.SENSITIVITY_REQUIRES_STRICTER_POLICY);
    }

    @Test
    void assignedStaffNeedsExactTrustedAssignment() {
        assertTrue(evaluator.evaluate(request(staff(), AccessPolicy.ASSIGNED_STAFF, metadata("citizen", "staff",
                DataSensitivity.HIGH, AuthorizationPurpose.INCIDENT_INVESTIGATION, false, false),
                AuthorizationPurpose.INCIDENT_INVESTIGATION)).isAllowed());
        assertDenied(evaluator.evaluate(request(staff(), AccessPolicy.ASSIGNED_STAFF, metadata("citizen", "other-staff",
                DataSensitivity.HIGH, AuthorizationPurpose.INCIDENT_INVESTIGATION, false, false),
                AuthorizationPurpose.INCIDENT_INVESTIGATION)), AuthorizationDecision.Reason.ASSIGNMENT_MISMATCH);
    }

    @Test
    void missingOrAmbiguousAssignmentFailsClosed() {
        assertDenied(evaluator.evaluate(request(staff(), AccessPolicy.ASSIGNED_STAFF, metadata("citizen", null,
                DataSensitivity.HIGH, AuthorizationPurpose.INCIDENT_INVESTIGATION, false, false),
                AuthorizationPurpose.INCIDENT_INVESTIGATION)), AuthorizationDecision.Reason.MISSING_OR_AMBIGUOUS_ASSIGNMENT);
        assertDenied(evaluator.evaluate(request(staff(), AccessPolicy.ASSIGNED_STAFF, metadata("citizen", "staff",
                DataSensitivity.HIGH, AuthorizationPurpose.INCIDENT_INVESTIGATION, false, true),
                AuthorizationPurpose.INCIDENT_INVESTIGATION)), AuthorizationDecision.Reason.MISSING_OR_AMBIGUOUS_ASSIGNMENT);
    }

    @Test
    void backendPoliciesRejectCitizenAndStaff() {
        AuthorizationRequest citizenRequest = request(citizen(), AccessPolicy.BACKEND_ONLY, metadata(null, null,
                DataSensitivity.CRITICAL, AuthorizationPurpose.SYSTEM_ANALYSIS, false, false), AuthorizationPurpose.SYSTEM_ANALYSIS);
        assertDenied(evaluator.evaluate(citizenRequest), AuthorizationDecision.Reason.BACKEND_IDENTITY_REQUIRED);
        assertDenied(evaluator.evaluate(request(staff(), AccessPolicy.SYSTEM_ONLY, citizenRequest.metadata(),
                AuthorizationPurpose.SYSTEM_ANALYSIS)), AuthorizationDecision.Reason.BACKEND_IDENTITY_REQUIRED);
        assertTrue(evaluator.evaluate(request(backend(), AccessPolicy.BACKEND_ONLY, citizenRequest.metadata(),
                AuthorizationPurpose.SYSTEM_ANALYSIS)).isAllowed());
    }

    @Test
    void purposeAndSensitivityAreAlwaysTrustedRequiredContext() {
        assertDenied(evaluator.evaluate(request(citizen(), AccessPolicy.OWNER_ONLY, metadata("citizen", null,
                DataSensitivity.LOW, AuthorizationPurpose.REPORTING, false, false), AuthorizationPurpose.SELF_SERVICE)),
                AuthorizationDecision.Reason.PURPOSE_MISMATCH);
        assertDenied(evaluator.evaluate(request(citizen(), AccessPolicy.OWNER_ONLY, metadata("citizen", null,
                null, AuthorizationPurpose.SELF_SERVICE, false, false), AuthorizationPurpose.SELF_SERVICE)),
                AuthorizationDecision.Reason.MISSING_SENSITIVITY);
    }

    @Test
    void unknownResourceActionAndPolicyContextFailClosed() {
        assertDenied(evaluator.evaluate(new AuthorizationRequest(citizen(), null, AuthorizationAction.READ,
                AccessPolicy.OWNER_ONLY, metadata("citizen", null, DataSensitivity.LOW, AuthorizationPurpose.SELF_SERVICE, false, false),
                AuthorizationPurpose.SELF_SERVICE)), AuthorizationDecision.Reason.UNKNOWN_RESOURCE_OR_ACTION);
        assertDenied(evaluator.evaluate(new AuthorizationRequest(citizen(), AuthorizationResource.USER_PROFILE, null,
                AccessPolicy.OWNER_ONLY, metadata("citizen", null, DataSensitivity.LOW, AuthorizationPurpose.SELF_SERVICE, false, false),
                AuthorizationPurpose.SELF_SERVICE)), AuthorizationDecision.Reason.UNKNOWN_RESOURCE_OR_ACTION);
        assertDenied(evaluator.evaluate(new AuthorizationRequest(citizen(), AuthorizationResource.USER_PROFILE, AuthorizationAction.READ,
                null, null, null)), AuthorizationDecision.Reason.MISSING_POLICY_CONTEXT);
    }

    @Test
    void decisionIsDeterministicAndDoesNotExposeMutableMetadata() {
        AuthorizationRequest request = request(citizen(), AccessPolicy.OWNER_ONLY, metadata("citizen", null,
                DataSensitivity.LOW, AuthorizationPurpose.SELF_SERVICE, false, false), AuthorizationPurpose.SELF_SERVICE);
        AuthorizationDecision first = evaluator.evaluate(request);
        AuthorizationDecision second = evaluator.evaluate(request);
        assertEquals(first, second);
        assertFalse(request.metadata().ownerUid().isBlank());
    }

    private AuthorizationRequest request(AuthenticationContext context, AccessPolicy policy,
            TrustedResourceMetadata metadata, AuthorizationPurpose purpose) {
        return new AuthorizationRequest(context, AuthorizationResource.USER_PROFILE, AuthorizationAction.READ, policy, metadata, purpose);
    }

    private TrustedResourceMetadata metadata(String owner, String assigned, DataSensitivity sensitivity,
            AuthorizationPurpose purpose, boolean ownershipAmbiguous, boolean assignmentAmbiguous) {
        return TrustedResourceMetadata.fromTrustedSource(owner, "trusted-service", assigned, sensitivity, purpose,
                ownershipAmbiguous, assignmentAmbiguous);
    }

    private AuthenticationContext citizen() {
        return context("citizen", AuthenticationState.AUTHENTICATED_CITIZEN, Set.of(TrustedRole.CITIZEN));
    }

    private AuthenticationContext staff() {
        return context("staff", AuthenticationState.AUTHENTICATED_STAFF, Set.of(TrustedRole.CITIZEN, TrustedRole.STAFF));
    }

    private AuthenticationContext backend() {
        return context("backend", AuthenticationState.AUTHENTICATED_BACKEND, Set.of(TrustedRole.BACKEND));
    }

    private AuthenticationContext context(String uid, AuthenticationState state, Set<TrustedRole> roles) {
        Instant now = Instant.parse("2026-01-01T00:00:00Z");
        return new AuthenticationContext(uid, state, roles, now, now.plusSeconds(300));
    }

    private void assertDenied(AuthorizationDecision decision, AuthorizationDecision.Reason reason) {
        assertFalse(decision.isAllowed());
        assertEquals(reason, decision.reason());
    }
}
