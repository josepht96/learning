variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "production-app"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, production)"
  type        = string
  default     = "production"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "allowed_ssh_cidr" {
  description = "CIDR blocks allowed to SSH to EC2 instances"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Update this to your IP for security
}

# ECS Service Configuration
variable "web_service_count" {
  description = "Desired count of web service tasks"
  type        = number
  default     = 2
}

variable "web_service_min_count" {
  description = "Minimum count of web service tasks"
  type        = number
  default     = 2
}

variable "web_service_max_count" {
  description = "Maximum count of web service tasks"
  type        = number
  default     = 6
}

variable "api_service_count" {
  description = "Desired count of API service tasks"
  type        = number
  default     = 2
}

variable "api_service_min_count" {
  description = "Minimum count of API service tasks"
  type        = number
  default     = 2
}

variable "api_service_max_count" {
  description = "Maximum count of API service tasks"
  type        = number
  default     = 6
}

variable "worker_service_count" {
  description = "Desired count of worker service tasks"
  type        = number
  default     = 1
}

# EC2 Configuration
variable "ec2_instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.medium"
}

variable "ec2_volume_size" {
  description = "EC2 root volume size in GB"
  type        = number
  default     = 30
}

variable "enable_ec2_eip" {
  description = "Enable Elastic IP for EC2 instance"
  type        = bool
  default     = false
}

# Logging Configuration
variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}
