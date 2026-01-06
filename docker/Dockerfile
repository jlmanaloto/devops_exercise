FROM maven:3.9-amazoncorretto-17 AS build
WORKDIR /app

COPY src/pom.xml .
RUN mvn dependency:go-offline -f ./pom.xml

COPY src ./src
RUN mvn clean package -DskipTests

# Download New Relic Java Agent
RUN curl -O https://download.newrelic.com/newrelic/java-agent/newrelic-agent/current/newrelic-java.zip \
    && unzip newrelic-java.zip \
    && rm newrelic-java.zip

FROM amazoncorretto:17-alpine
WORKDIR /app

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

COPY --from=build /app/target/*.jar app.jar
COPY --from=build /app/newrelic ./newrelic

RUN chown appuser:appgroup app.jar && chown -R appuser:appgroup ./newrelic

USER appuser

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q --spider http://localhost:8080/health || exit 1

ENTRYPOINT ["java", "-javaagent:./newrelic/newrelic.jar", "-jar", "app.jar"]
