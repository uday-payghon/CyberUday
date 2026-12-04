-- No implicit promotion of legacy actors/grants; provisioning is server-owned.
CREATE TABLE trusted_principal (
    principal_uid VARCHAR(128) PRIMARY KEY CHECK (principal_uid ~ '^[A-Za-z0-9:_-]{1,128}$'),
    state VARCHAR(16) NOT NULL CHECK (state IN ('ACTIVE','SUSPENDED','REVOKED')),
    provenance UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP CHECK (updated_at >= created_at)
);
CREATE TABLE trusted_organization_membership (
    principal_uid VARCHAR(128) NOT NULL REFERENCES trusted_principal,
    organization_id UUID NOT NULL,
    operational_role VARCHAR(32) NOT NULL CHECK (operational_role IN ('TEAM','EXTERNAL_REVIEWER')),
    state VARCHAR(16) NOT NULL CHECK (state IN ('ACTIVE','SUSPENDED','REVOKED')),
    provenance UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP CHECK (updated_at >= created_at),
    PRIMARY KEY (principal_uid, organization_id, operational_role)
);
ALTER TABLE trusted_referral_grant
    ADD COLUMN state VARCHAR(16) NOT NULL DEFAULT 'REVOKED' CHECK (state IN ('ACTIVE','REVOKED')),
    ADD COLUMN provenance UUID,
    ADD COLUMN created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ADD CONSTRAINT grant_active_provenance CHECK (state <> 'ACTIVE' OR provenance IS NOT NULL),
    ADD CONSTRAINT grant_time_order CHECK (updated_at >= created_at);
