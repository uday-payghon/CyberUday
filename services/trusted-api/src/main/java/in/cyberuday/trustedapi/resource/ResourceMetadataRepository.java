package in.cyberuday.trustedapi.resource;

import in.cyberuday.trustedapi.authorization.AuthorizationResource;
import in.cyberuday.trustedapi.authorization.TrustedResourceMetadata;
import java.util.Optional;

/**
 * Trusted boundary for authorization metadata. Implementations must obtain data
 * from a server-controlled source, never HTTP request data.
 */
public interface ResourceMetadataRepository {

    Optional<TrustedResourceMetadata> find(AuthorizationResource resource, String resourceId);
}
