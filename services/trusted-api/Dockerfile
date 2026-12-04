FROM maven:3.9.11-eclipse-temurin-21 AS build

WORKDIR /workspace

COPY pom.xml ./
COPY src ./src
RUN mvn --batch-mode --no-transfer-progress -DskipTests package

FROM eclipse-temurin:21-jre-jammy@sha256:a1f290685211bdddc1bae17d9de360807e6e2c21db84111d9420416786905e9c

RUN groupadd --gid 10001 trustedapi \
    && useradd --uid 10001 --gid trustedapi --create-home --shell /usr/sbin/nologin trustedapi

WORKDIR /app

COPY --from=build --chown=trustedapi:trustedapi /workspace/target/trusted-api-0.0.1-SNAPSHOT.jar /app/trusted-api.jar

USER trustedapi:trustedapi

ENV JAVA_TOOL_OPTIONS="-Xms32m -Xmx160m -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -XX:MaxDirectMemorySize=24m -XX:ActiveProcessorCount=1 -Xss512k"

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/trusted-api.jar"]
