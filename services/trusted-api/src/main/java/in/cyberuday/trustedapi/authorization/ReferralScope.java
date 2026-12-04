package in.cyberuday.trustedapi.authorization;

import java.util.UUID;

/** Joined server-owned case and actor-grant metadata, never an HTTP DTO. */
public record ReferralScope(UUID incidentId, UUID teamOrganization, UUID receivingOrganization,
        String grantedActor, UUID grantedIncident, UUID grantedOrganization, ActorType actorType) {
    public enum ActorType { TEAM, EXTERNAL_REVIEWER }
}
