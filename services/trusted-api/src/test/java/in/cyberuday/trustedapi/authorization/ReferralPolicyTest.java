package in.cyberuday.trustedapi.authorization;

import static org.junit.jupiter.api.Assertions.*;
import in.cyberuday.trustedapi.auth.*;
import in.cyberuday.trustedapi.referral.Referral;
import java.time.Instant;
import java.util.*;
import org.junit.jupiter.api.Test;

class ReferralPolicyTest {
    private final UUID incident = UUID.randomUUID(), team = UUID.randomUUID(), receiver = UUID.randomUUID();
    private final AuthorizationPolicyEvaluator evaluator = new AuthorizationPolicyEvaluator();
    private AuthenticationContext actor(TrustedRole role) {
        return new AuthenticationContext("test-actor", switch (role) {
            case STAFF -> AuthenticationState.AUTHENTICATED_STAFF;
            case EXTERNAL_REVIEWER -> AuthenticationState.AUTHENTICATED_EXTERNAL_REVIEWER;
            default -> AuthenticationState.AUTHENTICATED_CITIZEN;
        }, Set.of(role), Instant.now().minusSeconds(5), Instant.now().plusSeconds(300));
    }
    private AuthorizationRequest request(TrustedRole role, AuthorizationAction action, ReferralScope scope) {
        return new AuthorizationRequest(actor(role), AuthorizationResource.REFERRAL, action, AccessPolicy.REFERRAL_SCOPE,
                scope == null ? null : TrustedResourceMetadata.forReferral(scope), AuthorizationPurpose.INCIDENT_INVESTIGATION);
    }
    private ReferralScope scope(ReferralScope.ActorType type, UUID org) {
        return new ReferralScope(incident, team, receiver, "test-actor", incident, org, type);
    }

    @Test void teamAndReviewerHaveDifferentAllowedActions() {
        var teamScope = scope(ReferralScope.ActorType.TEAM, team);
        var external = scope(ReferralScope.ActorType.EXTERNAL_REVIEWER, receiver);
        for (var action : List.of(AuthorizationAction.CREATE, AuthorizationAction.READ, AuthorizationAction.UPDATE))
            assertTrue(evaluator.evaluate(request(TrustedRole.STAFF, action, teamScope)).isAllowed());
        assertFalse(evaluator.evaluate(request(TrustedRole.STAFF, AuthorizationAction.REVIEW, teamScope)).isAllowed());
        assertTrue(evaluator.evaluate(request(TrustedRole.EXTERNAL_REVIEWER, AuthorizationAction.REVIEW, external)).isAllowed());
        assertTrue(evaluator.evaluate(request(TrustedRole.EXTERNAL_REVIEWER, AuthorizationAction.READ, external)).isAllowed());
        assertFalse(evaluator.evaluate(request(TrustedRole.EXTERNAL_REVIEWER, AuthorizationAction.CREATE, external)).isAllowed());
        assertFalse(evaluator.evaluate(request(TrustedRole.EXTERNAL_REVIEWER, AuthorizationAction.UPDATE, external)).isAllowed());
    }

    @Test void missingOrCrossOrganizationCaseAndActorGrantsFailClosed() {
        for (var scope : Arrays.asList(null, scope(ReferralScope.ActorType.TEAM, receiver),
                new ReferralScope(incident, team, receiver, "test-actor", UUID.randomUUID(), team, ReferralScope.ActorType.TEAM),
                new ReferralScope(incident, team, receiver, "other-actor", incident, team, ReferralScope.ActorType.TEAM),
                new ReferralScope(incident, team, null, "test-actor", incident, team, ReferralScope.ActorType.TEAM))) {
            assertFalse(evaluator.evaluate(request(TrustedRole.STAFF, AuthorizationAction.READ, scope)).isAllowed());
        }
        assertFalse(evaluator.evaluate(request(TrustedRole.EXTERNAL_REVIEWER, AuthorizationAction.READ,
                scope(ReferralScope.ActorType.EXTERNAL_REVIEWER, team))).isAllowed());
    }

    @Test void ordinaryCitizensBackendAndStaffWithoutReviewerRoleCannotBecomeReviewers() {
        for (var role : List.of(TrustedRole.CITIZEN, TrustedRole.STAFF, TrustedRole.BACKEND))
            assertFalse(evaluator.evaluate(request(role, AuthorizationAction.READ,
                    scope(ReferralScope.ActorType.EXTERNAL_REVIEWER, receiver))).isAllowed());
    }

    @Test void expiredIdentityCannotUseAValidGrant() {
        var auth = new AuthenticationContext("test-actor", AuthenticationState.AUTHENTICATED_STAFF,
                Set.of(TrustedRole.STAFF), Instant.now().minusSeconds(100), Instant.now().minusSeconds(1));
        assertFalse(evaluator.evaluate(new AuthorizationRequest(auth, AuthorizationResource.REFERRAL, AuthorizationAction.READ,
                AccessPolicy.REFERRAL_SCOPE, TrustedResourceMetadata.forReferral(scope(ReferralScope.ActorType.TEAM, team)),
                AuthorizationPurpose.INCIDENT_INVESTIGATION)).isAllowed());
    }

    @Test void boundedEvidenceAndUncertaintyAreValuePreserving() {
        var evidence = new ArrayList<UUID>(List.of(UUID.randomUUID()));
        var now = Instant.now();
        for (var status : Referral.AnalysisStatus.values()) {
            var ref = new Referral(UUID.randomUUID(), incident, team, receiver, Referral.Status.SUBMITTED, status,
                    Referral.Severity.UNKNOWN, Referral.Priority.URGENT, "test-actor", now, now, evidence, 1);
            assertEquals(status, ref.analysisStatus());
            assertEquals(Referral.Severity.UNKNOWN, ref.severity());
            assertThrows(UnsupportedOperationException.class, () -> ref.evidenceReferences().clear());
            if (status != Referral.AnalysisStatus.COMPLETE) {
                assertThrows(IllegalArgumentException.class, () -> new Referral(UUID.randomUUID(), incident, team, receiver,
                        Referral.Status.SUBMITTED, status, Referral.Severity.LOW, Referral.Priority.ROUTINE,
                        "test-actor", now, now, evidence, 1));
            }
        }
        assertThrows(IllegalArgumentException.class, () -> new Referral(UUID.randomUUID(), incident, team, receiver,
                Referral.Status.SUBMITTED, Referral.AnalysisStatus.UNKNOWN, Referral.Severity.UNKNOWN, Referral.Priority.ROUTINE,
                "test-actor", now, now, Collections.nCopies(17, UUID.randomUUID()), 1));
    }
}
