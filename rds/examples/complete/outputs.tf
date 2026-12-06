output "endpoint" {
  description = "Connection endpoint of the database."
  value       = module.rds.db_instance_endpoint
}
output "secret_arn" {
  description = "ARN of the database credentials secret."
  value       = module.rds.master_user_secret_arn
}
