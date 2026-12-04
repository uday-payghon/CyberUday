package in.cyberuday.trustedapi.persistence;

import com.zaxxer.hikari.HikariDataSource;
import in.cyberuday.trustedapi.config.PostgresConnectionTargetValidator;
import javax.sql.DataSource;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.jdbc.DataSourceBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

/** Supplies a datasource only when the explicit non-production PostgreSQL profile is active. */
@Configuration
@Profile("postgres-local")
public class PostgresLocalDataSourceConfiguration {

    @Bean
    DataSource postgresLocalDataSource(
            @Value("${CYBER_UDAY_TRUSTED_API_POSTGRES_URL:}") String url,
            @Value("${CYBER_UDAY_TRUSTED_API_POSTGRES_USERNAME:}") String username,
            @Value("${CYBER_UDAY_TRUSTED_API_POSTGRES_PASSWORD:}") String password
    ) {
        if (url.isBlank() || username.isBlank() || password.isBlank()) {
            throw new IllegalStateException("postgres-local requires explicit local PostgreSQL configuration.");
        }
        PostgresConnectionTargetValidator.requireLocalDisposableTarget(url);
        return DataSourceBuilder.create()
                .type(HikariDataSource.class)
                .url(url)
                .username(username)
                .password(password)
                .driverClassName("org.postgresql.Driver")
                .build();
    }
}
