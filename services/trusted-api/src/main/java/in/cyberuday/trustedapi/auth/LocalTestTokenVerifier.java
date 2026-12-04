package in.cyberuday.trustedapi.auth;

import java.time.Instant;
import java.util.Set;
import in.cyberuday.trustedapi.config.TrustedApiProperties;
import org.springframework.core.env.Environment;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/**
 * Profile-gated fixture verifier for local tests only. It deliberately accepts
 * a tiny fixed set of opaque fixture values and must never verify Firebase tokens.
 */
@Component
@Profile("!firebase-test & !auth-emulator-local & !hosted-pilot")
public final class LocalTestTokenVerifier implements TokenVerifier {

    private final TrustedApiProperties properties;
    private final Environment environment;

    public LocalTestTokenVerifier(TrustedApiProperties properties, Environment environment) {
        this.properties = properties;
        this.environment = environment;
    }

    @Override
    public VerifiedIdentity verify(String bearerToken) {
        if (!environment.matchesProfiles("local") || !properties.getLocalTestAuth().isEnabled()) {
            throw new TokenVerificationException();
        }
        Instant now = Instant.now();
        return switch (bearerToken) {
            case "local-test-citizen-token" -> identity("local-citizen", Set.of("citizen"), now);
            case "local-test-staff-token" -> identity("local-staff", Set.of("citizen", "staff"), now);
            case "local-test-unassigned-staff-token" -> identity("local-unassigned-staff", Set.of("citizen", "staff"), now);
            case "local-test-reviewer-token" -> identity("local-reviewer", Set.of("local-fixture-external-reviewer"), now);
            case "local-test-unknown-role-token" -> identity("local-unknown", Set.of("unknown"), now);
            case "local-test-expired-token" -> throw new TokenVerificationException();
            default -> throw new TokenVerificationException();
        };
    }

    private VerifiedIdentity identity(String uid, Set<String> claims, Instant now) {
        return new VerifiedIdentity(uid, claims, now.minusSeconds(30), now.plusSeconds(300));
    }
}
