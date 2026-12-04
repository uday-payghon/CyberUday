package in.cyberuday.trustedapi.config;

import java.net.URI;
import java.net.URISyntaxException;
import java.util.Locale;
import java.util.Set;

/** Validates database target categories without retaining or logging connection details. */
public final class PostgresConnectionTargetValidator {
    private static final Set<String> LOOPBACK_HOSTS = Set.of("localhost", "127.0.0.1", "::1");

    private PostgresConnectionTargetValidator() { }

    public static void requireLocalDisposableTarget(String jdbcUrl) {
        ConnectionTarget target = parse(jdbcUrl);
        if (!LOOPBACK_HOSTS.contains(target.host()) || !target.database().startsWith("trusted_api_")) {
            throw new IllegalStateException("Unsafe local PostgreSQL configuration.");
        }
    }

    public static void rejectUnsafeProductionTarget(String jdbcUrl) {
        ConnectionTarget target = parse(jdbcUrl);
        if (LOOPBACK_HOSTS.contains(target.host()) || target.database().startsWith("trusted_api_")
                || target.database().contains("test")) {
            throw new IllegalStateException("Unsafe production PostgreSQL configuration.");
        }
    }

    private static ConnectionTarget parse(String jdbcUrl) {
        if (jdbcUrl == null || !jdbcUrl.startsWith("jdbc:postgresql://")) {
            throw new IllegalStateException("Invalid PostgreSQL configuration.");
        }
        try {
            URI uri = new URI(jdbcUrl.substring("jdbc:".length()));
            String host = uri.getHost();
            String path = uri.getPath();
            String database = path == null ? "" : path.replaceFirst("^/", "");
            if (host == null || host.isBlank() || database.isBlank() || database.length() > 63) {
                throw new IllegalStateException("Invalid PostgreSQL configuration.");
            }
            return new ConnectionTarget(host.toLowerCase(Locale.ROOT), database.toLowerCase(Locale.ROOT));
        } catch (URISyntaxException exception) {
            throw new IllegalStateException("Invalid PostgreSQL configuration.");
        }
    }

    private record ConnectionTarget(String host, String database) { }
}
