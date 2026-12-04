package in.cyberuday.trustedapi.audit;

import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Explicitly unavailable until production audit persistence is designed and configured. */
@Component
@Profile("!local & !postgres-local & !hosted-pilot")
public final class UnavailableAuthorizationAuditWriter implements AuthorizationAuditWriter {
    @Override
    public void append(AuthorizationAuditEvent event) {
        throw new AuthorizationAuditWriteException();
    }
}
