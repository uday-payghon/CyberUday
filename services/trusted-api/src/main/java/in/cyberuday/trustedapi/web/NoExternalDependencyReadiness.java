package in.cyberuday.trustedapi.web;

import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

@Component
@Profile("!postgres-local & !hosted-pilot")
public final class NoExternalDependencyReadiness implements ExternalDependencyReadiness {
    @Override
    public ReadinessState state() {
        return ReadinessState.NOT_CONFIGURED;
    }
}
