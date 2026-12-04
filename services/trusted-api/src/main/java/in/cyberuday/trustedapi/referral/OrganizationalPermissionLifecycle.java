package in.cyberuday.trustedapi.referral;

import java.util.UUID;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Internal control-plane seam only: no HTTP controller or automatic provisioning.
 * Callers must be a future authorized provisioning workflow, never request data.
 * R4 exposes only suspension/revocation; fixtures seed new grants in isolated tests.
 */
@Repository
@Profile("referrals-local")
public class OrganizationalPermissionLifecycle {
    public enum MembershipState { SUSPENDED, REVOKED }
    private final JdbcTemplate jdbc;
    public OrganizationalPermissionLifecycle(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    public boolean disableMembership(String uid, UUID organization, String role, MembershipState state) {
        if (uid == null || organization == null || state == null ||
                !("TEAM".equals(role) || "EXTERNAL_REVIEWER".equals(role))) return false;
        return jdbc.update("UPDATE trusted_organization_membership SET state=?, "
                + "updated_at=GREATEST(updated_at, clock_timestamp()) WHERE principal_uid=? "
                + "AND organization_id=? AND operational_role=? AND state<>'REVOKED' AND state<>?",
                state.name(), uid, organization, role, state.name()) == 1;
    }

    public boolean revokeGrant(String uid, UUID incident) {
        if (uid == null || incident == null) return false;
        return jdbc.update("UPDATE trusted_referral_grant SET state='REVOKED', "
                + "updated_at=GREATEST(updated_at, clock_timestamp()) WHERE actor_uid=? "
                + "AND incident_id=? AND state='ACTIVE'", uid, incident) == 1;
    }

    public boolean revokePrincipal(String uid) {
        if (uid == null) return false;
        return jdbc.update("UPDATE trusted_principal SET state='REVOKED', "
                + "updated_at=GREATEST(updated_at, clock_timestamp()) WHERE principal_uid=? AND state<>'REVOKED'", uid) == 1;
    }
}
