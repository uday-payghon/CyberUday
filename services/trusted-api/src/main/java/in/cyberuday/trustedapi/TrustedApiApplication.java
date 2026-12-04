package in.cyberuday.trustedapi;

import in.cyberuday.trustedapi.config.TrustedApiProperties;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;

@SpringBootApplication
@EnableConfigurationProperties(TrustedApiProperties.class)
public class TrustedApiApplication {

    public static void main(String[] args) {
        SpringApplication.run(TrustedApiApplication.class, args);
    }
}
