package in.cyberuday.trustedapi.web;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.Arrays;
import java.util.Locale;
import java.util.Set;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Profile;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/** Exact local origin only, before bearer authentication; never grants API access. */
@Component
@Profile("auth-emulator-local")
@Order(Ordered.HIGHEST_PRECEDENCE)
public final class LocalBrowserCorsFilter extends OncePerRequestFilter {
    private final String origin;
    public LocalBrowserCorsFilter(@Value("${cyber-uday.local-browser-origin}") String origin) {this.origin=origin;}
    @Override protected boolean shouldNotFilter(HttpServletRequest request) {
        return !request.getRequestURI().startsWith("/api/referrals")
                && !request.getRequestURI().startsWith("/api/local-passkeys");
    }
    @Override protected void doFilterInternal(HttpServletRequest req,HttpServletResponse res,FilterChain chain)
            throws ServletException,IOException {
        String actual=req.getHeader("Origin");
        if (actual!=null && !origin.equals(actual)) {res.setStatus(403);return;}
        res.setHeader("Vary","Origin, Access-Control-Request-Method, Access-Control-Request-Headers");
        if (origin.equals(actual)) res.setHeader("Access-Control-Allow-Origin",origin);
        if ("OPTIONS".equals(req.getMethod())) {
            String headers=req.getHeader("Access-Control-Request-Headers");
            Set<String> allowed=Set.of("authorization","content-type","idempotency-key","accept");
            boolean valid=headers==null || Arrays.stream(headers.toLowerCase(Locale.ROOT).split(","))
                    .allMatch(h->allowed.contains(h.trim()));
            String method=req.getHeader("Access-Control-Request-Method");
            if (!origin.equals(actual) || !("GET".equals(method) || "POST".equals(method)) || !valid) {
                res.setStatus(403);return;
            }
            res.setHeader("Access-Control-Allow-Methods","GET, POST");
            res.setHeader("Access-Control-Allow-Headers","Authorization, Content-Type, Idempotency-Key, Accept");
            res.setStatus(204);return;
        }
        chain.doFilter(req,res);
    }
}
