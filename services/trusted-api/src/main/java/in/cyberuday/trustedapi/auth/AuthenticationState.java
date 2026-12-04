package in.cyberuday.trustedapi.auth;

public enum AuthenticationState {
    UNAUTHENTICATED,
    AUTHENTICATED_CITIZEN,
    AUTHENTICATED_STAFF,
    AUTHENTICATED_BACKEND,
    AUTHENTICATED_EXTERNAL_REVIEWER
}
