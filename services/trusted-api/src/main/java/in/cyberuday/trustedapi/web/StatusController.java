package in.cyberuday.trustedapi.web;

import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public final class StatusController {
    private final ExternalDependencyReadiness externalDependencyReadiness;

    public StatusController(ExternalDependencyReadiness externalDependencyReadiness) {
        this.externalDependencyReadiness = externalDependencyReadiness;
    }

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of("status", "ok");
    }

    @GetMapping("/readiness")
    public ResponseEntity<Map<String, String>> readiness() {
        ExternalDependencyReadiness.ReadinessState state = externalDependencyReadiness.state();
        if (state == ExternalDependencyReadiness.ReadinessState.UNAVAILABLE) {
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE).body(Map.of(
                    "application", "APPLICATION_NOT_READY",
                    "externalDependencies", "UNAVAILABLE"));
        }
        return ResponseEntity.ok(Map.of(
                "application", "APPLICATION_READY",
                "externalDependencies", state.name()
        ));
    }
}
