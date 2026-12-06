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

variable "roles" {
  description = "Map of IAM roles to create. Provide assume_role_policy or trust helpers (trusted_services, trusted_principals, github_oidc)."
  type = map(object({
    name               = optional(string, null)
    path               = optional(string, "/")
    description        = optional(string, "")
    assume_role_policy = optional(string, null)
    trusted_services   = optional(list(string), [])
    trusted_principals = optional(list(string), [])
    github_oidc = optional(object({
      provider_arn             = string
      subject_condition        = optional(string, null)
      fully_qualified_subjects = optional(list(string), [])
      audience                 = optional(string, "sts.amazonaws.com")
    }), null)
    max_session_duration      = optional(number, 3600)
    permissions_boundary      = optional(string, null)
    keyed_managed_policy_arns = optional(map(string), {})
    managed_policy_arns       = optional(list(string), [])
    inline_policies           = optional(map(string), {})
    create_instance_profile   = optional(bool, false)
    tags                      = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, role in var.roles : (
        role.assume_role_policy != null ||
        length(role.trusted_services) > 0 ||
        length(role.trusted_principals) > 0 ||
        role.github_oidc != null
      )
    ])
    error_message = "Each role must set at least one of: assume_role_policy, trusted_services, trusted_principals, or github_oidc."
  }

  validation {
    condition = alltrue([
      for k, role in var.roles : (
        role.github_oidc == null ||
        role.github_oidc.subject_condition != null ||
        length(role.github_oidc.fully_qualified_subjects) > 0
      )
    ])
    error_message = "When github_oidc is set, provide subject_condition or fully_qualified_subjects."
  }
}
