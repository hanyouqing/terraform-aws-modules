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

variable "keys" {
  description = "Map of KMS keys to create"
  type = map(object({
    description             = optional(string, "Customer managed KMS key")
    deletion_window_in_days = optional(number, 30)
    enable_key_rotation     = optional(bool, true)
    multi_region            = optional(bool, false)
    alias                   = optional(string, null)
    policy                  = optional(string, null)
    tags                    = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.keys : v.deletion_window_in_days >= 7 && v.deletion_window_in_days <= 30 && floor(v.deletion_window_in_days) == v.deletion_window_in_days
    ])
    error_message = "deletion_window_in_days must be a whole number between 7 and 30."
  }
}
