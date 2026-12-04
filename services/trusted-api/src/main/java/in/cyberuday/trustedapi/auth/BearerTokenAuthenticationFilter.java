package in.cyberuday.trustedapi.auth;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Map;
import org.springframework.http.MediaType;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 1)
public final class BearerTokenAuthenticationFilter extends OncePerRequestFilter {

    public static final String AUTH_CONTEXT_ATTRIBUTE = "trustedApi.authenticationContext";

    private final TokenVerifier tokenVerifier;
    private final ObjectMapper objectMapper;
    private final org.springframework.core.env.Environment environment;

    public BearerTokenAuthenticationFilter(TokenVerifier tokenVerifier, ObjectMapper objectMapper,
            org.springframework.core.env.Environment environment) {
        this.tokenVerifier = tokenVerifier;
        this.objectMapper = objectMapper;
        this.environment = environment;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String path = request.getRequestURI();
        // Only WebAuthn assertion endpoints can establish a new identity. All
        // enrollment/recovery and referral operations still require Firebase.
        if (environment.matchesProfiles("passkeys-local") && (
                ("GET".equals(request.getMethod()) && path.equals("/api/local-passkeys/capabilities")) ||
                ("POST".equals(request.getMethod()) && java.util.Set.of(
                        "/api/local-passkeys/authentication/options", "/api/local-passkeys/authentication/finish").contains(path)))) {
            return true;
        }
        return "/health".equals(path) || "/readiness".equals(path);
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain
    ) throws ServletException, IOException {
        if (request.getAttribute(AUTH_CONTEXT_ATTRIBUTE) instanceof AuthenticationContext) {
            filterChain.doFilter(request, response);
            return;
        }
        String token = extractBearerToken(request.getHeader("Authorization"));
        if (token == null) {
            denyUnauthenticated(response);
            return;
        }

        try {
            AuthenticationContext context = AuthenticationContext.from(tokenVerifier.verify(token));
            request.setAttribute(AUTH_CONTEXT_ATTRIBUTE, context);
            filterChain.doFilter(request, response);
        } catch (TokenVerificationException | IllegalArgumentException exception) {
            denyUnauthenticated(response);
        }
    }

    private String extractBearerToken(String header) {
        if (header == null || !header.startsWith("Bearer ")) {
            return null;
        }
        String token = header.substring("Bearer ".length());
        if (token.isBlank() || token.length() > 8192 || token.chars().anyMatch(Character::isWhitespace)) {
            return null;
        }
        return token;
    }

    private void denyUnauthenticated(HttpServletResponse response) throws IOException {
        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        objectMapper.writeValue(response.getOutputStream(), Map.of("error", "unauthenticated"));
    }
}
