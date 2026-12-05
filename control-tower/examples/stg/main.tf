terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.68.0"
    }
  }
}

provider "aws" {
  region              = var.home_region
  allowed_account_ids = [var.organization.management_account_id]
}

module "control_tower" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//control-tower?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../.."
  organization_id       = var.organization.id
  management_account_id = var.organization.management_account_id
  home_region           = var.home_region
  governed_regions      = var.governed_regions
  landing_zone_version  = "4.0"

  manifest_json = jsonencode({
    governedRegions  = sort(tolist(var.governed_regions))
    accessManagement = { enabled = false }
    backup           = { enabled = false }
    centralizedLogging = {
      enabled   = true
      accountId = var.organization.accounts["logs"].id
      configurations = {
        loggingBucket       = { retentionDays = 365 }
        accessLoggingBucket = { retentionDays = 365 }
      }
    }
    config = {
      enabled   = true
      accountId = var.organization.accounts["sec"].id
      configurations = {
        loggingBucket       = { retentionDays = 365 }
        accessLoggingBucket = { retentionDays = 365 }
      }
    }
    securityRoles = {
      enabled   = true
      accountId = var.organization.accounts["sec"].id
    }
  })

  ou_baselines = var.enroll_stg ? {
    stg = {
      ou_arn       = var.organization.organizational_units["stg"].arn
      baseline_arn = var.stg_baseline.arn
      version      = var.stg_baseline.version
    }
  } : {}

  controls = var.enroll_stg ? {
    for key, arn in var.stg_controls : key => {
      control_arn  = arn
      baseline_key = "stg"
    }
  } : {}
}
