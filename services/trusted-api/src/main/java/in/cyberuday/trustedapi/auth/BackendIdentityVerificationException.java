package in.cyberuday.trustedapi.auth;

/** Deliberately detail-free failure for missing, invalid, or unavailable service identity. */
public final class BackendIdentityVerificationException extends RuntimeException {
    public BackendIdentityVerificationException() {
        super();
    }
}
