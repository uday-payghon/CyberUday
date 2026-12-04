package in.cyberuday.trustedapi.auth;

/** Opaque transport value passed only to a backend identity verifier; it is never logged. */
public record BackendCredential(String value) {
    public BackendCredential {
        if (value == null || value.isBlank() || value.length() > 8192 || value.chars().anyMatch(Character::isWhitespace)) {
            throw new BackendIdentityVerificationException();
        }
    }
}
