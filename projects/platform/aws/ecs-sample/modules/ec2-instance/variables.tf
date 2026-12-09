variable "create" {
  description = "Whether to create the instance and its supporting resources at all. Set to false to fully disable this module's output."
  type        = bool
  default     = true
}

variable "name" {
  description = "Name of the instance."
  type        = string
}

variable "ami_id" {
  description = "AMI ID to launch. Required when create = true. Pass a valid AMI (e.g. latest Amazon Linux 2023) via data source or variable from the caller."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "vpc_id" {
  description = "VPC ID the instance's security group will be created in."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID to launch the instance into."
  type        = string
}

variable "associate_public_ip" {
  description = "Whether to associate a public IP with the instance. Only relevant if subnet_id is a public subnet."
  type        = bool
  default     = false
}

variable "key_name" {
  description = "EC2 key pair name for SSH access. Leave null to disable key-based SSH access (e.g. if using SSM Session Manager instead)."
  type        = string
  default     = null
}

variable "root_volume_size" {
  description = "Size of the root EBS volume in GiB."
  type        = number
  default     = 30
}

variable "root_volume_type" {
  description = "Type of the root EBS volume."
  type        = string
  default     = "gp3"
}

variable "enable_detailed_monitoring" {
  description = "Whether to enable detailed (1-minute) CloudWatch monitoring."
  type        = bool
  default     = false
}

variable "user_data" {
  description = "User data script to run on boot. If null, a minimal example script (installs Docker + SSM agent) is used."
  type        = string
  default     = null
}

variable "ingress_rules" {
  description = "List of ingress rules to allow on the instance's security group."
  type = list(object({
    description = string
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = []
}

variable "iam_instance_profile_name" {
  description = "Name of an existing IAM instance profile to attach. If null, a minimal default profile (SSM-managed) is created."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
