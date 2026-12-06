output "secret_arns" {
  description = "IDs, names, or ARNs of the secret arns created by this example."
  value       = module.secrets.secret_arns
}
