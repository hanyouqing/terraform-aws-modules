output "s3_bucket_name" {
  description = "Name of the S3 bucket for Terraform state"
  value       = local.bucket_id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket for Terraform state"
  value       = local.bucket_arn
}

output "dynamodb_table_name" {
  description = "Legacy lock table name, when enabled"
  value       = one(aws_dynamodb_table.terraform_state_lock[*].name)
}

output "dynamodb_table_arn" {
  description = "Legacy lock table ARN, when enabled"
  value       = one(aws_dynamodb_table.terraform_state_lock[*].arn)
}

output "backend_config" {
  description = "Backend configuration for the default state object"
  value = merge({
    bucket       = local.bucket_id
    key          = "terraform.tfstate"
    region       = var.region
    encrypt      = true
    use_lockfile = true
    }, var.kms_key_id == null ? {} : { kms_key_id = var.kms_key_id },
    var.enable_dynamodb_lock ? { dynamodb_table = aws_dynamodb_table.terraform_state_lock[0].name } : {}
  )
}

output "backend_access_policies" {
  description = "IAM policy JSON per named state key for short-lived backend roles"
  value       = local.backend_access_policies
}
