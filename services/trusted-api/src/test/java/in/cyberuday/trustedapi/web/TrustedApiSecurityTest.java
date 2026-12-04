package in.cyberuday.trustedapi.web;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("local")
class TrustedApiSecurityTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void healthIsSafeAndPublic() throws Exception {
        mockMvc.perform(get("/health"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("ok"));
    }

    @Test
    void readinessDoesNotClaimExternalDependenciesAreReady() throws Exception {
        mockMvc.perform(get("/readiness"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.application").value("APPLICATION_READY"))
                .andExpect(jsonPath("$.externalDependencies").value("NOT_CONFIGURED"));
    }

    @Test
    void missingTokenIsUnauthorized() throws Exception {
        mockMvc.perform(get("/api/test/authenticated"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void malformedTokenIsUnauthorized() throws Exception {
        mockMvc.perform(get("/api/test/authenticated").header("Authorization", "not-a-bearer-token"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void invalidTokenIsUnauthorized() throws Exception {
        mockMvc.perform(get("/api/test/authenticated").header("Authorization", "Bearer invalid-token"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void expiredTokenIsUnauthorized() throws Exception {
        mockMvc.perform(get("/api/test/authenticated").header("Authorization", "Bearer local-test-expired-token"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void validCitizenTokenAuthenticatesWithoutStaffPrivilege() throws Exception {
        mockMvc.perform(get("/api/test/authenticated").header("Authorization", "Bearer local-test-citizen-token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.state").value("AUTHENTICATED_CITIZEN"));
        mockMvc.perform(get("/api/test/staff").header("Authorization", "Bearer local-test-citizen-token"))
                .andExpect(status().isForbidden());
    }

    @Test
    void missingStaffClaimIsNotStaff() throws Exception {
        mockMvc.perform(get("/api/test/staff").header("Authorization", "Bearer local-test-citizen-token"))
                .andExpect(status().isForbidden());
    }

    @Test
    void unknownRoleIsDeniedForStaffEndpoint() throws Exception {
        mockMvc.perform(get("/api/test/staff").header("Authorization", "Bearer local-test-unknown-role-token"))
                .andExpect(status().isForbidden());
    }

    @Test
    void clientSuppliedRoleHeadersNeverGrantStaffAccess() throws Exception {
        mockMvc.perform(get("/api/test/staff")
                        .header("Authorization", "Bearer local-test-citizen-token")
                        .header("X-Role", "STAFF")
                        .header("X-Admin", "true")
                        .header("X-Email", "not-an-authorization-source"))
                .andExpect(status().isForbidden());
    }

    @Test
    void validStaffTokenCanAccessOnlyTheTestStaffEndpoint() throws Exception {
        mockMvc.perform(get("/api/test/staff").header("Authorization", "Bearer local-test-staff-token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("authorized"));
    }

    @Test
    void ownerOnlyEndpointAllowsOnlyTheTrustedOwner() throws Exception {
        mockMvc.perform(get("/api/test/owner").header("Authorization", "Bearer local-test-citizen-token"))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/test/owner").header("Authorization", "Bearer local-test-staff-token"))
                .andExpect(status().isForbidden());
    }

    @Test
    void requestMetadataCannotGrantOwnershipOrDowngradeSensitivity() throws Exception {
        mockMvc.perform(post("/api/test/owner")
                        .header("Authorization", "Bearer local-test-staff-token")
                        .header("X-Owner-Uid", "local-staff")
                        .header("X-Sensitivity", "LOW")
                        .contentType("application/json")
                        .content("{\"ownerUid\":\"local-staff\",\"assignedTo\":\"local-staff\",\"sensitivity\":\"LOW\",\"purpose\":\"SELF_SERVICE\"}"))
                .andExpect(status().isForbidden());
    }

    @Test
    void assignedStaffRequiresServerSideAssignment() throws Exception {
        mockMvc.perform(get("/api/test/assigned-staff").header("Authorization", "Bearer local-test-staff-token"))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/test/assigned-staff")
                        .header("Authorization", "Bearer local-test-unassigned-staff-token")
                        .header("X-Assigned-To", "local-unassigned-staff"))
                .andExpect(status().isForbidden());
        mockMvc.perform(post("/api/test/assigned-staff")
                        .header("Authorization", "Bearer local-test-unassigned-staff-token")
                        .contentType("application/json")
                        .content("{\"assignedTo\":\"local-unassigned-staff\",\"ownerUid\":\"local-citizen\"}"))
                .andExpect(status().isForbidden());
    }

    @Test
    void backendEndpointCannotBeImpersonatedByClientInput() throws Exception {
        mockMvc.perform(get("/api/test/backend")
                        .header("Authorization", "Bearer local-test-citizen-token")
                        .header("X-Role", "BACKEND"))
                .andExpect(status().isForbidden());
        mockMvc.perform(get("/api/test/backend").header("Authorization", "Bearer local-test-staff-token"))
                .andExpect(status().isForbidden());
        mockMvc.perform(get("/api/test/backend").header("Authorization", "Backend local-test-backend-identity"))
                .andExpect(status().isOk());
    }

    @Test
    void backendIdentityIsSeparateFromUserIdentityAndFailsClosed() throws Exception {
        mockMvc.perform(get("/api/test/authenticated")
                        .header("Authorization", "Backend local-test-backend-identity"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.state").value("AUTHENTICATED_BACKEND"));
        mockMvc.perform(get("/api/test/backend").header("Authorization", "Backend invalid-backend-identity"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/test/backend").header("Authorization", "Backend unknown-backend-service"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/test/backend"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void forgedBackendHeadersAndBodiesNeverCreateBackendIdentity() throws Exception {
        mockMvc.perform(get("/api/test/backend")
                        .header("Authorization", "Bearer local-test-citizen-token")
                        .header("X-Backend", "true")
                        .header("X-Trusted-Service", "local-analysis-worker"))
                .andExpect(status().isForbidden());
        mockMvc.perform(post("/api/test/backend")
                        .header("Authorization", "Bearer local-test-staff-token")
                        .contentType("application/json")
                        .content("{\"role\":\"BACKEND\",\"trusted\":true,\"serviceName\":\"local-analysis-worker\"}"))
                .andExpect(status().isForbidden());
    }

    @Test
    void unknownTrustedResourceMetadataFailsClosed() throws Exception {
        mockMvc.perform(get("/api/test/unknown-resource")
                        .header("Authorization", "Bearer local-test-citizen-token")
                        .header("X-Owner-Uid", "local-citizen")
                        .header("X-Sensitivity", "LOW"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("forbidden"));
    }
}
