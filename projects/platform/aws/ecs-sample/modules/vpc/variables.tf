variable "name" {
  description = "Name prefix applied to all resources created by this module."
  type        = string
}

variable "cidr_block" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "cidr_block must be a valid IPv4 CIDR block."
  }
}

variable "azs" {
  description = "List of availability zones to spread subnets across. Must have at least as many entries as the longest of public_subnet_cidrs / private_subnet_cidrs."
  type        = list(string)

  validation {
    condition     = length(var.azs) > 0
    error_message = "At least one availability zone must be provided."
  }
}

variable "enable_dns_support" {
  description = "Whether to enable DNS support in the VPC."
  type        = bool
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Whether to enable DNS hostnames in the VPC."
  type        = bool
  default     = true
}

variable "create_public_subnets" {
  description = "Whether to create public subnets."
  type        = bool
  default     = true
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets. Ignored if create_public_subnets is false. Length must match azs when enabled."
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "create_private_subnets" {
  description = "Whether to create private subnets."
  type        = bool
  default     = true
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets. Ignored if create_private_subnets is false. Length must match azs when enabled."
  type        = list(string)
  default     = ["10.0.100.0/24", "10.0.101.0/24"]
}

variable "create_igw" {
  description = "Whether to create an Internet Gateway. Required for public subnets to have internet access. Automatically disabled if create_public_subnets is false."
  type        = bool
  default     = true
}

variable "create_nat_gateway" {
  description = "Whether to create NAT Gateway(s) for private subnet egress. Requires create_public_subnets and create_igw to be true."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "If true, create a single NAT Gateway shared by all private subnets (cheaper). If false, create one NAT Gateway per AZ (more resilient)."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
