package in.cyberuday.trustedapi.audit;

import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Local-only append-only audit sink for deterministic tests and localhost smoke checks. */
@Component
@Profile("local & !postgres-local")
public final class InMemoryAuthorizationAuditWriter implements AuthorizationAuditWriter {
    private final CopyOnWriteArrayList<AuthorizationAuditEvent> events = new CopyOnWriteArrayList<>();

    @Override
    public void append(AuthorizationAuditEvent event) {
        events.add(event);
    }

    public List<AuthorizationAuditEvent> snapshot() {
        return List.copyOf(events);
    }
}
