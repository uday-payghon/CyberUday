package in.cyberuday.trustedapi.persistence;

/** Typed result from an authorized state-changing transaction. */
public record TransactionResult(Outcome outcome, boolean mutated, int totalMutations) {
    public TransactionResult {
        if (outcome == null || totalMutations < 0 || (mutated && outcome != Outcome.CREATED)) {
            throw new IllegalArgumentException("Transaction result is invalid.");
        }
    }

    public enum Outcome {
        CREATED,
        DUPLICATE,
        CONFLICT,
        REJECTED,
        FAILURE
    }
}
