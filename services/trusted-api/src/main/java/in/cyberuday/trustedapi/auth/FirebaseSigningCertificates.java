package in.cyberuday.trustedapi.auth;

import com.fasterxml.jackson.databind.ObjectMapper;
import java.io.ByteArrayInputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.security.PublicKey;
import java.security.cert.CertificateFactory;
import java.security.cert.X509Certificate;
import java.security.interfaces.RSAPublicKey;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Pattern;

final class FirebaseSigningCertificates {
    private static final URI GOOGLE = URI.create(
            "https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com");
    private static final Pattern MAX_AGE = Pattern.compile("(?:^|,)\\s*max-age=([0-9]{1,9})(?:\\s*,|\\s*$)",
            Pattern.CASE_INSENSITIVE);
    private final HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3))
            .followRedirects(HttpClient.Redirect.NEVER).build();
    private final ObjectMapper json;
    private final Clock clock;

    private Map<String, X509Certificate> current = Map.of();
    private Instant expires = Instant.EPOCH;
    private Instant retryAt = Instant.EPOCH;

    FirebaseSigningCertificates(ObjectMapper json, Clock clock) {
        this.json = json;
        this.clock = clock;
    }

    synchronized PublicKey lookup(String kid) {
        Instant now = clock.instant();
        if (!now.isBefore(expires)) {
            if (now.isBefore(retryAt)) throw new TokenVerificationException();
            try {
                refresh();
            } catch (InterruptedException failure) {
                Thread.currentThread().interrupt();
                retryAt = clock.instant().plusSeconds(5);
                throw new TokenVerificationException();
            } catch (Exception failure) {
                retryAt = clock.instant().plusSeconds(5);
                throw new TokenVerificationException();
            }
        }
        X509Certificate certificate = current.get(kid);
        if (certificate == null) return null;
        try {
            certificate.checkValidity(Date.from(clock.instant()));
            return certificate.getPublicKey();
        } catch (Exception failure) {
            throw new TokenVerificationException();
        }
    }

    private void refresh() throws Exception {
        var response = client.send(HttpRequest.newBuilder(GOOGLE).timeout(Duration.ofSeconds(5)).GET().build(),
                HttpResponse.BodyHandlers.ofByteArray());
        if (response.statusCode() != 200 || response.body().length > 65_536) throw new TokenVerificationException();
        var maxAge = MAX_AGE.matcher(String.join(",", response.headers().allValues("Cache-Control")));
        if (!maxAge.find()) throw new TokenVerificationException();
        long seconds = Long.parseLong(maxAge.group(1));
        long age = response.headers().firstValueAsLong("Age").orElse(0);
        if (age < 0 || age >= seconds) throw new TokenVerificationException();
        var certificates = json.readTree(response.body());
        if (!certificates.isObject() || certificates.isEmpty() || certificates.size() > 32) {
            throw new TokenVerificationException();
        }
        var factory = CertificateFactory.getInstance("X.509");
        var keys = new HashMap<String, X509Certificate>();
        for (var field : certificates.properties()) {
            if (!field.getValue().isTextual() || !field.getKey().matches("[A-Za-z0-9_-]{1,128}")) {
                throw new TokenVerificationException();
            }
            byte[] pem = field.getValue().textValue().getBytes(StandardCharsets.US_ASCII);
            var certificate = (X509Certificate) factory.generateCertificate(new ByteArrayInputStream(pem));
            if (!(certificate.getPublicKey() instanceof RSAPublicKey rsa) || rsa.getModulus().bitLength() < 2048) {
                throw new TokenVerificationException();
            }
            keys.put(field.getKey(), certificate);
        }
        current = Map.copyOf(keys);
        expires = clock.instant().plusSeconds(Math.min(21_600, seconds - age));
    }
}
