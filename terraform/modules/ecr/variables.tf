variable "repo_name" {
  description = "The name of the ECR repository"
  type        = string
}

variable "environment" {
  description = "The environment (dev, staging, prod)"
  type        = string
}
