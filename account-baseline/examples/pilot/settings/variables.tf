variable "account_id" {
  description = "Expected account ID for the configured AWS provider"
  type        = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "Provide a 12-digit account ID."
  }
}

variable "account_alias" {
  description = "Globally unique IAM alias for this account"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.account_alias)) && !strcontains(var.account_alias, "--") && !can(regex("^[0-9]{12}$", var.account_alias))
    error_message = "Provide a valid IAM alias of 3 to 63 characters."
  }
}

variable "enable_taipei" {
  description = "Opt in to Asia Pacific (Taipei). Keep true once managed."
  type        = bool
  default     = false
}
