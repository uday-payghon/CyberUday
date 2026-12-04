package in.cyberuday.trustedapi.web;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("firebase-test")
class FirebaseTestProfileFailClosedTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void firebaseTestProfileDoesNotFallBackToFixtureAuthenticationWithoutConfiguration() throws Exception {
        mockMvc.perform(get("/api/test/authenticated")
                        .header("Authorization", "Bearer local-test-citizen-token"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("unauthenticated"));
    }
}
