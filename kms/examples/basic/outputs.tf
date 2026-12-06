output "key_arns" {
  description = "IDs, names, or ARNs of the key arns created by this example."
  value       = module.kms.key_arns
}
