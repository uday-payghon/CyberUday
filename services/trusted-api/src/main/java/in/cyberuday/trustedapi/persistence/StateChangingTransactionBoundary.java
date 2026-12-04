package in.cyberuday.trustedapi.persistence;

import in.cyberuday.trustedapi.idempotency.RequestFingerprint;
import in.cyberuday.trustedapi.idempotency.RequestSecurityContext;

/**
 * Runs a mutation after authorization has already succeeded. Implementations
 * must bind idempotency reservation and mutation into one atomic operation.
 */
public interface StateChangingTransactionBoundary {

    TransactionResult execute(RequestSecurityContext context, RequestFingerprint fingerprint);

    /** Same atomic boundary for a durable operation returning an opaque reference. */
    default OperationResult execute(RequestSecurityContext context, RequestFingerprint fingerprint,
            java.util.function.Supplier<String> mutation) {
        return new OperationResult(TransactionResult.Outcome.REJECTED, null);
    }

    record OperationResult(TransactionResult.Outcome outcome, String reference) { }
}
