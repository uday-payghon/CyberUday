package in.cyberuday.trustedapi.auth;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.Instant;
import java.util.Map;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/** Handles only the separate Backend authorization scheme before user-token authentication. */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
public final class BackendIdentityAuthenticationFilter extends OncePerRequestFilter {
    private static final String BACKEND_SCHEME = "Backend ";

    private final BackendIdentityVerifier verifier;
    private final ObjectMapper objectMapper;

    public BackendIdentityAuthenticationFilter(BackendIdentityVerifier verifier, ObjectMapper objectMapper) {
        this.verifier = verifier;
        this.objectMapper = objectMapper;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String path = request.getRequestURI();
        return "/health".equals(path) || "/readiness".equals(path);
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        String authorization = request.getHeader("Authorization");
        if (authorization == null || !authorization.startsWith(BACKEND_SCHEME)) {
            filterChain.doFilter(request, response);
            return;
        }
        try {
            BackendIdentity identity = verifier.verify(new BackendCredential(authorization.substring(BACKEND_SCHEME.length())));
            request.setAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE, AuthenticationContext.from(identity));
            filterChain.doFilter(request, response);
        } catch (BackendIdentityVerificationException | IllegalArgumentException exception) {
            denyUnauthenticated(response);
        }
    }

    private void denyUnauthenticated(HttpServletResponse response) throws IOException {
        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        objectMapper.writeValue(response.getOutputStream(), Map.of("error", "unauthenticated"));
    }
}
