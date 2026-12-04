package in.cyberuday.trustedapi.referral;

import static org.junit.jupiter.api.Assertions.assertEquals;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.json.JsonTest;
import org.springframework.core.io.ClassPathResource;

/** Shared, credential-free fixture consumed by Flutter tests, not bundled in the app. */
@JsonTest
class ReferralContractTest {
    @Autowired ObjectMapper json;
    @Test void flutterFixtureMatchesActualBackendSerializationAndRequestDtos() throws Exception {
        var fixture = json.readTree(new ClassPathResource("contracts/referral.json").getInputStream());
        var at = Instant.parse("2026-11-06T00:00:00Z");
        var id = UUID.fromString("10000000-0000-4000-8000-000000000001");
        var referral = new Referral(id, UUID.fromString("10000000-0000-4000-8000-000000000002"),
                UUID.fromString("20000000-0000-4000-8000-000000000001"), UUID.fromString("20000000-0000-4000-8000-000000000002"),
                Referral.Status.SUBMITTED, Referral.AnalysisStatus.PARTIAL, Referral.Severity.UNKNOWN,
                Referral.Priority.URGENT, "contract-test-actor", at, at,
                List.of(UUID.fromString("30000000-0000-4000-8000-000000000001")), 1);
        var event = new Referral.Activity(UUID.fromString("40000000-0000-4000-8000-000000000001"), id,
                Referral.Action.CREATE, "contract-test-actor", Referral.Status.SUBMITTED, 1, at,
                UUID.fromString("50000000-0000-4000-8000-000000000001"));
        assertEquals(fixture.get("referral"), json.readTree(json.writeValueAsBytes(referral)));
        assertEquals(fixture.get("activity"), json.readTree(json.writeValueAsBytes(event)));
        assertEquals(referral.incidentId(), json.treeToValue(fixture.get("create"), ReferralController.Create.class).incidentId());
        assertEquals(Referral.Action.START_REVIEW,
                json.treeToValue(fixture.get("startReview"), ReferralController.Change.class).action());
    }
}
