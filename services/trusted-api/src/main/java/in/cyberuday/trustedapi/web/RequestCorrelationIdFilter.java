package in.cyberuday.trustedapi.web;

import in.cyberuday.trustedapi.audit.AuthorizationAuditContext;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/** Creates tracing identity on the server; inbound client IDs are intentionally ignored. */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 2)
public final class RequestCorrelationIdFilter extends OncePerRequestFilter {
    public static final String CORRELATION_ID_ATTRIBUTE = "trustedApi.correlationId";
    public static final String CORRELATION_ID_HEADER = "X-Correlation-ID";

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String path = request.getRequestURI();
        return "/health".equals(path) || "/readiness".equals(path);
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String correlationId = AuthorizationAuditContext.newCorrelationId();
        request.setAttribute(CORRELATION_ID_ATTRIBUTE, correlationId);
        response.setHeader(CORRELATION_ID_HEADER, correlationId);
        chain.doFilter(request, response);
    }
}
