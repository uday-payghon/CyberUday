package in.cyberuday.trustedapi.config;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.Set;
import org.junit.jupiter.api.Test;

class ProfileSafetyValidatorTest {
    @Test
    void passkeysCannotActivateWithoutIsolatedEmulatorOrInProtectedDeployments() {
        for (var profile : Set.of("staging", "production", "prod", "release")) {
            assertThrows(IllegalStateException.class, () -> ProfileSafetyValidator.validate(
                    Set.of(profile, "passkeys-local", "local", "postgres-local", "referrals-local", "auth-emulator-local"), new TrustedApiProperties()));
        }
        assertThrows(IllegalStateException.class, () -> ProfileSafetyValidator.validate(Set.of("passkeys-local"), new TrustedApiProperties()));
        assertDoesNotThrow(() -> ProfileSafetyValidator.validate(Set.of("passkeys-local", "auth-emulator-local", "local", "postgres-local", "referrals-local"), new TrustedApiProperties()));
    }
    @Test
    void referralsRequireExplicitLocalPostgresAndCannotEnterProtectedEnvironments() {
        assertDoesNotThrow(() -> ProfileSafetyValidator.validate(Set.of("local", "postgres-local", "referrals-local"), new TrustedApiProperties()));
        for (var profiles : java.util.List.of(Set.of("referrals-local"), Set.of("local", "referrals-local"),
                Set.of("production", "referrals-local"), Set.of("staging", "local", "postgres-local", "referrals-local"))) {
            assertThrows(IllegalStateException.class, () -> ProfileSafetyValidator.validate(profiles, new TrustedApiProperties()));
        }
    }
    @Test
    void defaultProfilesLeaveFixturesDisabled() {
        assertDoesNotThrow(() -> ProfileSafetyValidator.validate(Set.of(), new TrustedApiProperties()));
    }

    @Test
    void stagingProfileIsAcceptedOnlyWithoutLocalFixtureConfiguration() {
        assertDoesNotThrow(() -> ProfileSafetyValidator.validate(Set.of("staging"), new TrustedApiProperties()));
    }

    @Test
    void stagingCannotCombineWithLocalFixtureProfile() {
        assertThrows(IllegalStateException.class, () ->
                ProfileSafetyValidator.validate(Set.of("staging", "local"), new TrustedApiProperties()));
    }

    @Test
    void productionCannotEnableLocalFixtureAuthenticationByProperty() {
        TrustedApiProperties properties = new TrustedApiProperties();
        properties.getLocalTestAuth().setEnabled(true);

        assertThrows(IllegalStateException.class, () ->
                ProfileSafetyValidator.validate(Set.of("production"), properties));
    }

    @Test
    void firebaseTestCannotBeCombinedWithLocalFixtures() {
        assertThrows(IllegalStateException.class, () ->
                ProfileSafetyValidator.validate(Set.of("firebase-test", "local"), new TrustedApiProperties()));
    }

    @Test
    void postgresLocalRequiresExplicitLocalProfile() {
        assertThrows(IllegalStateException.class, () ->
                ProfileSafetyValidator.validate(Set.of("postgres-local"), new TrustedApiProperties()));
    }
}
