variable "management_account_id" {
  description = "ID of the AWS Organizations management account"
  type        = string
}

variable "management_account_alias" {
  description = "Globally unique alias for the management account"
  type        = string
}

variable "management_enable_taipei" {
  description = "Opt in to Taipei in the management account"
  type        = bool
  default     = false
}

variable "manage_organization" {
  description = "Create an organization or import its management resource"
  type        = bool
  default     = false
}

variable "management_operator_source_role_arn" {
  description = "IAM ARN of an existing authorized short-lived role in management"
  type        = string
  validation {
    condition     = can(regex("^arn:[^:]+:iam::${var.management_account_id}:role/[^*?]+$", var.management_operator_source_role_arn))
    error_message = "Use an exact source role ARN in the management account."
  }
}

variable "management_operator_policy_arns" {
  description = "Reviewed least-privilege grants for the management operator"
  type        = list(string)
  default     = []
}

variable "member_emails" {
  description = "Explicit member email inventory. Begin with one app-stg entry."
  type        = map(string)
  default     = {}
}
