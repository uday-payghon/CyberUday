package in.cyberuday.trustedapi.audit;

import java.sql.Timestamp;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/**
 * PostgreSQL sink for immutable authorization observations.
 *
 * <p>It receives only the already bounded event model. Policy decisions are
 * made before this writer is called and a failed insert is surfaced to the
 * recorder without changing that decision.</p>
 */
@Component
@Profile("postgres-local | hosted-pilot")
public final class PostgresAuthorizationAuditWriter implements AuthorizationAuditWriter {
    private static final String INSERT_EVENT = """
            INSERT INTO trusted_api_authorization_audit_event (
                event_id, event_type, occurred_at, actor_type, actor_identity,
                trusted_role, resource_type, resource_id, action, purpose,
                sensitivity, decision, denial_reason, correlation_id
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """;

    private final JdbcTemplate jdbcTemplate;

    public PostgresAuthorizationAuditWriter(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @Override
    public void append(AuthorizationAuditEvent event) {
        if (event == null) {
            throw new AuthorizationAuditWriteException();
        }
        try {
            jdbcTemplate.update(
                    INSERT_EVENT,
                    event.eventId(),
                    event.eventType().name(),
                    Timestamp.from(event.occurredAt()),
                    event.actorType().name(),
                    event.actorIdentity(),
                    enumName(event.role()),
                    enumName(event.resource()),
                    event.resourceId(),
                    enumName(event.action()),
                    enumName(event.purpose()),
                    enumName(event.sensitivity()),
                    event.decision().name(),
                    enumName(event.denialReason()),
                    event.correlationId());
        } catch (DataAccessException exception) {
            throw new AuthorizationAuditWriteException();
        }
    }

    private String enumName(Enum<?> value) {
        return value == null ? null : value.name();
    }
}
