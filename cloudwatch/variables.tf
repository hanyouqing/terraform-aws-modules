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

variable "log_groups" {
  description = "Map of CloudWatch log groups"
  type = map(object({
    name              = optional(string, null)
    retention_in_days = optional(number, 30)
    kms_key_id        = optional(string, null)
    tags              = optional(map(string), {})
  }))
  default = {}

  validation {
    condition     = alltrue([for group in values(var.log_groups) : contains([0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], group.retention_in_days)])
    error_message = "Use a supported CloudWatch Logs retention period or 0 for indefinite retention."
  }
}

variable "metric_alarms" {
  description = "Map of CloudWatch metric alarms"
  type = map(object({
    alarm_name          = optional(string, null)
    comparison_operator = string
    evaluation_periods  = number
    metric_name         = string
    namespace           = string
    period              = number
    statistic           = string
    threshold           = number
    alarm_description   = optional(string, null)
    alarm_actions       = optional(list(string), [])
    ok_actions          = optional(list(string), [])
    treat_missing_data  = optional(string, "notBreaching")
    dimensions          = optional(map(string), {})
    tags                = optional(map(string), {})
  }))
  default = {}
}
