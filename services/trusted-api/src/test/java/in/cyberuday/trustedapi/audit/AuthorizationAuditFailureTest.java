package in.cyberuday.trustedapi.audit;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertThrows;

import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import in.cyberuday.trustedapi.auth.TrustedRole;
import in.cyberuday.trustedapi.authorization.AccessPolicy;
import in.cyberuday.trustedapi.authorization.AuthorizationAction;
import in.cyberuday.trustedapi.authorization.AuthorizationDeniedException;
import in.cyberuday.trustedapi.authorization.AuthorizationGuard;
import in.cyberuday.trustedapi.authorization.AuthorizationPolicyEvaluator;
import in.cyberuday.trustedapi.authorization.AuthorizationPurpose;
import in.cyberuday.trustedapi.authorization.AuthorizationRequest;
import in.cyberuday.trustedapi.authorization.AuthorizationResource;
import in.cyberuday.trustedapi.authorization.DataSensitivity;
import in.cyberuday.trustedapi.authorization.TrustedResourceMetadata;
import java.time.Instant;
import java.util.Set;
import org.junit.jupiter.api.Test;

class AuthorizationAuditFailureTest {
    private final AuthorizationGuard guard = new AuthorizationGuard(
            new AuthorizationPolicyEvaluator(),
            new AuthorizationAuditRecorder(event -> { throw new AuthorizationAuditWriteException(); }));

    @Test
    void failedAuditWriteCannotChangeAnAllowedDecision() {
        assertDoesNotThrow(() -> guard.requireAllowed(allowedRequest(), auditContext()));
    }

    @Test
    void failedAuditWriteCannotChangeADeniedDecisionIntoAccess() {
        AuthorizationRequest denied = new AuthorizationRequest(
                citizen(), AuthorizationResource.USER_PROFILE, AuthorizationAction.READ, AccessPolicy.OWNER_ONLY,
                TrustedResourceMetadata.fromTrustedSource(
                        "someone-else", "trusted-test", null, DataSensitivity.LOW,
                        AuthorizationPurpose.SELF_SERVICE, false, false),
                AuthorizationPurpose.SELF_SERVICE);
        assertThrows(AuthorizationDeniedException.class, () -> guard.requireAllowed(denied, auditContext()));
    }

    private AuthorizationRequest allowedRequest() {
        return new AuthorizationRequest(
                citizen(), AuthorizationResource.USER_PROFILE, AuthorizationAction.READ, AccessPolicy.OWNER_ONLY,
                TrustedResourceMetadata.fromTrustedSource(
                        "citizen", "trusted-test", null, DataSensitivity.LOW,
                        AuthorizationPurpose.SELF_SERVICE, false, false),
                AuthorizationPurpose.SELF_SERVICE);
    }

    private AuthenticationContext citizen() {
        Instant now = Instant.parse("2026-01-01T00:00:00Z");
        return new AuthenticationContext(
                "citizen", AuthenticationState.AUTHENTICATED_CITIZEN, Set.of(TrustedRole.CITIZEN), now, now.plusSeconds(60));
    }

    private AuthorizationAuditContext auditContext() {
        return AuthorizationAuditContext.forTrustedResource("test-profile");
    }
}
