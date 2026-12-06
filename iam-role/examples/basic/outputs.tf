output "role_arns" {
  description = "IDs, names, or ARNs of the role arns created by this example."
  value       = module.iam_role.role_arns
}
