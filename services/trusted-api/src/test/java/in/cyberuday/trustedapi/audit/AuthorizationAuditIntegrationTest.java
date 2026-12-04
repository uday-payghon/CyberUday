package in.cyberuday.trustedapi.audit;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import in.cyberuday.trustedapi.auth.TrustedRole;
import in.cyberuday.trustedapi.authorization.AuthorizationDecision;
import java.util.Arrays;
import java.util.Set;
import java.util.stream.Collectors;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("local")
class AuthorizationAuditIntegrationTest {
    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private InMemoryAuthorizationAuditWriter auditWriter;

    @Test
    void successfulCitizenAuthorizationProducesOneBoundedAllowEvent() throws Exception {
        int before = auditWriter.snapshot().size();

        mockMvc.perform(get("/api/test/owner").header("Authorization", "Bearer local-test-citizen-token"))
                .andExpect(status().isOk());

        AuthorizationAuditEvent event = appendedAfter(before);
        assertEquals(AuthorizationAuditEventType.AUTHORIZATION_ALLOWED, event.eventType());
        assertEquals(AuthorizationDecision.Outcome.ALLOW, event.decision());
        assertEquals(AuditActorType.CITIZEN, event.actorType());
        assertEquals("local-citizen", event.actorIdentity());
        assertEquals(TrustedRole.CITIZEN, event.role());
        assertEquals("local-citizen-profile", event.resourceId());
        assertEquals(null, event.denialReason());
        assertBoundedWithoutRequestContent(event, "local-test-citizen-token");
    }

    @Test
    void deniedForgedBackendAttemptProducesOneBoundedDenyEvent() throws Exception {
        int before = auditWriter.snapshot().size();

        mockMvc.perform(get("/api/test/backend")
                        .header("Authorization", "Bearer local-test-citizen-token")
                        .header("X-Backend", "true")
                        .header("X-Trusted-Service", "untrusted-client"))
                .andExpect(status().isForbidden());

        AuthorizationAuditEvent event = appendedAfter(before);
        assertEquals(AuthorizationAuditEventType.AUTHORIZATION_DENIED, event.eventType());
        assertEquals(AuthorizationDecision.Outcome.DENY, event.decision());
        assertEquals(AuthorizationDecision.Reason.BACKEND_IDENTITY_REQUIRED, event.denialReason());
        assertEquals(AuditActorType.CITIZEN, event.actorType());
        assertEquals("local-citizen", event.actorIdentity());
        assertFalse(event.toString().contains("untrusted-client"));
    }

    @Test
    void successfulBackendAuthorizationRecordsOnlyVerifiedServiceIdentity() throws Exception {
        int before = auditWriter.snapshot().size();

        mockMvc.perform(get("/api/test/backend")
                        .header("Authorization", "Backend local-test-backend-identity"))
                .andExpect(status().isOk());

        AuthorizationAuditEvent event = appendedAfter(before);
        assertEquals(AuditActorType.BACKEND, event.actorType());
        assertEquals(TrustedRole.BACKEND, event.role());
        assertEquals("local-analysis-worker", event.actorIdentity());
        assertFalse(event.toString().contains("local-test-backend-identity"));
    }

    @Test
    void unknownResourceMetadataProducesDenyAuditEvent() throws Exception {
        int before = auditWriter.snapshot().size();

        mockMvc.perform(get("/api/test/unknown-resource")
                        .header("Authorization", "Bearer local-test-citizen-token"))
                .andExpect(status().isForbidden());

        AuthorizationAuditEvent event = appendedAfter(before);
        assertEquals(AuthorizationAuditEventType.AUTHORIZATION_DENIED, event.eventType());
        assertEquals(AuthorizationDecision.Reason.MISSING_POLICY_CONTEXT, event.denialReason());
        assertEquals("local-unknown-resource", event.resourceId());
    }

    @Test
    void auditEventsHaveNoPublicHttpEndpoint() throws Exception {
        mockMvc.perform(get("/api/test/audit")
                        .header("Authorization", "Bearer local-test-citizen-token"))
                .andExpect(status().isNotFound());
    }

    private AuthorizationAuditEvent appendedAfter(int before) {
        var events = auditWriter.snapshot();
        assertEquals(before + 1, events.size());
        return events.get(before);
    }

    private void assertBoundedWithoutRequestContent(AuthorizationAuditEvent event, String rawToken) {
        Set<String> fieldNames = Arrays.stream(AuthorizationAuditEvent.class.getRecordComponents())
                .map(component -> component.getName().toLowerCase())
                .collect(Collectors.toSet());
        assertFalse(fieldNames.stream().anyMatch(name -> name.contains("token") || name.contains("header")
                || name.contains("body") || name.contains("claim") || name.contains("password")));
        assertFalse(event.toString().contains(rawToken));
        assertTrue(event.correlationId().length() <= 128);
    }
}
