# Main Terraform configuration for website-01

locals {
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
    Owner       = var.owner
  }

  name_prefix = "${var.project_name}-${var.environment}"
}

# Get core infrastructure outputs from remote state
data "terraform_remote_state" "core" {
  backend = "s3"

  config = {
    bucket = var.core_state_bucket
    key    = var.core_state_key
    region = var.core_state_region
  }
}

# Create SSH key pair resource
# Note: You need to create the public key first using:
# ssh-keygen -t rsa -b 4096 -f ~/.ssh/website-01-key -C "website-01"
resource "aws_key_pair" "website" {
  key_name   = var.ssh_key_name
  public_key = file("~/.ssh/${var.ssh_key_name}.pub")

  tags = merge(
    local.common_tags,
    {
      Name = var.ssh_key_name
    }
  )
}

# EC2 Module
module "ec2" {
  source = "../core/modules/ec2"

  environment      = var.environment
  instance_type    = var.ec2_instance_type
  instance_count   = var.ec2_instance_count
  vpc_id           = data.terraform_remote_state.core.outputs.vpc_id
  subnet_ids       = data.terraform_remote_state.core.outputs.public_subnet_ids
  name_prefix      = local.name_prefix
  key_name         = aws_key_pair.website.key_name

  # Security Group Configuration
  enable_ssh       = var.enable_ssh
  ssh_cidr_blocks  = var.enable_ssh ? ["${var.ssh_allowed_ip}/32"] : []
  enable_http      = var.enable_http
  http_cidr_blocks = var.enable_http ? ["0.0.0.0/0"] : []
  enable_https     = var.enable_https
  https_cidr_blocks = var.enable_https ? ["0.0.0.0/0"] : []

  tags = local.common_tags
}
