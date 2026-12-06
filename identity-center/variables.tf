variable "instance_arn" {
  description = "ARN of the existing organization IAM Identity Center instance"
  type        = string
  validation {
    condition     = can(regex("^arn:[^:]+:sso:::instance/ssoins-[a-fA-F0-9]+$", var.instance_arn))
    error_message = "Provide an organization instance ARN."
  }
}

variable "identity_store_id" {
  description = "Identity store ID belonging to the provided instance"
  type        = string
}

variable "directory_type" {
  description = "LOCAL for Identity Center groups or EXTERNAL for IdP-managed groups"
  type        = string
  validation {
    condition     = contains(["LOCAL", "EXTERNAL"], var.directory_type)
    error_message = "directory_type must be LOCAL or EXTERNAL."
  }
}

variable "groups" {
  description = "Stable group keys mapped to local display names or externally synced group IDs"
  type = map(object({
    display_name = optional(string)
    external_id  = optional(string)
  }))
  default = {}
  validation {
    condition = alltrue([
      for group in values(var.groups) : var.directory_type == "LOCAL" ?
      try(trimspace(group.display_name) != "" && group.external_id == null, false) :
      try(trimspace(group.external_id) != "" && group.display_name == null, false)
    ])
    error_message = "LOCAL groups require display_name. EXTERNAL groups require external_id (the Identity Store GroupId)."
  }
}

variable "permission_sets" {
  description = "Permission sets and their inline, AWS managed and customer managed policies"
  type = map(object({
    name                = string
    description         = optional(string)
    session_duration    = optional(string, "PT1H")
    inline_policy       = optional(string)
    managed_policy_arns = optional(map(string), {})
    customer_managed_policies = optional(map(object({
      name = string
      path = optional(string, "/")
    })), {})
  }))
  default = {}
}

variable "assignments" {
  description = "Group-to-account assignments with configuration-defined keys"
  type = map(object({
    group_key          = string
    permission_set_key = string
    account_id         = string
  }))
  default = {}
  validation {
    condition = alltrue([
      for binding in values(var.assignments) :
      contains(keys(var.groups), binding.group_key) &&
      contains(keys(var.permission_sets), binding.permission_set_key) &&
      can(regex("^[0-9]{12}$", binding.account_id))
    ])
    error_message = "Each assignment must reference existing group and permission set keys and a 12-digit AWS account ID."
  }

  validation {
    condition     = length(distinct([for binding in values(var.assignments) : jsonencode([binding.group_key, binding.permission_set_key, binding.account_id])])) == length(var.assignments)
    error_message = "Each group, permission set and account combination may be assigned only once."
  }
}
