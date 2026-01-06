variable "environment" {
  description = "The environment (e.g. dev, staging, prod)"
  type        = string
}

variable "aws_region" {
  description = "The AWS region to deploy to"
  type        = string
}

variable "vpc_id" {
  description = "The VPC ID"
  type        = string
}

variable "private_subnets" {
  description = "List of private subnet IDs"
  type        = list(string)
}

variable "target_group_arn" {
  description = "The ARN of the ALB target group"
  type        = string
}

variable "alb_security_group_id" {
  description = "The security group ID of the ALB"
  type        = string
}

variable "container_image" {
  description = "Docker image to run in the ECS task"
  type        = string
  default     = "nginxdemos/hello"
}

variable "new_relic_license_key" {
  description = "License key for New Relic APM"
  type        = string
  default     = "" # Optional default to allow plan without error if not provided immediately
}
