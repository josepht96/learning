variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (dev, preprod, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "preprod", "prod"], var.environment)
    error_message = "Environment must be dev, preprod, or prod."
  }
}

variable "project_name" {
  description = "Project name for resource naming and tagging"
  type        = string
  default     = "website-01"
}

variable "owner" {
  description = "Owner of the resources"
  type        = string
  default     = "devops-team"
}

# Core Infrastructure Remote State
variable "core_state_bucket" {
  description = "S3 bucket name for core infrastructure remote state"
  type        = string
  default     = "terraform-state-000001"
}

variable "core_state_key" {
  description = "S3 key for core infrastructure remote state"
  type        = string
  default     = "prod/terraform.tfstate"
}

variable "core_state_region" {
  description = "AWS region for core infrastructure remote state"
  type        = string
  default     = "us-east-1"
}

# EC2 Variables
variable "ec2_instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ec2_instance_count" {
  description = "Number of EC2 instances"
  type        = number
  default     = 1
}

variable "ssh_key_name" {
  description = "Name of the SSH key pair to use for EC2 instances"
  type        = string
  default     = "website-01-key"
}

# Security Group Variables
variable "enable_ssh" {
  description = "Enable SSH access (port 22)"
  type        = bool
  default     = true
}

variable "ssh_allowed_ip" {
  description = "IP address allowed for SSH access"
  type        = string
  default     = "0.0.0.0/0"
}

variable "enable_http" {
  description = "Enable HTTP access (port 80)"
  type        = bool
  default     = false
}

variable "enable_https" {
  description = "Enable HTTPS access (port 443)"
  type        = bool
  default     = false
}