output "instance_id" {
  description = "ID of the EC2 instance, or null if create = false."
  value       = try(aws_instance.this[0].id, null)
}

output "private_ip" {
  description = "Private IP of the instance, or null if create = false."
  value       = try(aws_instance.this[0].private_ip, null)
}

output "public_ip" {
  description = "Public IP of the instance, or null if not assigned / create = false."
  value       = try(aws_instance.this[0].public_ip, null)
}

output "security_group_id" {
  description = "ID of the instance's security group, or null if create = false."
  value       = try(aws_security_group.this[0].id, null)
}

output "iam_role_name" {
  description = "Name of the default IAM role created for the instance, or null if an external profile was supplied or create = false."
  value       = try(aws_iam_role.this[0].name, null)
}
