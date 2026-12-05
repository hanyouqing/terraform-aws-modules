variable "organization" {
  description = "Control Tower inputs assembled from the Organizations module outputs"
  type = object({
    id                    = string
    management_account_id = string
    accounts              = map(object({ id = string }))
    organizational_units  = map(object({ arn = string }))
  })
}

variable "home_region" {
  description = "Control Tower home Region"
  type        = string
}

variable "governed_regions" {
  description = "Regions governed by Control Tower"
  type        = set(string)
}

variable "enroll_stg" {
  description = "Enroll only the STG OU after the landing zone and preflight checks succeed"
  type        = bool
  default     = false
}

variable "stg_baseline" {
  description = "Discovered AWSControlTowerBaseline ARN and version compatible with landing zone 4.0"
  type = object({
    arn     = string
    version = string
  })
  default = null
}

variable "stg_controls" {
  description = "Approved STG control ARNs by logical name"
  type        = map(string)
  default     = {}
}
