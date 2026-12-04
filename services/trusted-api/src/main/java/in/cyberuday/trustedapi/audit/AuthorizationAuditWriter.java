package in.cyberuday.trustedapi.audit;

/** Append-only observation boundary. Writers do not receive or return authorization decisions. */
public interface AuthorizationAuditWriter {
    void append(AuthorizationAuditEvent event);
}
