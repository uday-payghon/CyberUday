package in.cyberuday.trustedapi.idempotency;

import in.cyberuday.trustedapi.persistence.StateChangingTransactionBoundary;
import in.cyberuday.trustedapi.persistence.LocalStateChangingTransactionBoundary;
import in.cyberuday.trustedapi.persistence.TransactionResult;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

/** Test-only operation counter; it performs no business mutation. */
@Service
@Profile("local")
public final class LocalIdempotentTestOperation {
    private final StateChangingTransactionBoundary transactionBoundary;

    public LocalIdempotentTestOperation(StateChangingTransactionBoundary transactionBoundary) {
        this.transactionBoundary = transactionBoundary;
    }

    public Result execute(RequestSecurityContext context, RequestFingerprint fingerprint) {
        TransactionResult result = transactionBoundary.execute(context, fingerprint);
        return new Result(result.outcome(), result.mutated(), result.totalMutations());
    }

    public int executionCount() {
        return transactionBoundary instanceof LocalStateChangingTransactionBoundary localBoundary
                ? localBoundary.mutationCount() : 0;
    }

    public record Result(TransactionResult.Outcome outcome, boolean executed, int totalExecutions) { }
}
