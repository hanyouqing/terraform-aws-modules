variable "project" {
  description = "Project name used in default tags"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, test, stg, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "test", "stg", "prod"], var.environment)
    error_message = "Environment must be one of: dev, test, stg, prod."
  }
}

variable "tags" {
  description = "Additional tags merged into all resources"
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Map of Secrets Manager secrets. Prefer generating values outside Terraform when possible."
  type = map(object({
    name                    = optional(string, null)
    description             = optional(string, "")
    kms_key_id              = optional(string, null)
    recovery_window_in_days = optional(number, 30)
    secret_value_version    = optional(number, null)
    secret_string           = optional(string, null)
    secret_key_value        = optional(map(string), null)
    tags                    = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([for secret in values(var.secrets) : secret.secret_value_version == null ? true : (
      secret.secret_value_version >= 1 &&
      floor(secret.secret_value_version) == secret.secret_value_version &&
      secret.secret_string == null && secret.secret_key_value == null
    )])
    error_message = "A write-only secret version must be a positive whole number and cannot be combined with a legacy value."
  }
}

variable "secret_values" {
  description = "Write-only payloads by secret key. Set via a secure ephemeral input and increment secret_value_version for rotation."
  type        = map(string)
  sensitive   = true
  ephemeral   = true
  default     = {}
}
