package in.cyberuday.trustedapi.config;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import in.cyberuday.trustedapi.web.ExternalDependencyReadiness;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.Set;
import java.util.stream.Collectors;
import org.postgresql.ds.PGSimpleDataSource;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

@Configuration(proxyBeanMethods = false)
@Profile("hosted-pilot")
public class HostedPilotConfiguration {
    private static final String READINESS_SQL = """
            SELECT current_user = 'cyber_uday_runtime'
              AND current_schema() = 'trusted_api'
              AND has_table_privilege(current_user, 'trusted_api.trusted_api_authorization_audit_event', 'INSERT')
              AND NOT has_schema_privilege(current_user, 'trusted_api', 'CREATE')
              AND NOT has_table_privilege(current_user, 'trusted_api.trusted_local_passkey', 'SELECT')
              AND EXISTS (SELECT 1 FROM pg_stat_ssl WHERE pid = pg_backend_pid() AND ssl)
            """;

    @Bean(destroyMethod = "close")
    HikariDataSource hostedPilotDataSource(ProfileSafetyValidator validatedProfiles,
            @Value("${cyber-uday.hosted-pilot.database-host}") String host,
            @Value("${cyber-uday.hosted-pilot.database-project-ref}") String projectRef,
            @Value("${cyber-uday.hosted-pilot.database-password}") String password,
            @Value("${cyber-uday.hosted-pilot.database-ca-path}") String caPath) {
        var config = new HikariConfig();
        config.setPoolName("hosted-pilot");
        config.setDataSource(pilotPostgres(host, projectRef, password, caPath));
        config.setMaximumPoolSize(3);
        config.setMinimumIdle(0);
        config.setConnectionTimeout(4_000);
        config.setValidationTimeout(2_000);
        // Start with readiness false if staging is asleep or temporarily unreachable.
        config.setInitializationFailTimeout(-1);
        return new HikariDataSource(config);
    }

    static PGSimpleDataSource pilotPostgres(String host, String projectRef, String password, String caPath) {
        if (!host.matches("aws-[0-9]{1,2}-ap-south-1\\.pooler\\.supabase\\.com")
                || !projectRef.matches("[a-z]{20}") || password.isBlank() || caPath.isBlank()) {
            throw new IllegalStateException("Hosted pilot database configuration is invalid.");
        }
        Path ca;
        try {
            ca = Path.of(caPath);
            if (!ca.isAbsolute() || !Files.isRegularFile(ca) || !Files.isReadable(ca)) {
                throw new IllegalArgumentException();
            }
        } catch (RuntimeException failure) {
            throw new IllegalStateException("Hosted pilot requires a readable database CA file.");
        }

        var postgres = new PGSimpleDataSource();
        postgres.setServerNames(new String[] {host});
        postgres.setPortNumbers(new int[] {5432});
        postgres.setDatabaseName("postgres");
        postgres.setUser("cyber_uday_runtime." + projectRef);
        postgres.setPassword(password);
        postgres.setSslMode("verify-full");
        postgres.setSslRootCert(ca.toString());
        postgres.setCurrentSchema("trusted_api");
        postgres.setConnectTimeout(5);
        postgres.setSocketTimeout(9);
        postgres.setApplicationName("cyber-uday-hosted-pilot");
        return postgres;
    }

    @Bean
    ExternalDependencyReadiness hostedPilotReadiness(HikariDataSource hostedPilotDataSource) {
        return () -> {
            try (var connection = hostedPilotDataSource.getConnection();
                    var statement = connection.prepareStatement(READINESS_SQL)) {
                statement.setQueryTimeout(2);
                try (var rows = statement.executeQuery()) {
                    return rows.next() && rows.getBoolean(1)
                            ? ExternalDependencyReadiness.ReadinessState.READY
                            : ExternalDependencyReadiness.ReadinessState.UNAVAILABLE;
                }
            } catch (Exception failure) {
                return ExternalDependencyReadiness.ReadinessState.UNAVAILABLE;
            }
        };
    }

    @Bean
    PilotEnrollment pilotEnrollment(@Value("${cyber-uday.hosted-pilot.allowed-uids}") String uids) {
        return new PilotEnrollment(uids.isBlank() ? Set.of() : Arrays.stream(uids.split(",", -1))
                .map(String::strip).collect(Collectors.toUnmodifiableSet()));
    }

    public record PilotEnrollment(Set<String> uids) {
        public PilotEnrollment {
            uids = Set.copyOf(uids);
            if (uids.size() > 16 || uids.stream().anyMatch(uid -> !uid.matches("[A-Za-z0-9:_-]{1,128}"))) {
                throw new IllegalStateException("Hosted pilot enrollment configuration is invalid.");
            }
        }
    }
}
