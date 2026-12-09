output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "alb_dns_name" {
  description = "DNS name of the ALB. Point your DNS / access the services here, e.g. http://<alb_dns_name>/orders/actuator/health."
  value       = module.ecs_cluster.alb_dns_name
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster."
  value       = module.ecs_cluster.cluster_name
}

output "service_ecr_repository_urls" {
  description = "Map of service name -> ECR repository URL, for pushing images."
  value       = { for name, svc in module.services : name => svc.ecr_repository_url }
}

output "service_names" {
  description = "Names of all ECS services created."
  value       = [for name, svc in module.services : svc.service_name]
}

output "ec2_instance_id" {
  description = "ID of the standalone EC2 instance, or null if enable_ec2_instance = false."
  value       = module.ec2_instance.instance_id
}

output "ec2_instance_private_ip" {
  description = "Private IP of the standalone EC2 instance, or null if enable_ec2_instance = false."
  value       = module.ec2_instance.private_ip
}
