package in.cyberuday.trustedapi.resource;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import in.cyberuday.trustedapi.authorization.AuthorizationPurpose;
import in.cyberuday.trustedapi.authorization.AuthorizationResource;
import in.cyberuday.trustedapi.authorization.DataSensitivity;
import org.junit.jupiter.api.Test;

class LocalResourceMetadataRepositoryTest {
    private final LocalResourceMetadataRepository repository = new LocalResourceMetadataRepository();

    @Test
    void citizenFixtureHasTrustedOwnerAndSelfServicePurpose() {
        var result = repository.find(AuthorizationResource.USER_PROFILE, "local-citizen-profile");
        assertTrue(result.isPresent());
        assertEquals("local-citizen", result.orElseThrow().ownerUid());
        assertEquals(AuthorizationPurpose.SELF_SERVICE, result.orElseThrow().purpose());
        assertEquals(DataSensitivity.LOW, result.orElseThrow().sensitivity());
    }

    @Test
    void assignedIncidentFixtureHasTrustedStaffAssignment() {
        var result = repository.find(AuthorizationResource.CYBER_INCIDENT, "local-assigned-incident");
        assertTrue(result.isPresent());
        assertEquals("local-staff", result.orElseThrow().assignedTo());
        assertEquals(DataSensitivity.HIGH, result.orElseThrow().sensitivity());
    }

    @Test
    void wrongResourceTypeOrUnknownIdentityDoesNotProduceMetadata() {
        assertFalse(repository.find(AuthorizationResource.REPORT, "local-citizen-profile").isPresent());
        assertFalse(repository.find(AuthorizationResource.USER_PROFILE, "unknown").isPresent());
        assertFalse(repository.find(null, "local-citizen-profile").isPresent());
    }
}
