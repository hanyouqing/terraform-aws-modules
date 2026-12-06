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

variable "repositories" {
  description = "Map of ECR repositories"
  type = map(object({
    name                       = optional(string, null)
    image_tag_mutability       = optional(string, "IMMUTABLE")
    scan_on_push               = optional(bool, true)
    encryption_type            = optional(string, "AES256")
    kms_key_arn                = optional(string, null)
    force_delete               = optional(bool, false)
    lifecycle_keep_last_images = optional(number, 30)
    enable_lifecycle_policy    = optional(bool, true)
    tags                       = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.repositories : contains(["MUTABLE", "IMMUTABLE"], v.image_tag_mutability)
    ])
    error_message = "image_tag_mutability must be MUTABLE or IMMUTABLE."
  }

  validation {
    condition     = alltrue([for repository in values(var.repositories) : !repository.enable_lifecycle_policy || (repository.lifecycle_keep_last_images >= 1 && floor(repository.lifecycle_keep_last_images) == repository.lifecycle_keep_last_images)])
    error_message = "Enabled ECR lifecycle policies require a positive whole number of retained images."
  }
}
