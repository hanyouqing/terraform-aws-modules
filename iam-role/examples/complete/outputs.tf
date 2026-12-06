output "instance_profile_arns" {
  description = "IDs, names, or ARNs of the instance profile arns created by this example."
  value       = module.iam_role.instance_profile_arns
}
