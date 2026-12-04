package in.cyberuday.trustedapi.audit;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;

import in.cyberuday.trustedapi.auth.TrustedRole;
import in.cyberuday.trustedapi.authorization.AuthorizationAction;
import in.cyberuday.trustedapi.authorization.AuthorizationDecision;
import in.cyberuday.trustedapi.authorization.AuthorizationPurpose;
import in.cyberuday.trustedapi.authorization.AuthorizationResource;
import in.cyberuday.trustedapi.authorization.DataSensitivity;
import java.time.Instant;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.jdbc.core.JdbcTemplate;

class PostgresAuthorizationAuditWriterTest {
    @Test
    void persistsBoundedAllowEventWithTypedFields() {
        JdbcTemplate jdbcTemplate = mock(JdbcTemplate.class);
        PostgresAuthorizationAuditWriter writer = new PostgresAuthorizationAuditWriter(jdbcTemplate);

        writer.append(allowEvent());

        ArgumentCaptor<Object[]> parameters = ArgumentCaptor.forClass(Object[].class);
        verify(jdbcTemplate).update(anyString(), parameters.capture());
        Object[] values = parameters.getValue();
        assertEquals(14, values.length);
        assertEquals("event-allow", values[0]);
        assertEquals("AUTHORIZATION_ALLOWED", values[1]);
        assertEquals("CITIZEN", values[3]);
        assertEquals("citizen-123", values[4]);
        assertEquals("CITIZEN", values[5]);
        assertEquals("USER_PROFILE", values[6]);
        assertEquals("profile-123", values[7]);
        assertEquals("READ", values[8]);
        assertEquals("SELF_SERVICE", values[9]);
        assertEquals("LOW", values[10]);
        assertEquals("ALLOW", values[11]);
        assertNull(values[12]);
        assertEquals("correlation-allow", values[13]);
    }

    @Test
    void persistsDenyReasonWithoutRequestContent() {
        JdbcTemplate jdbcTemplate = mock(JdbcTemplate.class);
        PostgresAuthorizationAuditWriter writer = new PostgresAuthorizationAuditWriter(jdbcTemplate);

        writer.append(denyEvent());

        ArgumentCaptor<Object[]> parameters = ArgumentCaptor.forClass(Object[].class);
        verify(jdbcTemplate).update(anyString(), parameters.capture());
        Object[] values = parameters.getValue();
        assertEquals("AUTHORIZATION_DENIED", values[1]);
        assertEquals("DENY", values[11]);
        assertEquals("OWNERSHIP_MISMATCH", values[12]);
        assertEquals("correlation-deny", values[13]);
    }

    @Test
    void invalidBoundedFieldsAreRejectedByEventModelBeforePersistence() {
        assertThrows(IllegalArgumentException.class, () -> new AuthorizationAuditEvent(
                "x".repeat(129), AuthorizationAuditEventType.AUTHORIZATION_ALLOWED, Instant.EPOCH,
                AuditActorType.CITIZEN, null, null, null, null, null, null, null,
                AuthorizationDecision.Outcome.ALLOW, null, "correlation"));
    }

    @Test
    void databaseFailureIsNotReportedAsPersisted() {
        JdbcTemplate jdbcTemplate = mock(JdbcTemplate.class);
        doThrow(new DataAccessResourceFailureException("database unavailable"))
                .when(jdbcTemplate).update(anyString(), any(Object[].class));
        PostgresAuthorizationAuditWriter writer = new PostgresAuthorizationAuditWriter(jdbcTemplate);

        assertThrows(AuthorizationAuditWriteException.class, () -> writer.append(allowEvent()));
    }

    private AuthorizationAuditEvent allowEvent() {
        return new AuthorizationAuditEvent(
                "event-allow", AuthorizationAuditEventType.AUTHORIZATION_ALLOWED,
                Instant.parse("2026-01-01T00:00:00Z"), AuditActorType.CITIZEN, "citizen-123",
                TrustedRole.CITIZEN, AuthorizationResource.USER_PROFILE, "profile-123",
                AuthorizationAction.READ, AuthorizationPurpose.SELF_SERVICE, DataSensitivity.LOW,
                AuthorizationDecision.Outcome.ALLOW, null, "correlation-allow");
    }

    private AuthorizationAuditEvent denyEvent() {
        return new AuthorizationAuditEvent(
                "event-deny", AuthorizationAuditEventType.AUTHORIZATION_DENIED,
                Instant.parse("2026-01-01T00:00:00Z"), AuditActorType.CITIZEN, "citizen-123",
                TrustedRole.CITIZEN, AuthorizationResource.USER_PROFILE, "profile-456",
                AuthorizationAction.READ, AuthorizationPurpose.SELF_SERVICE, DataSensitivity.HIGH,
                AuthorizationDecision.Outcome.DENY, AuthorizationDecision.Reason.OWNERSHIP_MISMATCH,
                "correlation-deny");
    }
}
