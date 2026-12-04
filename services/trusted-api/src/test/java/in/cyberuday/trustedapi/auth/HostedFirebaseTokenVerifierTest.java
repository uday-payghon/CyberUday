package in.cyberuday.trustedapi.auth;

import static org.junit.jupiter.api.Assertions.*;

import com.fasterxml.jackson.databind.ObjectMapper;
import java.nio.charset.StandardCharsets;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.Signature;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.atomic.AtomicInteger;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

class HostedFirebaseTokenVerifierTest {
    private static final String PROJECT = "cyber-uday-20";
    private static final String ISSUER = "https://securetoken.google.com/" + PROJECT;
    private static final Instant NOW = Instant.parse("2026-12-04T00:00:00Z");
    private static final ObjectMapper JSON = new ObjectMapper();
    private static final Base64.Encoder B64 = Base64.getUrlEncoder().withoutPadding();
    private static KeyPair trusted;
    private static KeyPair wrong;
    private final AtomicInteger keyLookups = new AtomicInteger();
    private final HostedFirebaseTokenVerifier verifier = new HostedFirebaseTokenVerifier(JSON,
            Clock.fixed(NOW, ZoneOffset.UTC), kid -> {
                keyLookups.incrementAndGet();
                return kid.equals("trusted-kid") ? trusted.getPublic() : null;
            });

    @BeforeAll
    static void keys() throws Exception {
        var generator = KeyPairGenerator.getInstance("RSA");
        generator.initialize(2048);
        trusted = generator.generateKeyPair();
        wrong = generator.generateKeyPair();
    }

    @Test
    void verifiesSignatureAndDiscardsAllRoleClaims() throws Exception {
        var claims = claims();
        claims.put("staff", true);
        claims.put("cyberUdayRole", "ADMIN");
        VerifiedIdentity user = verifier.verify(sign(claims, "trusted-kid", trusted));
        assertEquals("synthetic-citizen", user.uid());
        assertEquals(Set.of(), user.claims());
        assertEquals(AuthenticationState.AUTHENTICATED_CITIZEN, AuthenticationContext.from(user).state());
    }

    @Test
    void wrongProjectWrongIssuerAndExpiredFailBeforeFetchingKeys() throws Exception {
        var claims = claims();
        claims.put("aud", "other-project");
        assertThrows(TokenVerificationException.class, () -> verifier.verify(sign(claims, "trusted-kid", trusted)));
        claims.put("aud", PROJECT);
        claims.put("iss", "https://securetoken.google.com/demo-emulator");
        assertThrows(TokenVerificationException.class, () -> verifier.verify(sign(claims, "trusted-kid", trusted)));
        claims.put("iss", ISSUER);
        claims.put("exp", NOW.getEpochSecond());
        assertThrows(TokenVerificationException.class, () -> verifier.verify(sign(claims, "trusted-kid", trusted)));
        assertEquals(0, keyLookups.get());
    }

    @Test
    void rejectsUnsignedEmulatorAndMalformedTokens() throws Exception {
        String unsigned = encode("{\"alg\":\"none\",\"kid\":\"trusted-kid\"}") + "."
                + encode(JSON.writeValueAsString(claims())) + ".";
        for (String token : Set.of(unsigned, unsigned + "AA", "malformed", "x".repeat(8193), "a.++.b")) {
            assertThrows(TokenVerificationException.class, () -> verifier.verify(token));
        }
        assertEquals(0, keyLookups.get());
    }

    @Test
    void rejectsForgedSignaturesAndUnknownKeyIds() throws Exception {
        assertThrows(TokenVerificationException.class, () -> verifier.verify(sign(claims(), "trusted-kid", wrong)));
        assertThrows(TokenVerificationException.class, () -> verifier.verify(sign(claims(), "unknown-kid", trusted)));
    }

    @Test
    void rejectsDuplicateClaimsAndFutureAuthentication() throws Exception {
        var claims = claims();
        claims.put("auth_time", NOW.plusSeconds(1).getEpochSecond());
        assertThrows(TokenVerificationException.class, () -> verifier.verify(sign(claims, "trusted-kid", trusted)));
        String validClaims = JSON.writeValueAsString(claims());
        String duplicates = "{\"aud\":\"other\"," + validClaims.substring(1);
        assertThrows(TokenVerificationException.class, () -> verifier.verify(signJson(duplicates, "trusted-kid", trusted)));
        assertEquals(0, keyLookups.get());
    }

    private static LinkedHashMap<String, Object> claims() {
        return new LinkedHashMap<>(Map.of("aud", PROJECT, "iss", ISSUER, "sub", "synthetic-citizen",
                "iat", NOW.minusSeconds(30).getEpochSecond(), "exp", NOW.plusSeconds(300).getEpochSecond(),
                "auth_time", NOW.minusSeconds(60).getEpochSecond()));
    }

    private static String sign(Map<String, Object> claims, String kid, KeyPair pair) throws Exception {
        return signJson(JSON.writeValueAsString(claims), kid, pair);
    }

    private static String signJson(String claims, String kid, KeyPair pair) throws Exception {
        String input = encode(JSON.writeValueAsString(Map.of("alg", "RS256", "kid", kid))) + "." + encode(claims);
        var signer = Signature.getInstance("SHA256withRSA");
        signer.initSign(pair.getPrivate());
        signer.update(input.getBytes(StandardCharsets.US_ASCII));
        return input + "." + B64.encodeToString(signer.sign());
    }

    private static String encode(String value) {
        return B64.encodeToString(value.getBytes(StandardCharsets.UTF_8));
    }
}
