output "alarm_arns" {
  description = "IDs, names, or ARNs of the alarm arns created by this example."
  value       = module.cloudwatch.alarm_arns
}
