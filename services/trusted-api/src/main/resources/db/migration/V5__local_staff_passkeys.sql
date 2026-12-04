-- Public-key metadata only. No biometric, password, bearer token or attestation storage.
CREATE TABLE trusted_local_passkey (
    credential_id varchar(2048) PRIMARY KEY,
    principal_uid varchar(128) NOT NULL REFERENCES trusted_principal(principal_uid),
    user_handle varchar(128) NOT NULL,
    public_key_cose varchar(4096) NOT NULL,
    signature_count bigint NOT NULL CHECK (signature_count >= 0),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    revoked boolean NOT NULL DEFAULT false
);
CREATE INDEX trusted_local_passkey_principal ON trusted_local_passkey(principal_uid);
