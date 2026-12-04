CREATE TABLE trusted_api_idempotency (
    identity_type VARCHAR(32) NOT NULL,
    actor_identity VARCHAR(128) NOT NULL,
    idempotency_key UUID NOT NULL,
    request_fingerprint CHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (identity_type, actor_identity, idempotency_key)
);

CREATE TABLE trusted_api_test_mutation (
    mutation_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    request_fingerprint CHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
