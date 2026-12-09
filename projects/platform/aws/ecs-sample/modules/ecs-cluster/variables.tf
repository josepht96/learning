variable "name" {
  description = "Name prefix applied to the cluster, ALB, and related resources."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID the cluster and ALB will live in."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs the ALB will be deployed into. Must have at least 2 for ALB to be valid."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "At least 2 public subnets are required for an Application Load Balancer."
  }
}

variable "enable_container_insights" {
  description = "Whether to enable CloudWatch Container Insights for the cluster."
  type        = bool
  default     = true
}

variable "alb_internal" {
  description = "Whether the ALB is internal (true) or internet-facing (false)."
  type        = bool
  default     = false
}

variable "alb_deletion_protection" {
  description = "Whether to enable deletion protection on the ALB. Recommended true for anything beyond dev."
  type        = bool
  default     = false
}

variable "allowed_ingress_cidrs" {
  description = "CIDR blocks allowed to reach the ALB listener(s)."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "certificate_arn" {
  description = "ACM certificate ARN for the HTTPS listener. If null, only an HTTP listener is created (and HTTP will serve traffic directly instead of redirecting)."
  type        = string
  default     = null
}

variable "ssl_policy" {
  description = "SSL policy for the HTTPS listener. Only used when certificate_arn is set."
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
