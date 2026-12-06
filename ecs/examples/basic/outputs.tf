output "cluster_arn" {
  description = "ARN of the ECS cluster."
  value       = module.ecs.cluster_arn
}
output "log_group" {
  description = "Name of the CloudWatch log group."
  value       = module.ecs.cloudwatch_log_group_name
}
