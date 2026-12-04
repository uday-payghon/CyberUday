package in.cyberuday.trustedapi.passkey;

import in.cyberuday.trustedapi.auth.AuthenticationContext;
import in.cyberuday.trustedapi.auth.BearerTokenAuthenticationFilter;
import jakarta.servlet.http.HttpServletRequest;
import java.util.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("passkeys-local")
@RequestMapping("/api/local-passkeys")
public final class LocalPasskeyController {
    private final LocalPasskeyService service;
    private final String origin;
    public LocalPasskeyController(LocalPasskeyService service,@Value("${cyber-uday.local-browser-origin}") String origin) {
        this.service=service;this.origin=origin;
    }
    public record Input(LocalPasskeyService.Portal portal, UUID requestId, String response) { }
    private void check(HttpServletRequest req) {
        if (!origin.equals(req.getHeader("Origin")) || req.getContentLengthLong()>40000) throw new IllegalArgumentException();
    }
    private AuthenticationContext actor(HttpServletRequest req) {
        return (AuthenticationContext)req.getAttribute(BearerTokenAuthenticationFilter.AUTH_CONTEXT_ATTRIBUTE);
    }
    private String token(HttpServletRequest req) {return req.getHeader("Authorization").substring(7);}
    @GetMapping("/capabilities") public Map<String,Object> capabilities(HttpServletRequest req) {
        check(req);return Map.of("localOnly",true,"rpId","localhost","origin",origin);
    }
    @PostMapping("/registration/options") public Object registration(HttpServletRequest req,@RequestBody Input in) throws Exception {
        check(req);return service.registration(actor(req),in.portal(),token(req));
    }
    @PostMapping("/registration/finish") public Object register(HttpServletRequest req,@RequestBody Input in) throws Exception {
        check(req);service.register(actor(req),in.portal(),token(req),in.requestId(),in.response());return Map.of("registered",true);
    }
    @PostMapping("/authentication/options") public Object options(HttpServletRequest req,@RequestBody Input in) throws Exception {
        check(req);return service.authentication(in.portal());
    }
    @PostMapping("/authentication/finish") public Object authenticate(HttpServletRequest req,@RequestBody Input in) throws Exception {
        check(req);return Map.of("customToken",service.authenticate(in.portal(),in.requestId(),in.response()));
    }
    @PostMapping("/credentials/revoke") public Object revoke(HttpServletRequest req,@RequestBody Input in) {
        check(req);service.revoke(actor(req),in.portal(),token(req));return Map.of("revoked",true);
    }
    @ExceptionHandler(Exception.class) public ResponseEntity<Map<String,String>> denied() {
        return ResponseEntity.status(403).header("Cache-Control","no-store").body(Map.of("error","passkey_unavailable"));
    }
    @ModelAttribute public void noCache(jakarta.servlet.http.HttpServletResponse response) { response.setHeader("Cache-Control","no-store"); }
}
