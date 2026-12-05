output "permission_set_arns" {
  description = "Permission set ARNs by logical key"
  value       = { for key, entry in aws_ssoadmin_permission_set.this : key => entry.arn }
}

output "group_ids" {
  description = "Local or synchronized Identity Store group IDs by key"
  value       = local.group_ids
}
