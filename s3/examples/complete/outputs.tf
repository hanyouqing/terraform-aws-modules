output "bucket_arns" {
  description = "IDs, names, or ARNs of the bucket arns created by this example."
  value       = module.s3.bucket_arns
}
