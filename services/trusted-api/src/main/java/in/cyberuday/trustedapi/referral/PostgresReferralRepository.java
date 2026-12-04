package in.cyberuday.trustedapi.referral;

import in.cyberuday.trustedapi.authorization.ReferralScope;
import in.cyberuday.trustedapi.persistence.TransactionConflictException;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
@Profile("referrals-local")
public class PostgresReferralRepository {
    private final JdbcTemplate jdbc;
    public PostgresReferralRepository(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    public Optional<ReferralScope> scope(UUID incident, String actor) {
        return scope(incident, actor, false);
    }

    public Optional<ReferralScope> scope(UUID incident, String actor, boolean lock) {
        return jdbc.query("SELECT i.*, g.actor_uid, g.incident_id AS granted_incident, "
                + "g.organization_id, g.actor_type FROM trusted_referral_incident i "
                + "JOIN trusted_referral_grant g ON i.incident_id=g.incident_id "
                + "JOIN trusted_principal p ON p.principal_uid=g.actor_uid "
                + "JOIN trusted_organization_membership m ON m.principal_uid=g.actor_uid "
                + "AND m.organization_id=g.organization_id AND m.operational_role=g.actor_type "
                + "WHERE i.incident_id=? AND g.actor_uid=? AND p.state='ACTIVE' "
                + "AND m.state='ACTIVE' AND g.state='ACTIVE'"
                + (lock ? " FOR SHARE OF i, g, p, m" : ""),
                (row, n) -> new ReferralScope(incident, row.getObject("team_organization", UUID.class),
                        row.getObject("receiving_organization", UUID.class), row.getString("actor_uid"),
                        row.getObject("granted_incident", UUID.class), row.getObject("organization_id", UUID.class),
                        ReferralScope.ActorType.valueOf(row.getString("actor_type"))), incident, actor).stream().findFirst();
    }

    public List<UUID> scopedIncidents(String actor) {
        return jdbc.query("SELECT g.incident_id FROM trusted_referral_grant g "
                + "JOIN trusted_principal p ON p.principal_uid=g.actor_uid "
                + "JOIN trusted_organization_membership m ON m.principal_uid=g.actor_uid "
                + "AND m.organization_id=g.organization_id AND m.operational_role=g.actor_type "
                + "WHERE g.actor_uid=? AND p.state='ACTIVE' AND m.state='ACTIVE' AND g.state='ACTIVE' "
                + "ORDER BY g.incident_id LIMIT 100",
                (row, n) -> row.getObject(1, UUID.class), actor);
    }

    public Optional<Referral> find(UUID id) {
        return jdbc.query("SELECT * FROM trusted_referral WHERE referral_id=?", this::map, id).stream().findFirst();
    }

    public Optional<Referral> forIncident(UUID id) {
        return jdbc.query("SELECT * FROM trusted_referral WHERE incident_id=?", this::map, id).stream().findFirst();
    }

    public String create(UUID incident, String actor, String correlationId) {
        UUID id = UUID.randomUUID();
        int created = jdbc.update("INSERT INTO trusted_referral (referral_id, incident_id, team_organization, "
                + "receiving_organization, status, analysis_status, severity, priority, requesting_actor, "
                + "evidence_references, created_at, updated_at, workflow_version) SELECT ?, incident_id, "
                + "team_organization, receiving_organization, 'SUBMITTED', analysis_status, severity, priority, ?, "
                + "evidence_references, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 1 FROM trusted_referral_incident "
                + "WHERE incident_id=? ON CONFLICT (incident_id) DO NOTHING", id, actor, incident);
        if (created != 1) throw new TransactionConflictException();
        appendActivity(id, Referral.Action.CREATE, actor, correlationId);
        return id.toString();
    }

    public String change(UUID id, long expectedVersion, Referral.Action action, String actor, String correlationId) {
        var rows = jdbc.query("SELECT * FROM trusted_referral WHERE referral_id=? FOR UPDATE", this::map, id);
        if (rows.isEmpty() || rows.getFirst().workflowVersion() != expectedVersion) throw new TransactionConflictException();
        var next = Referral.transition(rows.getFirst().status(), action);
        int updated = jdbc.update("UPDATE trusted_referral SET status=?, updated_at=GREATEST(updated_at, clock_timestamp()), "
                + "workflow_version=workflow_version+1 WHERE referral_id=? AND workflow_version=?",
                next.name(), id, expectedVersion);
        if (updated != 1) throw new TransactionConflictException();
        appendActivity(id, action, actor, correlationId);
        return id.toString();
    }

    protected void appendActivity(UUID id, Referral.Action action, String actor, String correlationId) {
        // Business workflow history is mandatory and atomic with the mutation;
        // authorization observations continue through the existing audit writer.
        int recorded = jdbc.update("INSERT INTO trusted_referral_activity (event_id, referral_id, action, actor_uid, status, "
                + "workflow_version, occurred_at, correlation_id) SELECT ?, referral_id, ?, ?, status, "
                + "workflow_version, updated_at, ? FROM trusted_referral WHERE referral_id=?",
                UUID.randomUUID(), action.name(), actor, UUID.fromString(correlationId), id);
        if (recorded != 1) throw new IllegalStateException("Referral activity was not recorded.");
    }

    public List<Referral.Activity> history(UUID id) {
        return jdbc.query("SELECT * FROM trusted_referral_activity WHERE referral_id=? ORDER BY workflow_version DESC LIMIT 100",
                (r, n) -> new Referral.Activity(r.getObject("event_id", UUID.class), id,
                        Referral.Action.valueOf(r.getString("action")), r.getString("actor_uid"),
                        Referral.Status.valueOf(r.getString("status")), r.getLong("workflow_version"),
                        r.getTimestamp("occurred_at").toInstant(), r.getObject("correlation_id", UUID.class)), id);
    }

    private Referral map(ResultSet row, int n) throws SQLException {
        var array = row.getArray("evidence_references");
        List<UUID> evidence;
        try { evidence = Arrays.stream((Object[]) array.getArray()).map(v -> UUID.fromString(v.toString())).toList(); }
        finally { array.free(); }
        return new Referral(row.getObject("referral_id", UUID.class), row.getObject("incident_id", UUID.class),
                row.getObject("team_organization", UUID.class), row.getObject("receiving_organization", UUID.class),
                Referral.Status.valueOf(row.getString("status")), Referral.AnalysisStatus.valueOf(row.getString("analysis_status")),
                Referral.Severity.valueOf(row.getString("severity")), Referral.Priority.valueOf(row.getString("priority")),
                row.getString("requesting_actor"), row.getTimestamp("created_at").toInstant(),
                row.getTimestamp("updated_at").toInstant(), evidence, row.getLong("workflow_version"));
    }
}
