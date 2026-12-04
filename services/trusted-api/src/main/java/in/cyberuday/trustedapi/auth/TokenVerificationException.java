package in.cyberuday.trustedapi.auth;

public final class TokenVerificationException extends RuntimeException {

    public TokenVerificationException() {
        super("Token verification failed.");
    }
}
