package in.cyberuday.trustedapi.auth;

import com.fasterxml.jackson.core.JsonParser;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.nio.charset.StandardCharsets;
import java.security.PublicKey;
import java.security.Signature;
import java.time.Clock;
import java.time.Instant;
import java.util.Base64;
import java.util.Set;
import java.util.function.Function;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Verifies Firebase ID tokens with Google's Secure Token signing keys; no Firebase admin credentials. */
@Component
@Profile("hosted-pilot")
public final class HostedFirebaseTokenVerifier implements TokenVerifier {
    private static final String PROJECT = "cyber-uday-20";
    private static final String ISSUER = "https://securetoken.google.com/" + PROJECT;
    private static final int TOKEN_LIMIT = 8192;

    private final ObjectMapper json;
    private final Clock clock;
    private final Function<String, PublicKey> signingKey;

    @Autowired
    public HostedFirebaseTokenVerifier(ObjectMapper json) {
        this(json, Clock.systemUTC(), new FirebaseSigningCertificates(json, Clock.systemUTC())::lookup);
    }

    HostedFirebaseTokenVerifier(ObjectMapper json, Clock clock, Function<String, PublicKey> signingKey) {
        this.json = json.copy().enable(JsonParser.Feature.STRICT_DUPLICATE_DETECTION)
                .enable(com.fasterxml.jackson.databind.DeserializationFeature.FAIL_ON_TRAILING_TOKENS);
        this.clock = clock;
        this.signingKey = signingKey;
    }

    @Override
    public VerifiedIdentity verify(String token) {
        try {
            if (token == null || token.length() > TOKEN_LIMIT) throw new TokenVerificationException();
            String[] parts = token.split("\\.", -1);
            if (parts.length != 3) throw new TokenVerificationException();
            for (String part : parts) {
                if (!part.matches("[A-Za-z0-9_-]+")) throw new TokenVerificationException();
            }

            JsonNode header = json.readTree(Base64.getUrlDecoder().decode(parts[0]));
            String kid = text(header, "kid");
            if (!"RS256".equals(text(header, "alg")) || !kid.matches("[A-Za-z0-9_-]{1,128}")
                    || header.has("crit") || header.has("b64")) throw new TokenVerificationException();

            JsonNode claims = json.readTree(Base64.getUrlDecoder().decode(parts[1]));
            String uid = text(claims, "sub");
            Instant now = clock.instant();
            Instant issued = time(claims, "iat");
            Instant expiry = time(claims, "exp");
            Instant authenticated = time(claims, "auth_time");
            if (!PROJECT.equals(text(claims, "aud")) || !ISSUER.equals(text(claims, "iss"))
                    || !uid.matches("[A-Za-z0-9:_-]{1,128}")
                    || issued.isAfter(now) || !expiry.isAfter(now) || !expiry.isAfter(issued)
                    || authenticated.isAfter(issued)) throw new TokenVerificationException();

            PublicKey key = signingKey.apply(kid);
            if (key == null) throw new TokenVerificationException();
            Signature signature = Signature.getInstance("SHA256withRSA");
            signature.initVerify(key);
            signature.update((parts[0] + "." + parts[1]).getBytes(StandardCharsets.US_ASCII));
            if (!signature.verify(Base64.getUrlDecoder().decode(parts[2]))) throw new TokenVerificationException();

            // Hosted authentication establishes a citizen UID, never operational roles.
            return new VerifiedIdentity(uid, Set.of(), issued, expiry);
        } catch (Exception failure) {
            throw new TokenVerificationException();
        }
    }

    private static String text(JsonNode object, String name) {
        if (object == null || !object.isObject() || !object.path(name).isTextual()) {
            throw new TokenVerificationException();
        }
        return object.path(name).textValue();
    }

    private static Instant time(JsonNode object, String name) {
        if (object == null || !object.isObject() || !object.path(name).isIntegralNumber()
                || !object.path(name).canConvertToLong() || object.path(name).longValue() <= 0) {
            throw new TokenVerificationException();
        }
        return Instant.ofEpochSecond(object.path(name).longValue());
    }
}
