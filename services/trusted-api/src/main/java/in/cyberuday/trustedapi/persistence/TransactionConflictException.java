package in.cyberuday.trustedapi.persistence;

/** Controlled rollback for stale versions, duplicates or invalid workflow state. */
public final class TransactionConflictException extends RuntimeException {
    public TransactionConflictException() { super("Operation conflict."); }
}
