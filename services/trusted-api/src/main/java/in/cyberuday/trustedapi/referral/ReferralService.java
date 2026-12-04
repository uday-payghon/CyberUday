package in.cyberuday.trustedapi.referral;

import in.cyberuday.trustedapi.audit.AuthorizationAuditContext;
import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.AuthenticationState;
import in.cyberuday.trustedapi.auth.TrustedRole;
import in.cyberuday.trustedapi.authorization.*;
import in.cyberuday.trustedapi.idempotency.RequestFingerprint;
import in.cyberuday.trustedapi.idempotency.RequestSecurityContext;
import in.cyberuday.trustedapi.persistence.StateChangingTransactionBoundary;
import in.cyberuday.trustedapi.persistence.TransactionResult;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

@Service
@Profile("referrals-local")
public final class ReferralService {
    private final PostgresReferralRepository repository;
    private final AuthorizationGuard guard;
    private final StateChangingTransactionBoundary transactions;

    public ReferralService(PostgresReferralRepository repository, AuthorizationGuard guard,
            StateChangingTransactionBoundary transactions) {
        this.repository = repository; this.guard = guard; this.transactions = transactions;
    }

    public Referral create(AuthenticationContext actor, RequestSecurityContext request, UUID incident) {
        authorize(actor, incident, AuthorizationAction.CREATE, request.correlationId(), false);
        requireMatchingActor(actor, request);
        var result = transactions.execute(request, RequestFingerprint.forOperation(incident.toString(), "CREATE", "REFERRAL_V1"),
                () -> {
                    authorize(actor, incident, AuthorizationAction.CREATE, request.correlationId(), true);
                    return repository.create(incident, actor.uid(), request.correlationId());
                });
        return completed(actor, request, result);
    }

    public Referral change(AuthenticationContext actor, RequestSecurityContext request, UUID id,
            Referral.Action action, long version) {
        var referral = read(actor, id, request.correlationId());
        var policyAction = action == Referral.Action.RECORD_RESPONSE ? AuthorizationAction.UPDATE : AuthorizationAction.REVIEW;
        authorize(actor, referral.incidentId(), policyAction, request.correlationId(), false);
        requireMatchingActor(actor, request);
        if (action == null || action == Referral.Action.CREATE || version < 1) throw new IllegalArgumentException("Invalid operation.");
        var result = transactions.execute(request, RequestFingerprint.forOperation(id.toString(), action.name(), "v" + version),
                () -> {
                    authorize(actor, referral.incidentId(), policyAction, request.correlationId(), true);
                    return repository.change(id, version, action, actor.uid(), request.correlationId());
                });
        return completed(actor, request, result);
    }

    public Referral read(AuthenticationContext actor, UUID id, String correlation) {
        var referral = repository.find(id).orElse(null);
        authorize(actor, referral == null ? null : referral.incidentId(), AuthorizationAction.READ, correlation, false);
        return referral;
    }

    public List<Referral> list(AuthenticationContext actor, String correlation) {
        var incidents = repository.scopedIncidents(actor.uid());
        if (incidents.isEmpty()) authorize(actor, null, AuthorizationAction.READ, correlation, false);
        List<Referral> result = new ArrayList<>();
        for (var incident : incidents) {
            authorize(actor, incident, AuthorizationAction.READ, correlation, false);
            repository.forIncident(incident).ifPresent(result::add);
        }
        return List.copyOf(result);
    }

    /** Display capabilities only; every subsequent operation still reauthorizes. */
    public record SessionAccess(String actorUid, List<UUID> teamIncidents, List<UUID> reviewerIncidents) { }

    public SessionAccess access(AuthenticationContext actor, String correlation) {
        List<UUID> team = new ArrayList<>(), reviewers = new ArrayList<>();
        for (var incident : repository.scopedIncidents(actor.uid())) {
            authorize(actor, incident, AuthorizationAction.READ, correlation, false);
            var scope = repository.scope(incident, actor.uid()).orElse(null);
            if (scope == null) continue;
            if (scope.actorType() == ReferralScope.ActorType.TEAM) team.add(incident);
            else if (scope.actorType() == ReferralScope.ActorType.EXTERNAL_REVIEWER) reviewers.add(incident);
        }
        if (team.isEmpty() && reviewers.isEmpty()) authorize(actor, null, AuthorizationAction.READ, correlation, false);
        return new SessionAccess(actor.uid(), List.copyOf(team), List.copyOf(reviewers));
    }

    public List<Referral.Activity> history(AuthenticationContext actor, UUID id, String correlation) {
        read(actor, id, correlation);
        return repository.history(id);
    }

    private void authorize(AuthenticationContext actor, UUID incident, AuthorizationAction action,
            String correlation, boolean lock) {
        var scope = incident == null || actor == null ? null : repository.scope(incident, actor.uid(), lock).orElse(null);
        // UID/times come only from the existing verifier. Organization role comes
        // only from active server membership joined to this case grant, not claims.
        var resolved = actor;
        if (scope != null && actor.state() != AuthenticationState.AUTHENTICATED_BACKEND
                && (actor.state() == AuthenticationState.AUTHENTICATED_CITIZEN
                || actor.state() == AuthenticationState.AUTHENTICATED_STAFF
                || actor.state() == AuthenticationState.AUTHENTICATED_EXTERNAL_REVIEWER)) {
            boolean team = scope.actorType() == ReferralScope.ActorType.TEAM;
            resolved = new AuthenticationContext(actor.uid(), team ? AuthenticationState.AUTHENTICATED_STAFF
                    : AuthenticationState.AUTHENTICATED_EXTERNAL_REVIEWER,
                    java.util.Set.of(team ? TrustedRole.STAFF : TrustedRole.EXTERNAL_REVIEWER),
                    actor.issuedAt(), actor.expiresAt());
        }
        guard.requireAllowed(new AuthorizationRequest(resolved, AuthorizationResource.REFERRAL, action,
                AccessPolicy.REFERRAL_SCOPE, scope == null ? null : TrustedResourceMetadata.forReferral(scope),
                AuthorizationPurpose.INCIDENT_INVESTIGATION),
                AuthorizationAuditContext.forTrustedResource(incident == null ? "unknown-referral" : incident.toString(), correlation));
    }

    private void requireMatchingActor(AuthenticationContext actor, RequestSecurityContext request) {
        if (actor == null || request == null || !actor.uid().equals(request.verifiedActorIdentity()) ||
                actor.state() != request.identityType()) throw new AuthorizationDeniedException();
    }

    private Referral completed(AuthenticationContext actor, RequestSecurityContext request,
            StateChangingTransactionBoundary.OperationResult result) {
        if (result == null || (result.outcome() != TransactionResult.Outcome.CREATED && result.outcome() != TransactionResult.Outcome.DUPLICATE)
                || result.reference() == null) {
            throw new OperationException(result == null ? TransactionResult.Outcome.FAILURE : result.outcome());
        }
        // Replays reauthorize and return the current server-owned record, not stale permissions.
        return read(actor, UUID.fromString(result.reference()), request.correlationId());
    }

    public static final class OperationException extends RuntimeException {
        private final TransactionResult.Outcome outcome;
        public OperationException(TransactionResult.Outcome outcome) { super("Referral operation unavailable."); this.outcome = outcome; }
        public TransactionResult.Outcome outcome() { return outcome; }
    }
}
