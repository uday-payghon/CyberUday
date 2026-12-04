package in.cyberuday.trustedapi.audit;

/** Detail-free failure from an unavailable or failed audit sink. */
public final class AuthorizationAuditWriteException extends RuntimeException {
    public AuthorizationAuditWriteException() {
        super();
    }
}
