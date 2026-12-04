package in.cyberuday.trustedapi.authorization;

import in.cyberuday.trustedapi.auth.AuthenticationContext;

/** Immutable input to the policy evaluator. Metadata must originate from a trusted layer. */
public record AuthorizationRequest(
        AuthenticationContext authentication,
        AuthorizationResource resource,
        AuthorizationAction action,
        AccessPolicy policy,
        TrustedResourceMetadata metadata,
        AuthorizationPurpose requiredPurpose
) { }
