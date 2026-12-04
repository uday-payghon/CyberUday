package in.cyberuday.trustedapi.persistence;

import in.cyberuday.trustedapi.idempotency.RequestFingerprint;
import java.util.HashSet;
import java.util.Set;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Deterministic process-local fixture; this is not a production persistence implementation. */
@Component
@Profile("local & !postgres-local")
public final class LocalStateChangingOperationRepository implements StateChangingOperationRepository {
    private long nextSequence;
    private final Set<MutationRecord> records = new HashSet<>();
    private boolean failNextCreate;

    @Override
    public MutationRecord create(RequestFingerprint fingerprint) {
        if (failNextCreate) {
            failNextCreate = false;
            throw new IllegalStateException("Local test mutation failure.");
        }
        MutationRecord record = new MutationRecord(++nextSequence);
        records.add(record);
        return record;
    }

    @Override
    public void rollback(MutationRecord record) {
        records.remove(record);
    }

    public int mutationCount() {
        return records.size();
    }

    public void failNextCreate() {
        failNextCreate = true;
    }
}
