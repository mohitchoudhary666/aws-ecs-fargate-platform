output "application_url" {
  description = "Public HTTP URL for the sample service. Add HTTPS before production use."
  value       = "http://${aws_lb.app.dns_name}"
}

output "ecr_repository_name" {
  description = "ECR repository name used by the manual deploy workflow."
  value       = aws_ecr_repository.app.name
}

output "ecr_repository_url" {
  description = "ECR repository URL."
  value       = aws_ecr_repository.app.repository_url
}

output "ecs_cluster_name" {
  description = "ECS cluster name used by the deployment workflow."
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "ECS service name used by the deployment workflow."
  value       = aws_ecs_service.app.name
}

output "task_definition_family" {
  description = "Task definition family used by the deployment workflow."
  value       = aws_ecs_task_definition.app.family
}
