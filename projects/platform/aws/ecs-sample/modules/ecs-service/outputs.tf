output "service_name" {
  description = "Name of the ECS service."
  value       = aws_ecs_service.this.name
}

output "service_arn" {
  description = "ARN of the ECS service."
  value       = aws_ecs_service.this.id
}

output "ecr_repository_url" {
  description = "URL of the ECR repository created for this service."
  value       = aws_ecr_repository.this.repository_url
}

output "ecr_repository_name" {
  description = "Name of the ECR repository created for this service."
  value       = aws_ecr_repository.this.name
}

output "target_group_arn" {
  description = "ARN of the ALB target group for this service."
  value       = aws_lb_target_group.this.arn
}

output "task_definition_arn" {
  description = "ARN of the ECS task definition."
  value       = aws_ecs_task_definition.this.arn
}

output "task_execution_role_arn" {
  description = "ARN of the task execution role."
  value       = aws_iam_role.execution.arn
}

output "task_role_arn" {
  description = "ARN of the task role. Attach additional IAM policies to aws_iam_role.task if the application needs AWS API access."
  value       = aws_iam_role.task.arn
}

output "task_role_name" {
  description = "Name of the task role, useful for attaching additional policies from the caller."
  value       = aws_iam_role.task.name
}

output "security_group_id" {
  description = "ID of the security group attached to this service's tasks."
  value       = aws_security_group.service.id
}

output "log_group_name" {
  description = "Name of the CloudWatch log group for this service."
  value       = aws_cloudwatch_log_group.this.name
}
