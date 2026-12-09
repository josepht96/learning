# Outputs

# EC2 Outputs
output "ec2_instance_ids" {
  description = "IDs of EC2 instances"
  value       = module.ec2.instance_ids
}

output "ec2_public_ips" {
  description = "Public IPs of EC2 instances"
  value       = module.ec2.public_ips
}

output "ec2_private_ips" {
  description = "Private IPs of EC2 instances"
  value       = module.ec2.private_ips
}

output "security_group_id" {
  description = "ID of the EC2 security group"
  value       = module.ec2.security_group_id
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = length(module.ec2.public_ips) > 0 ? "ssh -i ~/.ssh/${var.ssh_key_name} ec2-user@${module.ec2.public_ips[0]}" : "No instances available"
}
