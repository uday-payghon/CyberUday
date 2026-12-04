package in.cyberuday.trustedapi.authorization;

/** Stable authorization vocabulary; it does not implement business operations. */
public enum AuthorizationAction {
    READ, CREATE, UPDATE, DELETE, ASSIGN, REVIEW, MODERATE, EXECUTE, CONFIGURE
}
