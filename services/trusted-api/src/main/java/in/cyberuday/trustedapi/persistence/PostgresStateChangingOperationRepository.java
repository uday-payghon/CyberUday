package in.cyberuday.trustedapi.persistence;

import in.cyberuday.trustedapi.idempotency.RequestFingerprint;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/** PostgreSQL implementation for the local persistence profile only. */
@Component
@Profile("postgres-local")
public final class PostgresStateChangingOperationRepository implements StateChangingOperationRepository {
    private final JdbcTemplate jdbcTemplate;

    public PostgresStateChangingOperationRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @Override
    public MutationRecord create(RequestFingerprint fingerprint) {
        Long sequence = jdbcTemplate.queryForObject(
                "INSERT INTO trusted_api_test_mutation (request_fingerprint) VALUES (?) RETURNING mutation_id",
                Long.class,
                fingerprint.value());
        if (sequence == null) {
            throw new IllegalStateException("Database did not return a mutation record.");
        }
        return new MutationRecord(sequence);
    }

    @Override
    public void rollback(MutationRecord record) {
        jdbcTemplate.update("DELETE FROM trusted_api_test_mutation WHERE mutation_id = ?", record.sequence());
    }

    public int mutationCount() {
        Integer count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM trusted_api_test_mutation", Integer.class);
        return count == null ? 0 : count;
    }
}
