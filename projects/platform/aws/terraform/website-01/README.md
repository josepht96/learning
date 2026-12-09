# Website-01 Infrastructure

This Terraform configuration creates EC2 instances for the website-01 project using the VPC and networking infrastructure from the `core/` module.

## Architecture

- **Remote State**: Uses Terraform remote state to reference VPC and subnet data from the deployed `core/` infrastructure
- **EC2 Instances**: Creates EC2 instances in the public subnets from core infrastructure
- **SSH Access**: Configured with SSH key pair for secure access

## Prerequisites

1. The `core/` infrastructure must be deployed first
2. SSH key pair must be generated

## Setup Instructions

### 1. Generate SSH Key Pair

```bash
# Generate a new SSH key pair
ssh-keygen -t rsa -b 4096 -f ~/.ssh/website-01-key -C "website-01"

# Verify the keys were created
ls -la ~/.ssh/website-01-key*
```

### 2. Initialize Terraform

```bash
cd website-01

# Initialize with backend configuration
terraform init -backend-config=environments/prod/backend.hcl
```

### 3. Plan and Apply

```bash
# Load the prod environment variables and plan
terraform plan -var-file=environments/prod/terraform.tfvars

# Apply the configuration
terraform apply -var-file=environments/prod/terraform.tfvars
```

### 4. Get Outputs

After applying, retrieve the SSH command and other outputs:

```bash
terraform output

# Get just the SSH command
terraform output ssh_command
```

### 5. Connect to EC2 Instance

```bash
# Use the SSH command from outputs, or manually:
ssh -i ~/.ssh/website-01-key ec2-user@<PUBLIC_IP>
```

## Configuration

### Variables

Key variables in `environments/prod/terraform.tfvars`:

- `environment`: Environment name (prod)
- `project_name`: Project identifier (website-01)
- `core_state_bucket`: S3 bucket for core infrastructure state
- `core_state_key`: S3 key for core infrastructure state
- `ec2_instance_type`: EC2 instance type (default: t3.micro)
- `ec2_instance_count`: Number of instances (default: 1)
- `ssh_key_name`: Name of SSH key pair

### Remote State Configuration

The configuration uses `terraform_remote_state` to access outputs from the core infrastructure:

- `vpc_id`: VPC ID from core
- `public_subnet_ids`: Public subnet IDs from core

## Security

- EC2 instances are created with:
  - SSH access (port 22) - Consider restricting to specific IP ranges
  - HTTP access (port 80)
  - HTTPS access (port 443)
  - IMDSv2 required for instance metadata
  - Encrypted EBS volumes
  - IAM instance profile with SSM access

## Outputs

- `ec2_instance_ids`: List of EC2 instance IDs
- `ec2_public_ips`: List of public IP addresses
- `ec2_private_ips`: List of private IP addresses
- `security_group_id`: Security group ID
- `ssh_command`: Ready-to-use SSH command

## Cleanup

To destroy the infrastructure:

```bash
terraform destroy -var-file=environments/prod/terraform.tfvars
```

## Notes

- The EC2 module is sourced from `../core/modules/ec2`
- Instances use Amazon Linux 2023 AMI
- Root volume is 20GB GP3, encrypted
- Instances are distributed across available subnets
