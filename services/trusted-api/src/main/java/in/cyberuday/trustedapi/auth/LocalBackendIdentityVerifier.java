package in.cyberuday.trustedapi.auth;

import in.cyberuday.trustedapi.config.TrustedApiProperties;
import java.time.Instant;
import org.springframework.context.annotation.Profile;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

/** Local-only verifier for one deterministic test service; it is not a production credential scheme. */
@Component
@Profile("local")
public final class LocalBackendIdentityVerifier implements BackendIdentityVerifier {
    private final TrustedApiProperties properties;
    private final Environment environment;

    public LocalBackendIdentityVerifier(TrustedApiProperties properties, Environment environment) {
        this.properties = properties;
        this.environment = environment;
    }

    @Override
    public BackendIdentity verify(BackendCredential credential) {
        if (!environment.matchesProfiles("local") || !properties.getLocalTestBackendIdentity().isEnabled()
                || !"local-test-backend-identity".equals(credential.value())) {
            throw new BackendIdentityVerificationException();
        }
        Instant now = Instant.now();
        return new BackendIdentity(
                "local-analysis-worker", BackendIdentityType.BACKEND, "local", now.minusSeconds(30), now.plusSeconds(300));
    }
}
