package in.cyberuday.trustedapi.authorization;

public final class AuthorizationDeniedException extends RuntimeException {
    public AuthorizationDeniedException() {
        super("Authorization denied.");
    }
}
