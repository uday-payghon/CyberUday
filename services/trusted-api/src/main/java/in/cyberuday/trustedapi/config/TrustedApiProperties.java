package in.cyberuday.trustedapi.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "cyber-uday.trusted-api")
public class TrustedApiProperties {

    private final LocalTestAuth localTestAuth = new LocalTestAuth();
    private final LocalTestBackendIdentity localTestBackendIdentity = new LocalTestBackendIdentity();
    private final FirebaseIdToken firebaseIdToken = new FirebaseIdToken();

    public LocalTestAuth getLocalTestAuth() {
        return localTestAuth;
    }

    public LocalTestBackendIdentity getLocalTestBackendIdentity() {
        return localTestBackendIdentity;
    }

    public FirebaseIdToken getFirebaseIdToken() {
        return firebaseIdToken;
    }

    public static class LocalTestAuth {
        private boolean enabled;

        public boolean isEnabled() {
            return enabled;
        }

        public void setEnabled(boolean enabled) {
            this.enabled = enabled;
        }
    }

    public static class LocalTestBackendIdentity {
        private boolean enabled;

        public boolean isEnabled() {
            return enabled;
        }

        public void setEnabled(boolean enabled) {
            this.enabled = enabled;
        }
    }

    public static class FirebaseIdToken {
        private boolean enabled;
        private String projectId = "";
        private boolean checkRevoked;

        public boolean isEnabled() {
            return enabled;
        }

        public void setEnabled(boolean enabled) {
            this.enabled = enabled;
        }

        public String getProjectId() {
            return projectId;
        }

        public void setProjectId(String projectId) {
            this.projectId = projectId == null ? "" : projectId.trim();
        }

        public boolean isCheckRevoked() {
            return checkRevoked;
        }

        public void setCheckRevoked(boolean checkRevoked) {
            this.checkRevoked = checkRevoked;
        }
    }
}
