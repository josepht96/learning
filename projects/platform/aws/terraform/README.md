# Production-like AWS Infrastructure with Terraform

This Terraform configuration creates a production-like AWS infrastructure with an ECS cluster running multiple services and an EC2 instance, all within a properly configured VPC.

## Architecture Overview

### Components

1. **VPC with Public and Private Subnets**
   - VPC with customizable CIDR block
   - Public subnets for load balancers
   - Private subnets for ECS tasks and EC2
   - NAT Gateway for private subnet internet access
   - Internet Gateway for public subnet access

2. **ECS Cluster with Multiple Services**
   - Web Service (Nginx) - exposed via ALB on port 80
   - API Service (HTTP) - exposed via ALB on `/api/*` path
   - Worker Service (Busybox) - background processing, no load balancer
   - All services run on Fargate
   - Auto-scaling configured for web and API services
   - Container Insights enabled for monitoring

3. **Application Load Balancer**
   - Public-facing ALB
   - Routes to web service (default)
   - Routes to API service (path-based routing for `/api/*`)
   - Health checks configured

4. **EC2 Instance**
   - Amazon Linux 2023
   - Located in private subnet
   - Accessible via AWS Systems Manager Session Manager
   - Pre-configured with Docker, AWS CLI, and ECS CLI
   - Can communicate with ECS tasks

5. **Security Groups**
   - ALB: Accepts HTTP/HTTPS from internet
   - ECS Tasks: Accept traffic from ALB and EC2
   - EC2: SSH access (configurable), can access ECS tasks

6. **IAM Roles**
   - ECS Task Execution Role: Pull images, write logs
   - ECS Task Role: Application permissions (S3, etc.)
   - EC2 Role: SSM access for Session Manager

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.5.0 installed
- Appropriate AWS permissions to create VPC, ECS, EC2, IAM resources

## Usage

### 1. Configure Variables

Copy the example tfvars file and customize:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and update:
- `aws_region`: Your preferred AWS region
- `allowed_ssh_cidr`: Your IP address for SSH access
- Other variables as needed

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review the Plan

```bash
terraform plan
```

### 4. Apply Configuration

```bash
terraform apply
```

### 5. Access Your Infrastructure

After deployment, Terraform will output important information:

```bash
terraform output
```

Key outputs:
- `alb_dns_name`: Load balancer URL to access services
- `web_service_url`: Direct URL for web service
- `api_service_url`: Direct URL for API service
- `ec2_instance_id`: EC2 instance ID
- `ec2_private_ip`: EC2 private IP address

### 6. Connect to EC2 Instance

Using AWS Systems Manager Session Manager (recommended):

```bash
aws ssm start-session --target $(terraform output -raw ec2_instance_id)
```

### 7. Testing ECS Services

Web service:
```bash
curl $(terraform output -raw web_service_url)
```

API service:
```bash
curl $(terraform output -raw api_service_url)health
```

## Customization

### Modify Container Images

Edit the task definitions in `ecs.tf` to use your own Docker images:

```hcl
container_definitions = jsonencode([
  {
    name  = "web"
    image = "your-registry/your-image:tag"
    # ... rest of configuration
  }
])
```

### Adjust Service Counts

Modify in `terraform.tfvars`:
```hcl
web_service_count = 3
api_service_count = 2
worker_service_count = 1
```

### Change Instance Types

For ECS tasks, edit `ecs.tf`:
```hcl
cpu    = "512"  # 0.5 vCPU
memory = "1024" # 1 GB
```

For EC2, modify in `terraform.tfvars`:
```hcl
ec2_instance_type = "t3.large"
```

## Cost Optimization

- Use Fargate Spot for non-critical workloads
- Adjust auto-scaling min/max values
- Use smaller instance types for development
- Set `enable_ec2_eip = false` if static IP not needed
- Adjust `log_retention_days` based on requirements

## Security Best Practices

1. **Update SSH Access**: Change `allowed_ssh_cidr` to your specific IP
2. **Enable HTTPS**: Add SSL certificate to ALB listener
3. **State Management**: Enable S3 backend in `provider.tf` for production
4. **Secrets**: Use AWS Secrets Manager for sensitive data
5. **Network ACLs**: Add additional network ACLs if needed
6. **IMDSv2**: Already enforced on EC2 instances

## Monitoring

- **CloudWatch Logs**: All ECS tasks log to CloudWatch
- **Container Insights**: Enabled on ECS cluster
- **EC2 Monitoring**: Detailed monitoring enabled

View logs:
```bash
aws logs tail /ecs/production-app --follow
```

## Clean Up

To destroy all resources:

```bash
terraform destroy
```

## Troubleshooting

### ECS Tasks Not Starting

1. Check CloudWatch logs:
   ```bash
   aws logs tail $(terraform output -raw cloudwatch_log_group) --follow
   ```

2. Verify security groups allow required traffic
3. Check NAT Gateway is functioning for image pulls

### Cannot Access Load Balancer

1. Verify security group allows inbound traffic
2. Check target group health status
3. Ensure tasks are running in private subnets

### EC2 Connection Issues

1. Use Session Manager instead of SSH
2. Verify IAM role has SSM permissions
3. Check security group rules

## File Structure

```
.
├── provider.tf           # Terraform and provider configuration
├── variables.tf          # Variable definitions
├── outputs.tf            # Output definitions
├── vpc.tf               # VPC and networking resources
├── security_groups.tf   # Security group definitions
├── iam.tf               # IAM roles and policies
├── ecs.tf               # ECS cluster and task definitions
├── ecs_services.tf      # ECS services and auto-scaling
├── ec2.tf               # EC2 instance configuration
├── terraform.tfvars     # Your variable values (git-ignored)
└── README.md            # This file
```

## Production Checklist

Before using in production:

- [ ] Configure S3 backend for state management
- [ ] Enable state locking with DynamoDB
- [ ] Add SSL certificate to load balancer
- [ ] Configure proper DNS with Route 53
- [ ] Set up CloudWatch alarms
- [ ] Configure backup strategy
- [ ] Review and tighten security groups
- [ ] Enable AWS Config for compliance
- [ ] Set up VPC Flow Logs
- [ ] Configure proper tagging strategy
- [ ] Review IAM permissions (principle of least privilege)
- [ ] Enable AWS WAF on load balancer
- [ ] Set up proper CI/CD pipeline

## Additional Resources

- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS VPC Best Practices](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-best-practices.html)
