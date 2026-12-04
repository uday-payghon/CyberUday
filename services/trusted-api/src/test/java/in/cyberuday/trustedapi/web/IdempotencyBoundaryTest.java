package in.cyberuday.trustedapi.web;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import in.cyberuday.trustedapi.audit.AuthorizationAuditEvent;
import in.cyberuday.trustedapi.audit.InMemoryAuthorizationAuditWriter;
import in.cyberuday.trustedapi.idempotency.LocalIdempotentTestOperation;
import java.nio.charset.StandardCharsets;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("local")
class IdempotencyBoundaryTest {
    private static final String ENDPOINT = "/api/test/idempotent-operation";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private LocalIdempotentTestOperation operation;

    @Autowired
    private InMemoryAuthorizationAuditWriter auditWriter;

    @Test
    void newRequestExecutesOnceAndExactReplayIsSafe() throws Exception {
        int before = operation.executionCount();
        mockMvc.perform(request("replay-key-01", "local-test-staff-token", "PROFILE_NOTE"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.status").value("accepted"))
                .andExpect(jsonPath("$.executed").value(true));
        mockMvc.perform(request("replay-key-01", "local-test-staff-token", "PROFILE_NOTE"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("duplicate"))
                .andExpect(jsonPath("$.executed").value(false));
        assertEquals(before + 1, operation.executionCount());
    }

    @Test
    void sameKeyWithDifferentOperationIsRejectedWithoutExecution() throws Exception {
        int before = operation.executionCount();
        mockMvc.perform(request("conflict-key-01", "local-test-staff-token", "PROFILE_NOTE"))
                .andExpect(status().isCreated());
        mockMvc.perform(request("conflict-key-01", "local-test-staff-token", "PROFILE_FLAG"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.error").value("idempotency_conflict"));
        assertEquals(before + 1, operation.executionCount());
    }

    @Test
    void differentVerifiedStaffActorsHaveIndependentScopes() throws Exception {
        int before = operation.executionCount();
        mockMvc.perform(request("actor-scope-key", "local-test-staff-token", "PROFILE_NOTE"))
                .andExpect(status().isCreated());
        mockMvc.perform(request("actor-scope-key", "local-test-unassigned-staff-token", "PROFILE_NOTE"))
                .andExpect(status().isCreated());
        assertEquals(before + 2, operation.executionCount());
    }

    @Test
    void missingMalformedAndOversizedKeysAreRejected() throws Exception {
        int before = operation.executionCount();
        mockMvc.perform(post(ENDPOINT + "?operation=PROFILE_NOTE")
                        .header("Authorization", "Bearer local-test-staff-token"))
                .andExpect(status().isBadRequest());
        mockMvc.perform(post(ENDPOINT + "?operation=PROFILE_NOTE")
                        .header("Authorization", "Bearer local-test-staff-token")
                        .header("Idempotency-Key", "bad key"))
                .andExpect(status().isBadRequest());
        mockMvc.perform(post(ENDPOINT + "?operation=PROFILE_NOTE")
                        .header("Authorization", "Bearer local-test-staff-token")
                        .header("Idempotency-Key", "x".repeat(129)))
                .andExpect(status().isBadRequest());
        assertEquals(before, operation.executionCount());
    }

    @Test
    void authenticationAndAuthorizationMustSucceedBeforeKeyCanBeReserved() throws Exception {
        int before = operation.executionCount();
        mockMvc.perform(request("auth-order-key", "local-test-citizen-token", "PROFILE_NOTE"))
                .andExpect(status().isForbidden());
        mockMvc.perform(post(ENDPOINT + "?operation=PROFILE_NOTE")
                        .header("Idempotency-Key", "auth-order-key"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(request("auth-order-key", "local-test-staff-token", "PROFILE_NOTE"))
                .andExpect(status().isCreated());
        assertEquals(before + 1, operation.executionCount());
    }

    @Test
    void forgedIdentityHeadersAndBodyCannotChangeActorScope() throws Exception {
        mockMvc.perform(request("forgery-key-01", "local-test-staff-token", "PROFILE_NOTE"))
                .andExpect(status().isCreated());
        mockMvc.perform(request("forgery-key-01", "local-test-staff-token", "PROFILE_NOTE")
                        .param("uid", "somebody-else")
                        .param("role", "BACKEND")
                        .header("X-UID", "somebody-else")
                        .header("X-Role", "BACKEND")
                        .header("X-Backend", "true")
                        .contentType("application/json")
                        .content("{\"uid\":\"somebody-else\",\"role\":\"BACKEND\",\"ownerUid\":\"somebody-else\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("duplicate"));
    }

    @Test
    void citizenCannotUpgradeWithKeyOrClientRoleAndUnauthorizedAttemptDoesNotConsumeIt() throws Exception {
        int before = operation.executionCount();
        mockMvc.perform(post(ENDPOINT + "?operation=PROFILE_NOTE")
                        .header("Authorization", "Bearer local-test-citizen-token")
                        .header("Idempotency-Key", keyFor("role-upgrade-key"))
                        .header("X-Role", "STAFF")
                        .header("X-Backend", "true"))
                .andExpect(status().isForbidden());
        mockMvc.perform(request("role-upgrade-key", "local-test-staff-token", "PROFILE_NOTE"))
                .andExpect(status().isCreated());
        assertEquals(before + 1, operation.executionCount());
    }

    @Test
    void clientCorrelationIdIsIgnoredAndTrustedIdIsUsedByAudit() throws Exception {
        int auditBefore = auditWriter.snapshot().size();
        MvcResult result = mockMvc.perform(request("correlation-key", "local-test-staff-token", "PROFILE_NOTE")
                        .header("X-Correlation-ID", "client-controlled-id"))
                .andExpect(status().isCreated())
                .andExpect(header().exists("X-Correlation-ID"))
                .andExpect(content().string(org.hamcrest.Matchers.containsString("correlationId")))
                .andReturn();
        String serverId = result.getResponse().getHeader("X-Correlation-ID");
        assertNotEquals("client-controlled-id", serverId);
        AuthorizationAuditEvent event = auditWriter.snapshot().get(auditBefore);
        assertEquals(serverId, event.correlationId());
    }

    private MockHttpServletRequestBuilder request(String key, String token, String operation) {
        return post(ENDPOINT + "?operation=" + operation)
                .header("Authorization", "Bearer " + token)
                .header("Idempotency-Key", keyFor(key));
    }

    private String keyFor(String seed) {
        return UUID.nameUUIDFromBytes(seed.getBytes(StandardCharsets.UTF_8)).toString();
    }
}
