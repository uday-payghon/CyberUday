package in.cyberuday.trustedapi.web;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
import static org.junit.jupiter.api.Assertions.assertFalse;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
class DefaultProfileFailClosedTest {
    @Autowired private org.springframework.context.ApplicationContext applicationContext;

    @Test
    void referralsAreUnavailableByDefault() {
        assertFalse(applicationContext.containsBean("referralController"));
        assertFalse(applicationContext.containsBean("referralService"));
        assertFalse(applicationContext.containsBean("postgresReferralRepository"));
        assertFalse(applicationContext.containsBean("localPasskeyController"));
        assertFalse(applicationContext.containsBean("localPasskeyService"));
        assertFalse(applicationContext.containsBean("passkeyCredentials"));
    }

    @Autowired
    private MockMvc mockMvc;

    @Test
    void defaultProfileDoesNotAcceptFixtureTokens() throws Exception {
        mockMvc.perform(get("/api/test/authenticated")
                        .header("Authorization", "Bearer local-test-citizen-token"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("unauthenticated"));
    }

    @Test
    void defaultProfileCannotActivateLocalBackendIdentity() throws Exception {
        mockMvc.perform(get("/api/test/authenticated")
                        .header("Authorization", "Backend local-test-backend-identity"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("unauthenticated"));
    }

    @Test
    void defaultReadinessDoesNotClaimExternalServicesAreReady() throws Exception {
        mockMvc.perform(get("/readiness"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.application").value("APPLICATION_READY"))
                .andExpect(jsonPath("$.externalDependencies").value("NOT_CONFIGURED"));
    }

    @Test
    void authenticationFailuresDoNotReflectSensitiveRequestInput() throws Exception {
        String sensitiveValue = "sensitive-request-value";
        String body = mockMvc.perform(get("/api/test/authenticated")
                        .header("Authorization", "Bearer " + sensitiveValue))
                .andExpect(status().isUnauthorized())
                .andReturn().getResponse().getContentAsString();

        assertFalse(body.contains(sensitiveValue));
    }
}
