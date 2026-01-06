# Monitoring and Observability

We use **New Relic** for Application Performance Monitoring (APM) and **CloudWatch Logs** for infrastructure logging.

## 1. New Relic Integration

The Java application is instrumented with the New Relic Java Agent, which is baked into the Docker image.

### Setup

To enable monitoring, you must provide your New Relic License Key as an environment variable to the container.

1.  **Get License Key**: Log in to New Relic and retrieve your [License Key](https://one.newrelic.com/).
2.  **Configure GitHub Secret**: Add a secret named `NEW_RELIC_LICENSE_KEY` in your GitHub Repository.
3.  **Update Task Definition**: The Terraform ECS module has been configured to accept this license key via the `new_relic_license_key` variable.
    *   **Action**: Set the environment variable `TF_VAR_new_relic_license_key` in your CI/CD pipeline or Terraform execution environment to the value of your license key. The Terraform code will automatically inject this into the container's `NEW_RELIC_LICENSE_KEY` environment variable.

### Metrics Collected

-   **Throughput**: Requests per minute (RPM).
-   **Response Time**: Average, p95, and p99 latency.
-   **Error Rate**: Percentage of failed requests.
-   **JVM Metrics**: Heap usage, garbage collection CPU time, thread counts.

### Implementation Details

**Dockerfile Integration**:
[docker/Dockerfile](../docker/Dockerfile)

Download Agent:
```dockerfile
# Download New Relic Java Agent
RUN curl -O https://download.newrelic.com/newrelic/java-agent/newrelic-agent/current/newrelic-java.zip \
    && unzip newrelic-java.zip \
    && rm newrelic-java.zip
```

Copy Agent:
```dockerfile
COPY --from=build /app/newrelic ./newrelic
```

Enable Agent:
```dockerfile
ENTRYPOINT ["java", "-javaagent:./newrelic/newrelic.jar", "-jar", "app.jar"]
```
*Note: The agent configuration (License Key, App Name) is **not** hardcoded here. The agent automatically reads the `NEW_RELIC_LICENSE_KEY` environment variable injected by Terraform at runtime.*

**Terraform Integration**:
[terraform/modules/ecs/main.tf](../terraform/modules/ecs/main.tf)

Log Configuration:
```hcl
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.log_group.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "ecs"
        }
      }
```

Environment Variable:
```hcl
      environment = [
        {
          name  = "NEW_RELIC_LICENSE_KEY"
          value = var.new_relic_license_key
        },
```

## 2. Infrastructure Monitoring (ECS)

The New Relic Infrastructure agent can be run as a sidecar container in the ECS Task Definition to monitor the underlying Fargate infrastructure.

**Setup Instructions**:
1.  **Modify Terraform**: Add a second container definition to `terraform/modules/ecs/main.tf` for the `newrelic/nri-ecs` image.
2.  **Configure**: Pass the `NRIA_LICENSE_KEY` and `NRIA_OVERRIDE_HOST_ROOT` environment variables.
3.  **Roles**: Ensure the ECS Task Execution Role has permissions to access the Docker socket (if applicable/allowed) or read metadata.

For this project, we are relying on:
*   **APM Agent**: For application-level metrics (Throughput, Latency, Errors).
*   **CloudWatch**: For container CPU/Memory and Logs.

### Alert Configuration

We recommend configuring the following alerts in the New Relic UI:

| Condition | Threshold | Criticality |
| :--- | :--- | :--- |
| **High CPU** | > 80% for 5 minutes | Warning |
| **High Memory** | > 80% heap usage for 5 minutes | Critical |
| **Error Rate** | > 5% for 5 minutes | Critical |

## 3. Logging

Logs are sent to **AWS CloudWatch Logs** via the `awslogs` driver configured in the ECS Task Definition.

-   **Log Group**: `/ecs/{environment}-app`
-   **Retention**: 30 days
-   **Viewing Logs**: Go to the CloudWatch Console -> Log groups -> Select the group for your environment.

## 4. Health Checks

-   **ALB Health Check**: The Load Balancer checks `HTTP:8080/health` every 30 seconds.
-   **Container Health Check**: The Docker container verifies its own health internally using `wget` to the same endpoint.
