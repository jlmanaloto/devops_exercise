# GitHub Secrets Configuration

To run the CI/CD pipeline, the following secrets must be configured in the GitHub repository (Settings -> Secrets and variables -> Actions).

## Required Secrets

| Secret Name | Description | Example |
| :--- | :--- | :--- |
| `AWS_ACCESS_KEY_ID` | AWS Access Key ID for the deployment user. | `awsaccesskeyid` |
| `AWS_SECRET_ACCESS_KEY` | AWS Secret Access Key for the deployment user. | `awssecretaccesskey` |
| `AWS_REGION` | AWS Region where resources are deployed. | `us-east-1` |
| `ECR_REPOSITORY` | Name of the ECR repository (output from Terraform). | `dev-app-repo` |
| `ECS_CLUSTER_DEV` | Name of the ECS Cluster for Dev (output from Terraform). | `dev-cluster` |
| `ECS_SERVICE_DEV` | Name of the ECS Service for Dev (output from Terraform). | `dev-service` |
| `ECS_CLUSTER_STAGING` | Name of the ECS Cluster for Staging. | `staging-cluster` |
| `ECS_SERVICE_STAGING` | Name of the ECS Service for Staging. | `staging-service` |
| `ECS_CLUSTER_PROD` | Name of the ECS Cluster for Prod. | `prod-cluster` |
| `ECS_SERVICE_PROD` | Name of the ECS Service for Prod. | `prod-service` |
| `NEW_RELIC_LICENSE_KEY` | License Key for New Relic APM. | `123...` |

## Environments

The workflow uses GitHub Environments for manual approvals.

1.  Go to **Settings** -> **Environments**.
2.  Create an environment named `production`.
3.  Add **Deployment protection rules** -> **Required reviewers**.
4.  Select the user(s) who must approve production deployments.
