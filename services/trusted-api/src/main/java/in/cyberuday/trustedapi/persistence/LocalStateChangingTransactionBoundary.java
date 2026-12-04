package in.cyberuday.trustedapi.persistence;

import in.cyberuday.trustedapi.idempotency.IdempotencyKey;
import in.cyberuday.trustedapi.idempotency.IdempotencyScope;
import in.cyberuday.trustedapi.idempotency.RequestFingerprint;
import in.cyberuday.trustedapi.idempotency.RequestSecurityContext;
import java.util.HashMap;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

/**
 * Local-only synchronization point for reservation plus mutation. Any mutation
 * failure removes its reservation before a result is returned.
 */
@Service
@Profile("local & !postgres-local")
public final class LocalStateChangingTransactionBoundary implements StateChangingTransactionBoundary {
    private static final int MAX_RESERVATIONS = 4096;

    private final StateChangingOperationRepository repository;
    private final Map<ScopedKey, RequestFingerprint> reservations = new HashMap<>();

    public LocalStateChangingTransactionBoundary(StateChangingOperationRepository repository) {
        this.repository = repository;
    }

    @Override
    public synchronized TransactionResult execute(RequestSecurityContext context, RequestFingerprint fingerprint) {
        if (context == null || fingerprint == null || context.idempotencyKey().isEmpty()) {
            return result(TransactionResult.Outcome.REJECTED, false);
        }

        ScopedKey scopedKey = new ScopedKey(IdempotencyScope.from(context), context.idempotencyKey().orElseThrow());
        RequestFingerprint existing = reservations.get(scopedKey);
        if (existing != null) {
            return result(existing.equals(fingerprint) ? TransactionResult.Outcome.DUPLICATE
                    : TransactionResult.Outcome.CONFLICT, false);
        }
        if (reservations.size() >= MAX_RESERVATIONS) {
            return result(TransactionResult.Outcome.FAILURE, false);
        }

        reservations.put(scopedKey, fingerprint);
        StateChangingOperationRepository.MutationRecord mutation = null;
        try {
            mutation = repository.create(fingerprint);
            return result(TransactionResult.Outcome.CREATED, true);
        } catch (RuntimeException exception) {
            if (mutation != null) {
                repository.rollback(mutation);
            }
            reservations.remove(scopedKey);
            return result(TransactionResult.Outcome.FAILURE, false);
        }
    }

    private TransactionResult result(TransactionResult.Outcome outcome, boolean mutated) {
        return new TransactionResult(outcome, mutated, mutationCount());
    }

    public int mutationCount() {
        return repository instanceof LocalStateChangingOperationRepository localRepository
                ? localRepository.mutationCount() : 0;
    }

    private record ScopedKey(IdempotencyScope scope, IdempotencyKey key) { }
}
