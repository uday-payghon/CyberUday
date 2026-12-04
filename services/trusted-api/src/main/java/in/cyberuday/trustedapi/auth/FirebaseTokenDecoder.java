package in.cyberuday.trustedapi.auth;

/**
 * Firebase Admin SDK adapter boundary. Tests use a deterministic fake decoder
 * rather than fabricated signed Firebase tokens.
 */
public interface FirebaseTokenDecoder {
    FirebaseVerifiedToken decode(String bearerToken, boolean checkRevoked) throws TokenVerificationException;
}
