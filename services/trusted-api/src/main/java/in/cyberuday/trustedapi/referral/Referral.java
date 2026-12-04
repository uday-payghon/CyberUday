package in.cyberuday.trustedapi.referral;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

/** Metadata-only snapshot. No narratives, links, files, attachment bodies or personal details. */
public record Referral(UUID referralId, UUID incidentId, UUID teamOrganization, UUID receivingOrganization,
        Status status, AnalysisStatus analysisStatus, Severity severity, Priority priority,
        String requestingActor, Instant createdAt, Instant updatedAt, List<UUID> evidenceReferences,
        long workflowVersion) {
    public enum Status { SUBMITTED, UNDER_REVIEW, INFORMATION_REQUESTED, RESPONSE_RECORDED }
    public enum AnalysisStatus { COMPLETE, UNKNOWN, PARTIAL, ERROR, TIMEOUT, NOT_CONFIGURED }
    public enum Severity { LOW, MEDIUM, HIGH, CRITICAL, UNKNOWN }
    public enum Priority { ROUTINE, HIGH, URGENT }
    public enum Action { CREATE, START_REVIEW, REQUEST_INFORMATION, RECORD_RESPONSE }

    public Referral {
        if (referralId == null || incidentId == null || teamOrganization == null || receivingOrganization == null ||
                status == null || analysisStatus == null || severity == null || priority == null ||
                requestingActor == null || !requestingActor.matches("[A-Za-z0-9:_-]{1,128}") ||
                createdAt == null || updatedAt == null || updatedAt.isBefore(createdAt) || workflowVersion < 1 ||
                evidenceReferences == null || evidenceReferences.size() > 16 ||
                (analysisStatus != AnalysisStatus.COMPLETE && severity == Severity.LOW)) {
            throw new IllegalArgumentException("Invalid referral metadata.");
        }
        evidenceReferences = List.copyOf(evidenceReferences);
    }

    public static Status transition(Status current, Action action) {
        if (action == Action.START_REVIEW && (current == Status.SUBMITTED || current == Status.RESPONSE_RECORDED)) {
            return Status.UNDER_REVIEW;
        }
        if (action == Action.REQUEST_INFORMATION && current == Status.UNDER_REVIEW) return Status.INFORMATION_REQUESTED;
        if (action == Action.RECORD_RESPONSE && current == Status.INFORMATION_REQUESTED) return Status.RESPONSE_RECORDED;
        throw new in.cyberuday.trustedapi.persistence.TransactionConflictException();
    }

    public record Activity(UUID eventId, UUID referralId, Action action, String actorUid,
            Status status, long workflowVersion, Instant occurredAt, UUID correlationId) { }
}
