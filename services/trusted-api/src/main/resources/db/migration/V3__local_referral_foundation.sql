-- Additive local foundation. No seed identities, grants, cases or credentials.
ALTER TABLE trusted_api_idempotency ADD COLUMN operation_reference VARCHAR(128);
ALTER TABLE trusted_api_authorization_audit_event DROP CONSTRAINT trusted_api_audit_actor_type_check;
ALTER TABLE trusted_api_authorization_audit_event ADD CONSTRAINT trusted_api_audit_actor_type_check
    CHECK (actor_type IN ('UNAUTHENTICATED', 'CITIZEN', 'STAFF', 'BACKEND', 'EXTERNAL_REVIEWER'));
ALTER TABLE trusted_api_authorization_audit_event DROP CONSTRAINT trusted_api_audit_role_check;
ALTER TABLE trusted_api_authorization_audit_event ADD CONSTRAINT trusted_api_audit_role_check
    CHECK (trusted_role IS NULL OR trusted_role IN ('CITIZEN', 'STAFF', 'BACKEND', 'EXTERNAL_REVIEWER'));
ALTER TABLE trusted_api_authorization_audit_event DROP CONSTRAINT trusted_api_audit_resource_type_check;
ALTER TABLE trusted_api_authorization_audit_event ADD CONSTRAINT trusted_api_audit_resource_type_check
    CHECK (resource_type IS NULL OR resource_type IN ('USER_PROFILE', 'CYBER_INCIDENT', 'INCIDENT_EVIDENCE',
        'REPORT', 'THREAT', 'EMERGENCY_ACTION', 'CYBER_NEWS', 'ADMIN_CONFIGURATION', 'AUDIT_RECORD', 'REFERRAL'));

-- Trusted inputs have no public write endpoints. Populated only by isolated test fixtures for S4.1.
CREATE TABLE trusted_referral_incident (
    incident_id UUID PRIMARY KEY,
    team_organization UUID NOT NULL,
    receiving_organization UUID NOT NULL,
    analysis_status VARCHAR(32) NOT NULL CHECK (analysis_status IN
        ('COMPLETE', 'UNKNOWN', 'PARTIAL', 'ERROR', 'TIMEOUT', 'NOT_CONFIGURED')),
    severity VARCHAR(16) NOT NULL CHECK (severity IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL', 'UNKNOWN')),
    priority VARCHAR(16) NOT NULL CHECK (priority IN ('ROUTINE', 'HIGH', 'URGENT')),
    evidence_references UUID[] NOT NULL DEFAULT '{}',
    CHECK (analysis_status = 'COMPLETE' OR severity <> 'LOW'),
    CHECK (cardinality(evidence_references) <= 16 AND array_position(evidence_references, NULL) IS NULL),
    UNIQUE (incident_id, team_organization, receiving_organization)
);
CREATE TABLE trusted_referral_grant (
    actor_uid VARCHAR(128) NOT NULL CHECK (actor_uid ~ '^[A-Za-z0-9:_-]{1,128}$'),
    incident_id UUID NOT NULL REFERENCES trusted_referral_incident,
    organization_id UUID NOT NULL,
    actor_type VARCHAR(32) NOT NULL CHECK (actor_type IN ('TEAM', 'EXTERNAL_REVIEWER')),
    PRIMARY KEY (actor_uid, incident_id)
);
CREATE TABLE trusted_referral (
    referral_id UUID PRIMARY KEY,
    incident_id UUID NOT NULL UNIQUE,
    team_organization UUID NOT NULL,
    receiving_organization UUID NOT NULL,
    status VARCHAR(32) NOT NULL CHECK (status IN
        ('SUBMITTED', 'UNDER_REVIEW', 'INFORMATION_REQUESTED', 'RESPONSE_RECORDED')),
    analysis_status VARCHAR(32) NOT NULL CHECK (analysis_status IN
        ('COMPLETE', 'UNKNOWN', 'PARTIAL', 'ERROR', 'TIMEOUT', 'NOT_CONFIGURED')),
    severity VARCHAR(16) NOT NULL CHECK (severity IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL', 'UNKNOWN')),
    priority VARCHAR(16) NOT NULL CHECK (priority IN ('ROUTINE', 'HIGH', 'URGENT')),
    requesting_actor VARCHAR(128) NOT NULL CHECK (requesting_actor ~ '^[A-Za-z0-9:_-]{1,128}$'),
    evidence_references UUID[] NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    workflow_version BIGINT NOT NULL CHECK (workflow_version >= 1),
    CHECK (analysis_status = 'COMPLETE' OR severity <> 'LOW'),
    CHECK (updated_at >= created_at),
    CHECK (cardinality(evidence_references) <= 16 AND array_position(evidence_references, NULL) IS NULL),
    FOREIGN KEY (incident_id, team_organization, receiving_organization)
        REFERENCES trusted_referral_incident (incident_id, team_organization, receiving_organization)
);
CREATE TABLE trusted_referral_activity (
    event_id UUID PRIMARY KEY,
    referral_id UUID NOT NULL REFERENCES trusted_referral,
    action VARCHAR(32) NOT NULL CHECK (action IN ('CREATE', 'START_REVIEW', 'REQUEST_INFORMATION', 'RECORD_RESPONSE')),
    actor_uid VARCHAR(128) NOT NULL CHECK (actor_uid ~ '^[A-Za-z0-9:_-]{1,128}$'),
    status VARCHAR(32) NOT NULL CHECK (status IN
        ('SUBMITTED', 'UNDER_REVIEW', 'INFORMATION_REQUESTED', 'RESPONSE_RECORDED')),
    workflow_version BIGINT NOT NULL CHECK (workflow_version >= 1),
    occurred_at TIMESTAMPTZ NOT NULL,
    correlation_id UUID NOT NULL,
    UNIQUE (referral_id, workflow_version)
);
CREATE INDEX trusted_referral_receiving_scope_idx ON trusted_referral (receiving_organization, updated_at);
