variable "service_name" {
  description = "Name of the service (used for ECR repo, task family, ECS service name, log group, etc.)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.service_name))
    error_message = "service_name must be lowercase alphanumeric with hyphens only."
  }
}

variable "cluster_id" {
  description = "ID (or ARN) of the ECS cluster this service runs on."
  type        = string
}

variable "cluster_name" {
  description = "Name of the ECS cluster (used for autoscaling resource_id)."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID the service's security group will be created in."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs the service's tasks will run in."
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) > 0
    error_message = "At least one private subnet is required."
  }
}

variable "alb_security_group_id" {
  description = "Security group ID of the ALB, used to scope ingress to the service."
  type        = string
}

variable "listener_arn" {
  description = "ARN of the ALB listener to attach this service's path-based routing rule to."
  type        = string
}

variable "path_pattern" {
  description = "ALB listener rule path pattern for this service, e.g. \"/orders/*\"."
  type        = string
}

variable "listener_rule_priority" {
  description = "Priority of the ALB listener rule. Must be unique per listener across all services."
  type        = number

  validation {
    condition     = var.listener_rule_priority >= 1 && var.listener_rule_priority <= 50000
    error_message = "listener_rule_priority must be between 1 and 50000."
  }
}

variable "container_port" {
  description = "Port the Spring Boot container listens on."
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "HTTP path used by the ALB target group health check (Spring Boot Actuator)."
  type        = string
  default     = "/actuator/health"
}

variable "cpu" {
  description = "Fargate task CPU units (e.g. 256, 512, 1024)."
  type        = number
  default     = 256
}

variable "memory" {
  description = "Fargate task memory in MiB (e.g. 512, 1024, 2048)."
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Desired number of running tasks."
  type        = number
  default     = 1

  validation {
    condition     = var.desired_count >= 0
    error_message = "desired_count must be >= 0."
  }
}

variable "image_tag" {
  description = "Tag of the container image to deploy from this service's ECR repo (e.g. \"latest\", a git SHA, or a semver tag)."
  type        = string
  default     = "latest"
}

variable "ecr_force_delete" {
  description = "Whether to allow deletion of the ECR repo even if it still contains images. Convenient for dev/test, dangerous for prod."
  type        = bool
  default     = false
}

variable "ecr_image_tag_mutability" {
  description = "Tag mutability setting for the ECR repo (MUTABLE or IMMUTABLE)."
  type        = string
  default     = "MUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.ecr_image_tag_mutability)
    error_message = "ecr_image_tag_mutability must be either MUTABLE or IMMUTABLE."
  }
}

variable "environment_variables" {
  description = "Map of environment variables to inject into the container (e.g. SPRING_PROFILES_ACTIVE)."
  type        = map(string)
  default     = {}
}

variable "log_retention_days" {
  description = "Number of days to retain CloudWatch logs for this service."
  type        = number
  default     = 30
}

variable "enable_autoscaling" {
  description = "Whether to create Application Auto Scaling resources for this service."
  type        = bool
  default     = true
}

variable "min_capacity" {
  description = "Minimum number of tasks when autoscaling is enabled."
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum number of tasks when autoscaling is enabled."
  type        = number
  default     = 4
}

variable "cpu_scaling_target_value" {
  description = "Target average CPU utilization (percent) for the autoscaling policy."
  type        = number
  default     = 70
}

variable "memory_scaling_target_value" {
  description = "Target average memory utilization (percent) for the autoscaling policy."
  type        = number
  default     = 75
}

variable "assign_public_ip" {
  description = "Whether tasks get a public IP. Should be false when running in private subnets with NAT egress."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
