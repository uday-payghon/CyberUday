package in.cyberuday.trustedapi.auth;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.auth.oauth2.AccessToken;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseToken;
import in.cyberuday.trustedapi.config.TrustedApiProperties;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;
import org.springframework.core.env.Environment;
import in.cyberuday.trustedapi.config.ProfileSafetyValidator;

/**
 * `firebase-test` only decoder. It uses Application Default Credentials at
 * verification time and does not initialize Firestore, Storage, or any data API.
 */
@Component
@Profile({"firebase-test", "auth-emulator-local"})
public final class FirebaseAdminTokenDecoder implements FirebaseTokenDecoder {

    private final TrustedApiProperties properties;
    private volatile FirebaseAuth firebaseAuth;
    private final Environment environment;

    public FirebaseAdminTokenDecoder(TrustedApiProperties properties, Environment environment) {
        this.properties = properties;
        this.environment = environment;
    }

    @Override
    public FirebaseVerifiedToken decode(String bearerToken, boolean checkRevoked) {
        try {
            FirebaseToken token = firebaseAuth().verifyIdToken(bearerToken, checkRevoked);
            Map<String, Object> claims = token.getClaims();
            return new FirebaseVerifiedToken(
                    token.getUid(),
                    claims,
                    Instant.ofEpochSecond(epochClaim(claims, "iat")),
                    Instant.ofEpochSecond(epochClaim(claims, "exp"))
            );
        } catch (Exception exception) {
            throw new TokenVerificationException();
        }
    }

    private long epochClaim(Map<String, Object> claims, String name) {
        Object value = claims.get(name);
        if (!(value instanceof Number number)) {
            throw new TokenVerificationException();
        }
        return number.longValue();
    }

    private FirebaseAuth firebaseAuth() throws Exception {
        FirebaseAuth existing = firebaseAuth;
        if (existing != null) {
            return existing;
        }
        synchronized (this) {
            if (firebaseAuth != null) {
                return firebaseAuth;
            }
            String projectId = properties.getFirebaseIdToken().getProjectId();
            if (!properties.getFirebaseIdToken().isEnabled() || projectId.isBlank()) {
                throw new TokenVerificationException();
            }
            ProfileSafetyValidator.validateEmulator(environment, properties);
            boolean emulator = environment.matchesProfiles("auth-emulator-local");
            FirebaseOptions options = FirebaseOptions.builder()
                    .setCredentials(emulator
                            ? GoogleCredentials.create(new AccessToken("emulator-only-not-a-credential", null))
                            : GoogleCredentials.getApplicationDefault())
                    .setProjectId(projectId)
                    .build();
            FirebaseApp app = FirebaseApp.initializeApp(options, "trusted-api-token-verifier-" + UUID.randomUUID());
            firebaseAuth = FirebaseAuth.getInstance(app);
            return firebaseAuth;
        }
    }

    /** Same UID, no role claims; never available for a cloud/custom-token issuer. */
    public String localCustomToken(String uid) throws Exception {
        if (!environment.matchesProfiles("passkeys-local") || !environment.matchesProfiles("auth-emulator-local")) {
            throw new TokenVerificationException();
        }
        ProfileSafetyValidator.validateEmulator(environment, properties);
        var auth = firebaseAuth();
        if (auth.getUser(uid).isDisabled()) throw new TokenVerificationException();
        return auth.createCustomToken(uid);
    }
}
