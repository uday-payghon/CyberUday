package in.cyberuday.trustedapi.web;

/** Bounded readiness state; implementations never expose dependency configuration. */
public interface ExternalDependencyReadiness {
    ReadinessState state();

    enum ReadinessState {
        NOT_CONFIGURED,
        READY,
        UNAVAILABLE
    }
}
