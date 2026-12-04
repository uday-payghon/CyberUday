package in.cyberuday.trustedapi.config;
import static org.junit.jupiter.api.Assertions.*;
import java.util.Set;
import org.junit.jupiter.api.Test;
import org.springframework.mock.env.MockEnvironment;

class EmulatorTrustSafetyTest {
    @Test void emulatorEnvironmentIsRejectedOutsideExplicitLocalProfile() {
        for (String profile : new String[]{"default","staging","production","release","firebase-test","local"}) {
            var env=new MockEnvironment().withProperty("FIREBASE_AUTH_EMULATOR_HOST","127.0.0.1:19099");
            env.setActiveProfiles(profile);
            assertThrows(IllegalStateException.class,()->ProfileSafetyValidator.validateEmulator(env,new TrustedApiProperties()));
        }
    }
    @Test void unsafeProfileCombinationsAndFixturesAreRejected() {
        for (var profiles : java.util.List.of(Set.of("auth-emulator-local"),
                Set.of("auth-emulator-local","local","postgres-local","referrals-local","production"),
                Set.of("auth-emulator-local","local","postgres-local","referrals-local","release"))) {
            assertThrows(IllegalStateException.class,()->ProfileSafetyValidator.validate(profiles,new TrustedApiProperties()));
        }
    }
    @Test void springPropertyCannotHideSdkEmulatorEnvironment() {
        var env=new MockEnvironment().withProperty("FIREBASE_AUTH_EMULATOR_HOST","");
        env.setActiveProfiles("production");
        assertThrows(IllegalStateException.class,()->ProfileSafetyValidator.validateEmulator(env,new TrustedApiProperties(),"127.0.0.1:19099"));
    }
    @Test void explicitLoopbackDemoProjectIsRequired() {
        var p=new TrustedApiProperties(); p.getFirebaseIdToken().setEnabled(true); p.getFirebaseIdToken().setProjectId("demo-r5");
        var env=new MockEnvironment().withProperty("FIREBASE_AUTH_EMULATOR_HOST","127.0.0.1:19099")
                .withProperty("server.address","127.0.0.1").withProperty("cyber-uday.local-browser-origin","http://127.0.0.1:8898");
        env.setActiveProfiles("auth-emulator-local");
        assertDoesNotThrow(()->ProfileSafetyValidator.validateEmulator(env,p,"127.0.0.1:19099"));
        assertThrows(IllegalStateException.class,()->ProfileSafetyValidator.validateEmulator(env,p,null));
        p.getFirebaseIdToken().setProjectId("cyber-uday-20");
        assertThrows(IllegalStateException.class,()->ProfileSafetyValidator.validateEmulator(env,p,"127.0.0.1:19099"));
    }
}
