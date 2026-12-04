package in.cyberuday.trustedapi.config;

import java.util.Arrays;
import java.util.Set;
import org.springframework.beans.factory.InitializingBean;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

/** Rejects local/test-only configuration before a staging or production deployment can start. */
@Component
public final class ProfileSafetyValidator implements InitializingBean {
    private static final Set<String> PROTECTED_DEPLOYMENT_PROFILES = Set.of("staging", "production", "prod", "release");

    private final Environment environment;
    private final TrustedApiProperties properties;

    public ProfileSafetyValidator(Environment environment, TrustedApiProperties properties) {
        this.environment = environment;
        this.properties = properties;
    }

    @Override
    public void afterPropertiesSet() {
        validate(Set.copyOf(Arrays.asList(environment.getActiveProfiles())), properties);
        validateEmulator(environment, properties);
        if (environment.matchesProfiles("hosted-pilot")
                && environment.getProperty("spring.flyway.enabled", Boolean.class, false)) {
            throw new IllegalStateException("Hosted pilot cannot run database migrations at startup.");
        }
    }

    static void validate(Set<String> activeProfiles, TrustedApiProperties properties) {
        boolean protectedDeployment = activeProfiles.stream().anyMatch(PROTECTED_DEPLOYMENT_PROFILES::contains);
        boolean localProfile = activeProfiles.contains("local");
        boolean postgresLocalProfile = activeProfiles.contains("postgres-local");
        boolean firebaseTestProfile = activeProfiles.contains("firebase-test");
        boolean referralsLocal = activeProfiles.contains("referrals-local");
        if (activeProfiles.contains("hosted-pilot") && (
                !activeProfiles.equals(Set.of("hosted-pilot"))
                || properties.getLocalTestAuth().isEnabled() || properties.getLocalTestBackendIdentity().isEnabled())) {
            throw new IllegalStateException("Hosted pilot must run without other profiles or test authentication.");
        }
        if (activeProfiles.contains("passkeys-local") && (!activeProfiles.contains("auth-emulator-local")
                || protectedDeployment)) {
            throw new IllegalStateException("Passkeys require the isolated Auth emulator profile.");
        }
        if (activeProfiles.contains("auth-emulator-local") && (protectedDeployment || firebaseTestProfile
                || !localProfile || !postgresLocalProfile || !referralsLocal
                || properties.getLocalTestAuth().isEnabled() || properties.getLocalTestBackendIdentity().isEnabled())) {
            throw new IllegalStateException("Unsafe emulator profile configuration.");
        }

        if (referralsLocal && (!localProfile || !postgresLocalProfile || protectedDeployment)) {
            throw new IllegalStateException("Unsafe profile configuration.");
        }

        if (postgresLocalProfile && !localProfile) {
            throw new IllegalStateException("Unsafe profile configuration.");
        }
        if (firebaseTestProfile && (localProfile || postgresLocalProfile)) {
            throw new IllegalStateException("Unsafe profile configuration.");
        }
        if (protectedDeployment && (localProfile || postgresLocalProfile || firebaseTestProfile
                || properties.getLocalTestAuth().isEnabled()
                || properties.getLocalTestBackendIdentity().isEnabled())) {
            throw new IllegalStateException("Unsafe profile configuration.");
        }
    }

    public static void validateEmulator(Environment env, TrustedApiProperties properties) {
        validateEmulator(env, properties, System.getenv("FIREBASE_AUTH_EMULATOR_HOST"));
    }

    static void validateEmulator(Environment env, TrustedApiProperties properties, String processHost) {
        boolean local = env.matchesProfiles("auth-emulator-local");
        String host = env.getProperty("FIREBASE_AUTH_EMULATOR_HOST", "");
        // Spring properties must not mask the process environment used by Admin SDK.
        if (processHost != null && !processHost.isBlank() && (!local || !processHost.equals(host))) {
            throw new IllegalStateException("Emulator process environment is forbidden here.");
        }
        if (local && (processHost == null || processHost.isBlank())) {
            throw new IllegalStateException("Admin SDK emulator environment is required.");
        }
        if (!local && !host.isBlank()) throw new IllegalStateException("Emulator trust is forbidden here.");
        if (local) {
            String project = properties.getFirebaseIdToken().getProjectId();
            String origin = env.getProperty("cyber-uday.local-browser-origin", "");
            if (!host.matches("127\\.0\\.0\\.1:[1-9][0-9]{0,4}")
                    || Integer.parseInt(host.substring(host.indexOf(':') + 1)) > 65535
                    || !project.matches("demo-[a-z0-9-]{1,50}") || !properties.getFirebaseIdToken().isEnabled()
                    || !"127.0.0.1".equals(env.getProperty("server.address"))
                    || !origin.matches(env.matchesProfiles("passkeys-local")
                            ? "http://localhost:[1-9][0-9]{0,4}" : "http://127\\.0\\.0\\.1:[1-9][0-9]{0,4}")
                    || Integer.parseInt(origin.substring(origin.lastIndexOf(':') + 1)) > 65535) {
                throw new IllegalStateException("Explicit isolated emulator configuration required.");
            }
        }
    }
}
