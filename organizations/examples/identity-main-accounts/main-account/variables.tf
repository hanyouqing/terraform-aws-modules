variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}



variable "aws_profile" {
  description = "AWS profile name from ~/.aws/credentials. Can be set via AWS_PROFILE environment variable."
  type        = string
  default     = null
}


variable "aws_assume_role_arn" {
  description = "ARN of the IAM role to assume. Use this to assume OrganizationAccountAccessRole in main account."
  type        = string
  default     = null
}

variable "aws_assume_role_session_name" {
  description = "Session name for assume role"
  type        = string
  default     = "terraform-main-setup"
}

variable "aws_assume_role_external_id" {
  description = "External ID for assume role"
  type        = string
  default     = null
}

variable "identity_center_region" {
  description = "Region hosting the organization IAM Identity Center instance"
  type        = string
}

variable "team_roles" {
  description = "Optional approved custom roles trusted by named permission sets in the target account"
  type = map(object({
    role_name           = string
    permission_set_name = string
    policy_arns         = optional(list(string), [])
    inline_policies     = optional(map(string), {})
  }))
  default = {}
  validation {
    condition = alltrue([
      for role in values(var.team_roles) : can(regex("^[A-Za-z0-9+=,.@_-]{1,32}$", role.permission_set_name))
    ])
    error_message = "Provide the exact permission set name."
  }
}

variable "tags" {
  description = "Additional role tags"
  type        = map(string)
  default     = {}
}

variable "target_account_id" {
  description = "Account where users receive their Identity Center assignment and optional operation role"
  type        = string
}
