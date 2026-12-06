output "log_group_names" {
  description = "IDs, names, or ARNs of the log group names created by this example."
  value       = module.cloudwatch.log_group_names
}
