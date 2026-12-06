output "key_ids" {
  description = "IDs, names, or ARNs of the key ids created by this example."
  value       = module.kms.key_ids
}
