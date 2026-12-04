package in.cyberuday.trustedapi.resource;

import in.cyberuday.trustedapi.authorization.AuthorizationPurpose;
import in.cyberuday.trustedapi.authorization.AuthorizationResource;
import in.cyberuday.trustedapi.authorization.DataSensitivity;
import in.cyberuday.trustedapi.authorization.TrustedResourceMetadata;
import java.util.Map;
import java.util.Optional;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Local-only deterministic fixtures; this class is not a production persistence implementation. */
@Component
@Profile("local")
public final class LocalResourceMetadataRepository implements ResourceMetadataRepository {
    private static final Map<ResourceKey, TrustedResourceMetadata> FIXTURES = Map.of(
            new ResourceKey(AuthorizationResource.USER_PROFILE, "local-citizen-profile"),
            TrustedResourceMetadata.fromTrustedSource(
                    "local-citizen", "trusted-local-repository", null, DataSensitivity.LOW,
                    AuthorizationPurpose.SELF_SERVICE, false, false),
            new ResourceKey(AuthorizationResource.CYBER_INCIDENT, "local-assigned-incident"),
            TrustedResourceMetadata.fromTrustedSource(
                    "local-citizen", "trusted-local-repository", "local-staff", DataSensitivity.HIGH,
                    AuthorizationPurpose.INCIDENT_INVESTIGATION, false, false),
            new ResourceKey(AuthorizationResource.ADMIN_CONFIGURATION, "local-staff-configuration"),
            TrustedResourceMetadata.fromTrustedSource(
                    null, "trusted-local-repository", null, DataSensitivity.LOW,
                    AuthorizationPurpose.ADMINISTRATION, false, false),
            new ResourceKey(AuthorizationResource.ADMIN_CONFIGURATION, "local-backend-configuration"),
            TrustedResourceMetadata.fromTrustedSource(
                    null, "trusted-local-repository", null, DataSensitivity.CRITICAL,
                    AuthorizationPurpose.SYSTEM_ANALYSIS, false, false));

    @Override
    public Optional<TrustedResourceMetadata> find(AuthorizationResource resource, String resourceId) {
        if (resource == null || resourceId == null || resourceId.isBlank()) {
            return Optional.empty();
        }
        return Optional.ofNullable(FIXTURES.get(new ResourceKey(resource, resourceId)));
    }

    private record ResourceKey(AuthorizationResource resource, String resourceId) { }
}
