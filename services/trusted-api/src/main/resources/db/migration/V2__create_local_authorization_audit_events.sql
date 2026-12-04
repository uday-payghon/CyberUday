CREATE TABLE trusted_api_authorization_audit_event (
    event_id VARCHAR(128) PRIMARY KEY,
    event_type VARCHAR(32) NOT NULL,
    occurred_at TIMESTAMPTZ NOT NULL,
    actor_type VARCHAR(32) NOT NULL,
    actor_identity VARCHAR(128),
    trusted_role VARCHAR(32),
    resource_type VARCHAR(64),
    resource_id VARCHAR(128),
    action VARCHAR(32),
    purpose VARCHAR(64),
    sensitivity VARCHAR(32),
    decision VARCHAR(16) NOT NULL,
    denial_reason VARCHAR(64),
    correlation_id VARCHAR(128) NOT NULL,
    CONSTRAINT trusted_api_audit_event_type_check
        CHECK (event_type IN ('AUTHORIZATION_ALLOWED', 'AUTHORIZATION_DENIED')),
    CONSTRAINT trusted_api_audit_actor_type_check
        CHECK (actor_type IN ('UNAUTHENTICATED', 'CITIZEN', 'STAFF', 'BACKEND')),
    CONSTRAINT trusted_api_audit_role_check
        CHECK (trusted_role IS NULL OR trusted_role IN ('CITIZEN', 'STAFF', 'BACKEND')),
    CONSTRAINT trusted_api_audit_resource_type_check
        CHECK (resource_type IS NULL OR resource_type IN (
            'USER_PROFILE', 'CYBER_INCIDENT', 'INCIDENT_EVIDENCE', 'REPORT', 'THREAT',
            'EMERGENCY_ACTION', 'CYBER_NEWS', 'ADMIN_CONFIGURATION', 'AUDIT_RECORD'
        )),
    CONSTRAINT trusted_api_audit_action_check
        CHECK (action IS NULL OR action IN (
            'READ', 'CREATE', 'UPDATE', 'DELETE', 'ASSIGN', 'REVIEW', 'MODERATE', 'EXECUTE', 'CONFIGURE'
        )),
    CONSTRAINT trusted_api_audit_purpose_check
        CHECK (purpose IS NULL OR purpose IN (
            'SELF_SERVICE', 'INCIDENT_INVESTIGATION', 'SAFETY_RESPONSE', 'REPORTING', 'ADMINISTRATION',
            'SYSTEM_ANALYSIS'
        )),
    CONSTRAINT trusted_api_audit_sensitivity_check
        CHECK (sensitivity IS NULL OR sensitivity IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL')),
    CONSTRAINT trusted_api_audit_decision_check CHECK (decision IN ('ALLOW', 'DENY')),
    CONSTRAINT trusted_api_audit_decision_reason_check CHECK (
        (decision = 'ALLOW' AND denial_reason IS NULL)
        OR (decision = 'DENY' AND denial_reason IS NOT NULL)
    ),
    CONSTRAINT trusted_api_audit_event_decision_check CHECK (
        (event_type = 'AUTHORIZATION_ALLOWED' AND decision = 'ALLOW')
        OR (event_type = 'AUTHORIZATION_DENIED' AND decision = 'DENY')
    ),
    CONSTRAINT trusted_api_audit_denial_reason_check CHECK (
        denial_reason IS NULL OR denial_reason IN (
            'ALLOWED', 'MISSING_AUTH_CONTEXT', 'INVALID_AUTHENTICATION_STATE',
            'UNKNOWN_OR_INSUFFICIENT_ROLE', 'UNKNOWN_RESOURCE_OR_ACTION', 'MISSING_POLICY_CONTEXT',
            'PURPOSE_MISMATCH', 'MISSING_OR_AMBIGUOUS_OWNERSHIP', 'OWNERSHIP_MISMATCH',
            'MISSING_OR_AMBIGUOUS_ASSIGNMENT', 'ASSIGNMENT_MISMATCH', 'MISSING_SENSITIVITY',
            'SENSITIVITY_REQUIRES_STRICTER_POLICY', 'BACKEND_IDENTITY_REQUIRED', 'POLICY_EVALUATION_ERROR'
        )
    )
);

CREATE INDEX trusted_api_authorization_audit_event_occurred_at_idx
    ON trusted_api_authorization_audit_event (occurred_at);
