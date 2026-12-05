variable "account_id" {
  description = "AWS account allowed to deploy and access the bootstrap"
  type        = string
}

variable "region" {
  description = "AWS Region for backend storage"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name"
  type        = string
}

variable "operator_role_arn" {
  description = "Exact IAM ARN of the existing authorized Identity Center or operator role, without wildcards"
  type        = string
  validation {
    condition     = can(regex("^arn:[^:]+:iam::${var.account_id}:role/[^*?]+$", var.operator_role_arn))
    error_message = "Use an exact IAM role ARN in account_id."
  }
}
