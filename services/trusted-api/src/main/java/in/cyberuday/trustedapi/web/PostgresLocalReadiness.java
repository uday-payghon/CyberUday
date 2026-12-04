package in.cyberuday.trustedapi.web;

import javax.sql.DataSource;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Reports local database readiness without exposing connection details. */
@Component
@Profile("postgres-local")
public final class PostgresLocalReadiness implements ExternalDependencyReadiness {
    private final DataSource dataSource;

    public PostgresLocalReadiness(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @Override
    public ReadinessState state() {
        try (var connection = dataSource.getConnection()) {
            return connection.isValid(2) ? ReadinessState.READY : ReadinessState.UNAVAILABLE;
        } catch (Exception exception) {
            return ReadinessState.UNAVAILABLE;
        }
    }
}
