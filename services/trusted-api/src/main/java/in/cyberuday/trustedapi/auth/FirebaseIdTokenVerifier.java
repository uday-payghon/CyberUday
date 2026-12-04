package in.cyberuday.trustedapi.auth;

import in.cyberuday.trustedapi.config.TrustedApiProperties;
import java.util.Set;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/**
 * Production-shaped verifier enabled only by the explicit `firebase-test`
 * profile. It never falls back to local fixture authentication.
 */
@Component
@Profile({"firebase-test", "auth-emulator-local"})
public final class FirebaseIdTokenVerifier implements TokenVerifier {

    private static final Set<String> ALLOWED_CUSTOM_CLAIMS = Set.of(
            "cyberUdayStaff",
            "cyberUdayRole",
            "cyberUdayRoleVersion"
    );

    private final FirebaseTokenDecoder decoder;
    private final TrustedApiProperties properties;

    public FirebaseIdTokenVerifier(FirebaseTokenDecoder decoder, TrustedApiProperties properties) {
        this.decoder = decoder;
        this.properties = properties;
    }

    @Override
    public VerifiedIdentity verify(String bearerToken) {
        TrustedApiProperties.FirebaseIdToken configuration = properties.getFirebaseIdToken();
        if (!configuration.isEnabled() || configuration.getProjectId().isBlank()) {
            throw new TokenVerificationException();
        }
        FirebaseVerifiedToken token = decoder.decode(bearerToken, configuration.isCheckRevoked());
        return new VerifiedIdentity(
                token.uid(),
                token.claims().keySet().stream()
                        .filter(ALLOWED_CUSTOM_CLAIMS::contains)
                        .map(claim -> "firebase-claim:" + claim)
                        .collect(java.util.stream.Collectors.toUnmodifiableSet()),
                token.issuedAt(),
                token.expiresAt()
        );
    }
}
