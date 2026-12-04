package in.cyberuday.trustedapi.auth;

/** Trusted boundary for service-to-service identity verification. */
public interface BackendIdentityVerifier {
    BackendIdentity verify(BackendCredential credential);
}
