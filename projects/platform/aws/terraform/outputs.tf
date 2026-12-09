output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "ecs_cluster_id" {
  description = "ECS cluster ID"
  value       = aws_ecs_cluster.main.id
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_arn" {
  description = "ECS cluster ARN"
  value       = aws_ecs_cluster.main.arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.main.zone_id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.main.arn
}

output "web_service_name" {
  description = "Name of the web ECS service"
  value       = aws_ecs_service.web_service.name
}

output "api_service_name" {
  description = "Name of the API ECS service"
  value       = aws_ecs_service.api_service.name
}

output "worker_service_name" {
  description = "Name of the worker ECS service"
  value       = aws_ecs_service.worker_service.name
}

output "ec2_instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.bastion.id
}

output "ec2_private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = aws_instance.bastion.private_ip
}

output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance (if EIP is enabled)"
  value       = var.enable_ec2_eip ? aws_eip.bastion[0].public_ip : null
}

output "cloudwatch_log_group" {
  description = "CloudWatch log group for ECS"
  value       = aws_cloudwatch_log_group.ecs.name
}

output "nat_gateway_ip" {
  description = "Elastic IP of NAT Gateway"
  value       = aws_eip.nat.public_ip
}

output "web_service_url" {
  description = "URL to access the web service"
  value       = "http://${aws_lb.main.dns_name}"
}

output "api_service_url" {
  description = "URL to access the API service"
  value       = "http://${aws_lb.main.dns_name}/api/"
}
