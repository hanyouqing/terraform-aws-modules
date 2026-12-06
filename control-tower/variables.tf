variable "home_region" {
  description = "Immutable Control Tower home Region"
  type        = string
}

variable "governed_regions" {
  description = "Regions managed by the landing zone, including the home Region"
  type        = set(string)
  validation {
    condition     = contains(var.governed_regions, var.home_region)
    error_message = "governed_regions must include the home Region."
  }
}

variable "landing_zone_version" {
  description = "Control Tower landing zone version corresponding to manifest_json"
  type        = string
}

variable "manifest_json" {
  description = "Version-specific Control Tower manifest JSON, including governedRegions"
  type        = string
  validation {
    condition     = try(toset(jsondecode(var.manifest_json).governedRegions) == var.governed_regions, false)
    error_message = "Manifest governedRegions must match governed_regions."
  }
}

variable "organization_id" {
  description = "ID of the existing organization managed by Organizations"
  type        = string
}

variable "management_account_id" {
  description = "Organization management account ID that operates Control Tower"
  type        = string
}

variable "ou_baselines" {
  description = "Enabled OU baselines keyed by logical enrollment name"
  type = map(object({
    ou_arn       = string
    baseline_arn = string
    version      = string
    parameters   = optional(map(string), {})
  }))
  default = {}

  validation {
    condition     = length(distinct([for baseline in values(var.ou_baselines) : jsonencode([baseline.ou_arn, baseline.baseline_arn])])) == length(var.ou_baselines)
    error_message = "Declare each baseline and OU combination only once."
  }
}

variable "controls" {
  description = "Controls keyed by logical name and targeting the OU of an enabled baseline"
  type = map(object({
    control_arn  = string
    baseline_key = string
    parameters   = optional(map(string), {})
  }))
  default = {}
  validation {
    condition     = alltrue([for control in values(var.controls) : contains(keys(var.ou_baselines), control.baseline_key)])
    error_message = "Each control must reference an OU baseline key."
  }
}
