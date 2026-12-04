package in.cyberuday.trustedapi.config;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.Test;

class PostgresConnectionTargetValidatorTest {
    @Test
    void localProfileAcceptsOnlyLoopbackDisposableTarget() {
        assertDoesNotThrow(() -> PostgresConnectionTargetValidator.requireLocalDisposableTarget(
                "jdbc:postgresql://127.0.0.1:5432/trusted_api_s35"));
    }

    @Test
    void localProfileRejectsNonLoopbackTarget() {
        assertThrows(IllegalStateException.class, () -> PostgresConnectionTargetValidator.requireLocalDisposableTarget(
                "jdbc:postgresql://database.internal/trusted_api_s35"));
    }

    @Test
    void futureProductionValidationRejectsLoopbackAndTestTargets() {
        assertThrows(IllegalStateException.class, () -> PostgresConnectionTargetValidator.rejectUnsafeProductionTarget(
                "jdbc:postgresql://localhost:5432/trusted_api_test"));
        assertThrows(IllegalStateException.class, () -> PostgresConnectionTargetValidator.rejectUnsafeProductionTarget(
                "jdbc:postgresql://database.internal/application_test"));
    }
}
