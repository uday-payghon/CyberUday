package in.cyberuday.trustedapi.authorization;

/** Purpose is selected by a trusted endpoint or resource layer, never client input. */
public enum AuthorizationPurpose {
    SELF_SERVICE,
    INCIDENT_INVESTIGATION,
    SAFETY_RESPONSE,
    REPORTING,
    ADMINISTRATION,
    SYSTEM_ANALYSIS
}
