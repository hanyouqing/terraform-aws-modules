variable "accounts" {
  description = "List of AWS accounts to create"
  type = list(object({
    key                        = optional(string)
    parent_key                 = optional(string)
    name                       = string
    email                      = string
    parent_id                  = optional(string, null)
    iam_user_access_to_billing = optional(string, "ALLOW")
    role_name                  = optional(string, "OrganizationAccountAccessRole")
    close_on_deletion          = optional(bool, false)
    tags                       = optional(map(string), {})
  }))
  default = []

  validation {
    condition = alltrue([
      for account in var.accounts : !account.close_on_deletion && (account.parent_key == null || account.parent_id == null)
    ])
    error_message = "Account closure is disabled. Set at most one of parent_key and parent_id."
  }

  validation {
    condition = alltrue([
      for a in var.accounts : contains(["ALLOW", "DENY"], a.iam_user_access_to_billing)
    ])
    error_message = "accounts.*.iam_user_access_to_billing must be ALLOW or DENY."
  }
}

variable "organizational_units" {
  description = "List of organizational units (OUs) to create"
  type = list(object({
    key        = optional(string)
    parent_key = optional(string)
    name       = string
    parent_id  = optional(string, null)
    tags       = optional(map(string), {})
  }))
  default = []

  validation {
    condition = alltrue([
      for ou in var.organizational_units : ou.parent_key == null || ou.parent_id == null
    ])
    error_message = "Set at most one of parent_key and parent_id per OU."
  }
}

variable "service_control_policies" {
  description = "List of service control policies (SCPs) to create and attach"
  type = list(object({
    key             = optional(string)
    attach_to_root  = optional(bool, false)
    ou_targets      = optional(map(string), {})
    account_targets = optional(map(string), {})
    id_targets      = optional(map(string), {})
    name            = string
    description     = optional(string, "")
    content         = string
    type            = optional(string, "SERVICE_CONTROL_POLICY")
    targets         = optional(list(string), [])
  }))
  default = []
}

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
  description = "Additional tags merged into all organization resources"
  type        = map(string)
  default     = {}
}

variable "manage_organization" {
  description = "Create or import the organization itself. The default reads the existing organization."
  type        = bool
  default     = false
}
