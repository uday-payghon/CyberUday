package in.cyberuday.trustedapi.auth;

/**
 * Verifies a bearer token and returns only trusted token-derived identity data.
 * A Firebase implementation belongs in a later, separately reviewed phase.
 */
public interface TokenVerifier {
    VerifiedIdentity verify(String bearerToken) throws TokenVerificationException;
}
