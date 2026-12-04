package in.cyberuday.trustedapi.auth;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import in.cyberuday.trustedapi.config.TrustedApiProperties;
import java.time.Instant;
import java.util.Map;
import org.junit.jupiter.api.Test;

class FirebaseIdTokenVerifierTest {

    @Test
    void malformedAndRejectedTokensFailClosed() {
        FirebaseIdTokenVerifier verifier = verifier((token, checkRevoked) -> {
            throw new TokenVerificationException();
        });

        assertThrows(TokenVerificationException.class, () -> verifier.verify("malformed"));
        assertThrows(TokenVerificationException.class, () -> verifier.verify("invalid-signature"));
        assertThrows(TokenVerificationException.class, () -> verifier.verify("wrong-issuer"));
        assertThrows(TokenVerificationException.class, () -> verifier.verify("wrong-audience"));
        assertThrows(TokenVerificationException.class, () -> verifier.verify("expired"));
    }

    @Test
    void verifiedFirebaseIdentityMapsUidAndOnlyControlledClaimNames() {
        Instant issuedAt = Instant.parse("2026-01-01T00:00:00Z");
        Instant expiresAt = Instant.parse("2026-01-01T01:00:00Z");
        FirebaseIdTokenVerifier verifier = verifier((token, checkRevoked) -> new FirebaseVerifiedToken(
                "verified-user",
                Map.of(
                        "cyberUdayStaff", true,
                        "backend", true,
                        "email", "not-exposed@example.invalid",
                        "name", "not-exposed",
                        "arbitraryRole", "staff"
                ),
                issuedAt,
                expiresAt
        ));

        VerifiedIdentity identity = verifier.verify("deterministic-fixture");
        AuthenticationContext context = AuthenticationContext.from(identity);

        assertEquals("verified-user", context.uid());
        assertEquals(AuthenticationState.AUTHENTICATED_CITIZEN, context.state());
        assertTrue(identity.claims().contains("firebase-claim:cyberUdayStaff"));
        assertFalse(identity.claims().contains("firebase-claim:email"));
        assertFalse(identity.claims().contains("firebase-claim:arbitraryRole"));
        assertFalse(context.roles().contains(TrustedRole.STAFF));
        assertFalse(context.roles().contains(TrustedRole.BACKEND));
        assertEquals(AuthenticationState.AUTHENTICATED_CITIZEN, context.state());
    }

    @Test
    void revocationPolicyIsPassedToTheTrustedDecoder() {
        boolean[] revocationCheck = new boolean[1];
        FirebaseIdTokenVerifier verifier = verifier((token, checkRevoked) -> {
            revocationCheck[0] = checkRevoked;
            Instant now = Instant.now();
            return new FirebaseVerifiedToken("verified-user", Map.of(), now.minusSeconds(1), now.plusSeconds(60));
        });

        verifier.verify("deterministic-fixture");

        assertTrue(revocationCheck[0]);
    }

    @Test
    void missingFirebaseProjectConfigurationFailsClosedBeforeDecoding() {
        TrustedApiProperties properties = new TrustedApiProperties();
        properties.getFirebaseIdToken().setEnabled(true);
        FirebaseIdTokenVerifier verifier = new FirebaseIdTokenVerifier(
                (token, checkRevoked) -> {
                    throw new AssertionError("Decoder must not run without project configuration.");
                },
                properties
        );

        assertThrows(TokenVerificationException.class, () -> verifier.verify("any-token"));
    }

    private FirebaseIdTokenVerifier verifier(FirebaseTokenDecoder decoder) {
        TrustedApiProperties properties = new TrustedApiProperties();
        properties.getFirebaseIdToken().setEnabled(true);
        properties.getFirebaseIdToken().setProjectId("non-production-project");
        properties.getFirebaseIdToken().setCheckRevoked(true);
        return new FirebaseIdTokenVerifier(decoder, properties);
    }
}
