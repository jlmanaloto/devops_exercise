# DevOps Exercise

This repository contains the Infrastructure as Code (Terraform), Docker containerization, and CI/CD pipelines (GitHub Actions) for a Java Spring Boot application deployed on AWS ECS Fargate.

## Architecture Overview

### Infrastructure Components
The infrastructure is built on AWS using Terraform and follows a modular design:
-   **VPC**: Custom VPC with public and private subnets across 2 Availability Zones.
-   **ECR**: Elastic Container Registry for storing Docker images.
-   **ALB**: Application Load Balancer in public subnets to handle incoming traffic.
-   **ECS Fargate**: Serverless container orchestration running the Java application in private subnets.
-   **CloudWatch**: Centralized logging for application and infrastructure logs.



### Networking Flow
1.  **Internet**: User sends a request.
2.  **ALB**: Traffic hits the Application Load Balancer (Public Subnet).
3.  **Target Group**: ALB forwards traffic to the Target Group on port `8080`.
4.  **ECS Task**: Request reaches the Java Container running on Fargate (Private Subnet).
    *   *Note*: The container has no public IP and allows traffic **only** from the ALB Security Group.

### CI/CD Flow
1.  **Code Push**: Developer pushes code to `main`.
2.  **GitHub Actions**: Workflow `deploy.yml` triggers.
    *   **Build**: Runs unit tests (`mvn package`).
    *   **Push**: Builds Docker image tag `sha` and pushes to ECR.
    *   **Deploy Dev**: Updates ECS Service in Dev environment.
    *   **Deploy Staging**: Updates ECS Service in Staging environment.
    *   **Deploy Prod**: Waits for **Manual Approval**, then updates Prod environment.

---

## Prerequisites

Before running this project, ensure you have the following installed:
*   [Terraform](https://developer.hashicorp.com/terraform/downloads)
*   [Docker](https://www.docker.com/)
*   [AWS CLI](https://aws.amazon.com/cli/)
*   [Java 17 / Maven](https://maven.apache.org/) (for local dev)

---

## Deployment Guide

### 1. Terraform Infrastructure

Initialize and apply the Terraform configuration to provision AWS resources.

```bash
cd terraform

# Initialize Terraform
terraform init

# Plan and Apply (Dev Environment)
terraform plan -var-file="environments/dev.tfvars"
terraform apply -var-file="environments/dev.tfvars"
```

**Required Credentials**:
Ensure your terminal has AWS credentials configured:
```bash
export AWS_ACCESS_KEY_ID="access-key-id"
export AWS_SECRET_ACCESS_KEY="secret-access-key"
export AWS_DEFAULT_REGION="us-east-1"
```

**New Relic Configuration**:
To enable monitoring, provide your New Relic License Key:
```bash
export TF_VAR_new_relic_license_key="your-license-key"

terraform apply -var-file="environments/dev.tfvars"
```

### 2. GitHub Configuration

1.  **Secrets**: Configure the required secrets in your repository. See [docs/secrets.md](docs/secrets.md) for the full list.
2.  **Environments**: Go to **Settings -> Environments**, create `production`, and add "Required Reviewers" for manual approval.

### 3. Application Deployment

Push a commit to the `main` branch to trigger the CI/CD pipeline.
-   Monitor the "Actions" tab in GitHub.
-   Approve the deployment to Production when prompted.

---

## Local Development

You can run the application locally using Docker.

```bash
# Build
docker build -f docker/Dockerfile -t java-app .

# Run
docker run -p 8080:8080 java-app
```
Access the health check at: `http://localhost:8080/health`

---

## Documentation

*   [**Docker & Build Details**](docs/docker.md)
*   [**Secrets & CI/CD Config**](docs/secrets.md)
*   [**Monitoring & Alerts**](docs/monitoring.md)

---

## Troubleshooting

**1. Terraform Error: "No credential providers detected"**
*   **Fix**: Run `aws configure` or set `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` environment variables.

**2. ECS Task Stopped (Exit Code 1)**
*   **Fix**: Check CloudWatch Logs (`/ecs/dev-app`). It usually means the Java app failed to start (e.g., missing New Relic key or invalid config).

**3. CI/CD Fails on "Deploy Amazon ECS task definition"**
*   **Fix**: Ensure the ECS Service and Cluster names in your GitHub Secrets exactly match the Terraform outputs.

**4. New Relic Data Missing**
*   **Fix**: Verify that the `NEW_RELIC_LICENSE_KEY` environment variable is present in the ECS Task Definition in the AWS Console. If missing, re-run Terraform with `TF_VAR_new_relic_license_key` set.
