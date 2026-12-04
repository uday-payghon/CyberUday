package in.cyberuday.trustedapi.idempotency;

import java.util.HashMap;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Bounded, process-local test fixture. Never suitable for production replay protection. */
@Component
@Profile("local")
public final class LocalInMemoryIdempotencyStore implements IdempotencyStore {
    private static final int MAX_ENTRIES = 4096;
    private final Map<ScopedKey, RequestFingerprint> entries = new HashMap<>();

    @Override
    public synchronized IdempotencyOutcome reserve(
            IdempotencyScope scope, IdempotencyKey key, RequestFingerprint fingerprint
    ) {
        ScopedKey scopedKey = new ScopedKey(scope, key);
        RequestFingerprint existing = entries.get(scopedKey);
        if (existing != null) {
            return existing.equals(fingerprint)
                    ? IdempotencyOutcome.DUPLICATE_SAME_REQUEST
                    : IdempotencyOutcome.CONFLICTING_REQUEST;
        }
        if (entries.size() >= MAX_ENTRIES) {
            return IdempotencyOutcome.STORE_UNAVAILABLE;
        }
        entries.put(scopedKey, fingerprint);
        return IdempotencyOutcome.NEW;
    }

    private record ScopedKey(IdempotencyScope scope, IdempotencyKey key) { }
}
