variable "region" {
  description = "Home Region of the existing IAM Identity Center instance"
  type        = string
}

variable "admin_account_id" {
  description = "Delegated administrator account ID"
  type        = string
}

variable "instance_arn" {
  description = "Organization IAM Identity Center instance ARN"
  type        = string
}

variable "identity_store_id" {
  description = "Identity Store ID"
  type        = string
}

variable "stg_readers_group_id" {
  description = "Synced STG readers group ID"
  type        = string
}

variable "stg_account_id" {
  description = "STG pilot account ID"
  type        = string
}
