output "repository_arns" {
  description = "IDs, names, or ARNs of the repository arns created by this example."
  value       = module.ecr.repository_arns
}
