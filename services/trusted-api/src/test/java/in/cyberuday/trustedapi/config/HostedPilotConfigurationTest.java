package in.cyberuday.trustedapi.config;

import static org.junit.jupiter.api.Assertions.*;

import java.nio.file.Path;
import java.util.Set;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.mock.env.MockEnvironment;

class HostedPilotConfigurationTest {
    @TempDir Path temporary;
    private final String host = "aws-0-ap-south-1.pooler.supabase.com";
    private final String ref = "abcdefghijklmnopqrst";

    @Test
    void forcesVerifiedTlsTheSessionPortAndTheRuntimeRole() throws Exception {
        var cert = java.nio.file.Files.createFile(temporary.resolve("test-ca.crt"));
        var source = HostedPilotConfiguration.pilotPostgres(host, ref, "unit-test-placeholder", cert.toString());
        assertEquals("verify-full", source.getSslMode());
        assertEquals(cert.toString(), source.getSslRootCert());
        assertArrayEquals(new int[] {5432}, source.getPortNumbers());
        assertEquals("cyber_uday_runtime." + ref, source.getUser());
        assertEquals("trusted_api", source.getCurrentSchema());
    }

    @Test
    void rejectsOtherHostsAndMissingExternalConfiguration() throws Exception {
        var cert = java.nio.file.Files.createFile(temporary.resolve("test-ca.crt"));
        for (String rejected : Set.of("127.0.0.1", "pooler.supabase.com", "aws-0-ap-southeast-1.pooler.supabase.com",
                host + ":6543", host + "?sslmode=disable", host + ".example.test")) {
            assertThrows(IllegalStateException.class, () ->
                    HostedPilotConfiguration.pilotPostgres(rejected, ref, "unit-test-placeholder", cert.toString()));
        }
        assertThrows(IllegalStateException.class, () ->
                HostedPilotConfiguration.pilotPostgres(host, ref, "", cert.toString()));
        assertThrows(IllegalStateException.class, () ->
                HostedPilotConfiguration.pilotPostgres(host, ref, "unit-test-placeholder", "missing"));
    }

    @Test
    void hostedProfileRejectsFixtureProfilesAndSettings() {
        var settings = new TrustedApiProperties();
        assertDoesNotThrow(() -> ProfileSafetyValidator.validate(Set.of("hosted-pilot"), settings));
        for (String profile : Set.of("local", "postgres-local", "firebase-test", "auth-emulator-local",
                "referrals-local", "passkeys-local", "production")) {
            assertThrows(IllegalStateException.class, () ->
                    ProfileSafetyValidator.validate(Set.of("hosted-pilot", profile), settings));
        }
        settings.getLocalTestAuth().setEnabled(true);
        assertThrows(IllegalStateException.class, () ->
                ProfileSafetyValidator.validate(Set.of("hosted-pilot"), settings));
        settings.getLocalTestAuth().setEnabled(false);
        settings.getLocalTestBackendIdentity().setEnabled(true);
        assertThrows(IllegalStateException.class, () ->
                ProfileSafetyValidator.validate(Set.of("hosted-pilot"), settings));
    }

    @Test
    void enrollmentIsDenyAllWhenEmptyAndRejectsWildcard() {
        assertTrue(new HostedPilotConfiguration.PilotEnrollment(Set.of()).uids().isEmpty());
        assertThrows(IllegalStateException.class, () -> new HostedPilotConfiguration.PilotEnrollment(Set.of("*")));
    }

    @Test
    void hostedStartupRejectsEmulatorOverridesAndFlyway() {
        var emulator = new MockEnvironment().withProperty("FIREBASE_AUTH_EMULATOR_HOST", "127.0.0.1:9099");
        emulator.setActiveProfiles("hosted-pilot");
        assertThrows(IllegalStateException.class, () ->
                ProfileSafetyValidator.validateEmulator(emulator, new TrustedApiProperties(), "127.0.0.1:9099"));

        var migration = new MockEnvironment().withProperty("spring.flyway.enabled", "true");
        migration.setActiveProfiles("hosted-pilot");
        assertThrows(IllegalStateException.class, () ->
                new ProfileSafetyValidator(migration, new TrustedApiProperties()).afterPropertiesSet());
    }
}
