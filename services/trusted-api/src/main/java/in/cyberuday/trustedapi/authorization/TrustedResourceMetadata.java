package in.cyberuday.trustedapi.authorization;

/**
 * Authorization metadata supplied exclusively by a trusted endpoint/resource layer.
 * It is not bindable from HTTP request bodies, parameters, or headers.
 */
public final class TrustedResourceMetadata {
    private final String ownerUid;
    private final String createdBy;
    private final String assignedTo;
    private final DataSensitivity sensitivity;
    private final AuthorizationPurpose purpose;
    private final boolean ownershipAmbiguous;
    private final boolean assignmentAmbiguous;
    private final ReferralScope referralScope;

    private TrustedResourceMetadata(
            String ownerUid,
            String createdBy,
            String assignedTo,
            DataSensitivity sensitivity,
            AuthorizationPurpose purpose,
            boolean ownershipAmbiguous,
            boolean assignmentAmbiguous
    ) {
        this(ownerUid, createdBy, assignedTo, sensitivity, purpose, ownershipAmbiguous, assignmentAmbiguous, null);
    }

    private TrustedResourceMetadata(String ownerUid, String createdBy, String assignedTo, DataSensitivity sensitivity,
            AuthorizationPurpose purpose, boolean ownershipAmbiguous, boolean assignmentAmbiguous, ReferralScope referralScope) {
        this.ownerUid = normalize(ownerUid);
        this.createdBy = normalize(createdBy);
        this.assignedTo = normalize(assignedTo);
        this.sensitivity = sensitivity;
        this.purpose = purpose;
        this.ownershipAmbiguous = ownershipAmbiguous;
        this.assignmentAmbiguous = assignmentAmbiguous;
        this.referralScope = referralScope;
    }

    public static TrustedResourceMetadata fromTrustedSource(
            String ownerUid,
            String createdBy,
            String assignedTo,
            DataSensitivity sensitivity,
            AuthorizationPurpose purpose,
            boolean ownershipAmbiguous,
            boolean assignmentAmbiguous
    ) {
        return new TrustedResourceMetadata(
                ownerUid, createdBy, assignedTo, sensitivity, purpose, ownershipAmbiguous, assignmentAmbiguous);
    }

    public String ownerUid() { return ownerUid; }
    public ReferralScope referralScope() { return referralScope; }

    public static TrustedResourceMetadata forReferral(ReferralScope scope) {
        return new TrustedResourceMetadata(null, null, null, DataSensitivity.HIGH,
                AuthorizationPurpose.INCIDENT_INVESTIGATION, false, false, scope);
    }
    public String createdBy() { return createdBy; }
    public String assignedTo() { return assignedTo; }
    public DataSensitivity sensitivity() { return sensitivity; }
    public AuthorizationPurpose purpose() { return purpose; }
    public boolean ownershipAmbiguous() { return ownershipAmbiguous; }
    public boolean assignmentAmbiguous() { return assignmentAmbiguous; }

    private static String normalize(String value) {
        return value == null || value.isBlank() ? null : value;
    }
}
