package in.cyberuday.trustedapi.persistence;

import in.cyberuday.trustedapi.idempotency.IdempotencyScope;
import in.cyberuday.trustedapi.idempotency.RequestFingerprint;
import in.cyberuday.trustedapi.idempotency.RequestSecurityContext;
import java.util.UUID;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionOperations;

/**
 * PostgreSQL transaction boundary for local validation. An exception escapes the
 * transaction callback so both the reservation and mutation are rolled back.
 */
@Service
@Profile("postgres-local")
public final class PostgresStateChangingTransactionBoundary implements StateChangingTransactionBoundary {
    private final JdbcTemplate jdbcTemplate;
    private final StateChangingOperationRepository repository;
    private final TransactionOperations transactions;

    public PostgresStateChangingTransactionBoundary(
            JdbcTemplate jdbcTemplate,
            StateChangingOperationRepository repository,
            TransactionOperations transactions
    ) {
        this.jdbcTemplate = jdbcTemplate;
        this.repository = repository;
        this.transactions = transactions;
    }

    @Override
    public TransactionResult execute(RequestSecurityContext context, RequestFingerprint fingerprint) {
        if (context == null || fingerprint == null || context.idempotencyKey().isEmpty()) {
            return result(TransactionResult.Outcome.REJECTED, false);
        }
        try {
            return transactions.execute(status -> executeInTransaction(context, fingerprint));
        } catch (RuntimeException exception) {
            return result(TransactionResult.Outcome.FAILURE, false);
        }
    }

    private TransactionResult executeInTransaction(RequestSecurityContext context, RequestFingerprint fingerprint) {
        IdempotencyScope scope = IdempotencyScope.from(context);
        UUID idempotencyKey = UUID.fromString(context.idempotencyKey().orElseThrow().value());
        int reserved = reserve(scope, idempotencyKey, fingerprint);
        if (reserved == 0) {
            String existingFingerprint = jdbcTemplate.queryForObject(
                    "SELECT request_fingerprint FROM trusted_api_idempotency "
                            + "WHERE identity_type = ? AND actor_identity = ? AND idempotency_key = ?",
                    String.class,
                    scope.identityType().name(), scope.actorIdentity(), idempotencyKey);
            return result(fingerprint.value().equals(existingFingerprint)
                    ? TransactionResult.Outcome.DUPLICATE : TransactionResult.Outcome.CONFLICT, false);
        }

        repository.create(fingerprint);
        return result(TransactionResult.Outcome.CREATED, true);
    }

    private int reserve(IdempotencyScope scope, UUID idempotencyKey, RequestFingerprint fingerprint) {
        return jdbcTemplate.update(
                "INSERT INTO trusted_api_idempotency "
                        + "(identity_type, actor_identity, idempotency_key, request_fingerprint) "
                        + "VALUES (?, ?, ?, ?) ON CONFLICT DO NOTHING",
                scope.identityType().name(), scope.actorIdentity(), idempotencyKey, fingerprint.value());
    }

    @Override
    public OperationResult execute(RequestSecurityContext context, RequestFingerprint fingerprint,
            java.util.function.Supplier<String> mutation) {
        if (context == null || fingerprint == null || mutation == null || context.idempotencyKey().isEmpty()) {
            return new OperationResult(TransactionResult.Outcome.REJECTED, null);
        }
        try {
            return transactions.execute(status -> {
                var scope = IdempotencyScope.from(context);
                var key = UUID.fromString(context.idempotencyKey().orElseThrow().value());
                if (reserve(scope, key, fingerprint) == 0) {
                    return jdbcTemplate.queryForObject("SELECT request_fingerprint, operation_reference "
                            + "FROM trusted_api_idempotency WHERE identity_type=? AND actor_identity=? AND idempotency_key=?",
                            (row, n) -> new OperationResult(fingerprint.value().equals(row.getString(1))
                                    ? TransactionResult.Outcome.DUPLICATE : TransactionResult.Outcome.CONFLICT,
                                    row.getString(2)), scope.identityType().name(), scope.actorIdentity(), key);
                }
                String reference = mutation.get();
                UUID.fromString(reference);
                int completed = jdbcTemplate.update("UPDATE trusted_api_idempotency SET operation_reference=? "
                        + "WHERE identity_type=? AND actor_identity=? AND idempotency_key=?",
                        reference, scope.identityType().name(), scope.actorIdentity(), key);
                if (completed != 1) throw new IllegalStateException("Operation reservation was not completed.");
                return new OperationResult(TransactionResult.Outcome.CREATED, reference);
            });
        } catch (TransactionConflictException exception) {
            return new OperationResult(TransactionResult.Outcome.CONFLICT, null);
        } catch (RuntimeException exception) {
            return new OperationResult(TransactionResult.Outcome.FAILURE, null);
        }
    }

    private TransactionResult result(TransactionResult.Outcome outcome, boolean mutated) {
        int count = repository instanceof PostgresStateChangingOperationRepository postgresRepository
                ? postgresRepository.mutationCount() : 0;
        return new TransactionResult(outcome, mutated, count);
    }
}
