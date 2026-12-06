output "endpoint" {
  description = "Connection endpoint of the database."
  value       = module.rds.db_instance_endpoint
}
