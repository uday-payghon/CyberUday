package in.cyberuday.trustedapi.persistence;

import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.Test;

class PostgresLocalDataSourceConfigurationTest {
    private final PostgresLocalDataSourceConfiguration configuration = new PostgresLocalDataSourceConfiguration();

    @Test
    void missingLocalPostgresConfigurationFailsBeforeCreatingDatasource() {
        assertThrows(IllegalStateException.class, () ->
                configuration.postgresLocalDataSource("", "", ""));
    }
}
