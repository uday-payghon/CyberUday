package in.cyberuday.trustedapi.auth;

import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Default fail-closed production placeholder until a real server-side identity mechanism is configured. */
@Component
@Profile("!local")
public final class UnavailableBackendIdentityVerifier implements BackendIdentityVerifier {
    @Override
    public BackendIdentity verify(BackendCredential credential) {
        throw new BackendIdentityVerificationException();
    }
}
