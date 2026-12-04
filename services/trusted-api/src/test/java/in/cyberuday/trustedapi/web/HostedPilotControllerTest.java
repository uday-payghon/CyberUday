package in.cyberuday.trustedapi.web;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import com.fasterxml.jackson.databind.ObjectMapper;
import in.cyberuday.trustedapi.audit.*;
import in.cyberuday.trustedapi.auth.*;
import in.cyberuday.trustedapi.authorization.AuthorizationGuard;
import in.cyberuday.trustedapi.authorization.AuthorizationPolicyEvaluator;
import in.cyberuday.trustedapi.config.HostedPilotConfiguration.PilotEnrollment;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Set;
import org.junit.jupiter.api.Test;
import org.springframework.mock.env.MockEnvironment;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

class HostedPilotControllerTest {
    private final ArrayList<AuthorizationAuditEvent> events = new ArrayList<>();

    @Test
    void approvedCallerGetsOnlyReadOnlyStatusAndAudit() throws Exception {
        MockMvc mvc = client("enrolled-user", events::add);
        mvc.perform(get("/api/pilot/session").header("Authorization", "Bearer synthetic"))
                .andExpect(status().isOk()).andExpect(header().string("Cache-Control", "no-store"))
                .andExpect(jsonPath("$.scope").value("pilot-read-only"))
                .andExpect(jsonPath("$.uid").doesNotExist());
        mvc.perform(get("/api/pilot/capabilities").header("Authorization", "Bearer synthetic"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.incidentSubmission").value(false))
                .andExpect(jsonPath("$.staffOperations").value(false));
        assertEquals(2, events.size());
        assertTrue(events.stream().allMatch(event -> event.eventType() == AuthorizationAuditEventType.AUTHORIZATION_ALLOWED));
        assertTrue(events.stream().noneMatch(event -> "synthetic".equals(event.actorIdentity())));
    }

    @Test
    void missingCredentialAndNonEnrolledIdentityCannotEnter() throws Exception {
        MockMvc mvc = client("other-user", events::add);
        mvc.perform(get("/api/pilot/session")).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/pilot/session?uid=enrolled-user").header("Authorization", "Bearer synthetic")
                        .header("X-Role", "STAFF").header("X-UID", "enrolled-user"))
                .andExpect(status().isForbidden()).andExpect(jsonPath("$.error").value("forbidden"));
        assertEquals(1, events.size());
        assertEquals(AuthorizationAuditEventType.AUTHORIZATION_DENIED, events.getFirst().eventType());
    }

    @Test
    void auditFailureDoesNotGrantAccessOrLeakInternals() throws Exception {
        MockMvc mvc = client("enrolled-user", event -> { throw new AuthorizationAuditWriteException(); });
        mvc.perform(get("/api/pilot/session").header("Authorization", "Bearer synthetic"))
                .andExpect(status().isServiceUnavailable()).andExpect(jsonPath("$.error").value("unavailable"))
                .andExpect(jsonPath("$.scope").doesNotExist());
    }

    @Test
    void privilegedRoutesAndPilotWritesAreNotAvailable() throws Exception {
        MockMvc mvc = client("enrolled-user", events::add);
        mvc.perform(post("/api/pilot/session").header("Authorization", "Bearer synthetic"))
                .andExpect(status().isMethodNotAllowed());
        for (String path : Set.of("/api/referrals", "/api/test/authenticated", "/api/local-passkeys/capabilities")) {
            mvc.perform(get(path).header("Authorization", "Bearer synthetic")).andExpect(status().isNotFound());
        }
        assertTrue(events.isEmpty());
    }

    private static MockMvc client(String uid, AuthorizationAuditWriter writer) {
        var guard = new AuthorizationGuard(new AuthorizationPolicyEvaluator(), new AuthorizationAuditRecorder(writer));
        var endpoint = new HostedPilotController(guard, new PilotEnrollment(Set.of("enrolled-user")));
        var auth = new BearerTokenAuthenticationFilter(token -> new VerifiedIdentity(uid, Set.of(),
                Instant.now().minusSeconds(1), Instant.now().plusSeconds(60)), new ObjectMapper(), new MockEnvironment());
        return MockMvcBuilders.standaloneSetup(endpoint)
                .addFilters(auth, new RequestCorrelationIdFilter()).build();
    }
}
