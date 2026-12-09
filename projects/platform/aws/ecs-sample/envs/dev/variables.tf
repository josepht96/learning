# ---------------------------------------------------------------------------
# General
# ---------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "name_prefix" {
  description = "Prefix applied to all resource names (e.g. \"acme-dev\")."
  type        = string
  default     = "acme-dev"
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default = {
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

# ---------------------------------------------------------------------------
# VPC
# ---------------------------------------------------------------------------

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Availability zones to spread subnets across."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (ALB, NAT)."
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets (ECS tasks, EC2 instance)."
  type        = list(string)
  default     = ["10.0.100.0/24", "10.0.101.0/24"]
}

variable "create_nat_gateway" {
  description = "Whether to create NAT Gateway(s) for private subnet egress. Disable to save cost in throwaway dev environments (ECS tasks will then have no internet/ECR access unless using VPC endpoints)."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use a single shared NAT Gateway instead of one per AZ. Cheaper, less resilient."
  type        = bool
  default     = true
}

# ---------------------------------------------------------------------------
# ECS cluster / ALB
# ---------------------------------------------------------------------------

variable "enable_container_insights" {
  description = "Whether to enable CloudWatch Container Insights on the ECS cluster."
  type        = bool
  default     = true
}

variable "alb_certificate_arn" {
  description = "ACM certificate ARN for HTTPS on the ALB. Leave null to serve plain HTTP only (fine for dev)."
  type        = string
  default     = null
}

variable "alb_allowed_ingress_cidrs" {
  description = "CIDR blocks allowed to reach the ALB."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# ---------------------------------------------------------------------------
# Spring Boot services (uniform defaults applied to all 5 services below;
# edit local.services in main.tf directly for per-service overrides).
# ---------------------------------------------------------------------------

variable "service_cpu" {
  description = "Fargate CPU units applied to each of the 5 services by default."
  type        = number
  default     = 256
}

variable "service_memory" {
  description = "Fargate memory (MiB) applied to each of the 5 services by default."
  type        = number
  default     = 512
}

variable "service_desired_count" {
  description = "Desired task count applied to each of the 5 services by default."
  type        = number
  default     = 1
}

variable "enable_service_autoscaling" {
  description = "Whether to enable autoscaling on each of the 5 services by default."
  type        = bool
  default     = true
}

variable "service_min_capacity" {
  description = "Minimum task count when autoscaling is enabled."
  type        = number
  default     = 1
}

variable "service_max_capacity" {
  description = "Maximum task count when autoscaling is enabled."
  type        = number
  default     = 4
}

# ---------------------------------------------------------------------------
# Standalone EC2 instance
# ---------------------------------------------------------------------------

variable "enable_ec2_instance" {
  description = "Whether to create the standalone EC2 instance alongside the ECS cluster."
  type        = bool
  default     = true
}

variable "ec2_ami_id" {
  description = "AMI ID for the standalone EC2 instance. Required when enable_ec2_instance = true. Look up the latest Amazon Linux 2023 AMI for your region, e.g. via `aws ssm get-parameter --name /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 --query Parameter.Value --output text`."
  type        = string
  default     = null
}

variable "ec2_instance_type" {
  description = "Instance type for the standalone EC2 instance."
  type        = string
  default     = "t3.micro"
}
