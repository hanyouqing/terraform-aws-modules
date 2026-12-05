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
  region              = "us-east-1"
  allowed_account_ids = [var.management_account_id]
}

module "organizations" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//organizations?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../../organizations"
  project             = "landing-zone"
  environment         = "stg"
  manage_organization = var.manage_organization
  organizational_units = [
    { key = "security", name = "Security" },
    { key = "workloads", name = "Workloads" },
    { key = "stg", name = "STG", parent_key = "workloads" },
    { key = "prd", name = "PRD", parent_key = "workloads" },
    { key = "platform", name = "Platform" },
  ]

  accounts = [
    for key, email in var.member_emails : {
      key        = key
      name       = key
      email      = email
      parent_key = local.member_parents[key]
    }
  ]

  service_control_policies = [{
    key        = "deny-long-term-credentials"
    name       = "DenyLongTermIAMCredentials"
    content    = module.mgmt_baseline.deny_long_term_credentials_policy
    ou_targets = { stg = "stg" }
  }]
}

locals {
  member_parents = {
    "identity" = "security"
    "logs"     = "security"
    "sec"      = "security"
    "network"  = "platform"
    "shared"   = "platform"
    "sandbox"  = "platform"
    "app-stg"  = "stg"
    "data-stg" = "stg"
    "app-prd"  = "prd"
    "data-prd" = "prd"
    "dr-prd"   = "prd"
  }
}

module "mgmt_baseline" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//account-baseline?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../.."
  account_id    = var.management_account_id
  account_alias = var.management_account_alias
  enable_taipei = var.management_enable_taipei
}

data "aws_partition" "current" {}

module "management_role" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//iam-role?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../../iam-role"
  project     = "landing-zone"
  environment = "stg"
  roles = {
    organization_operator = {
      assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
          Effect    = "Allow"
          Action    = "sts:AssumeRole"
          Principal = { AWS = "arn:${data.aws_partition.current.partition}:iam::${var.management_account_id}:root" }
          Condition = {
            ArnEquals = { "aws:PrincipalArn" = var.management_operator_source_role_arn }
          }
        }]
      })
      managed_policy_arns = var.management_operator_policy_arns
      inline_policies = {
        deny_long_term_credentials = module.mgmt_baseline.deny_long_term_credentials_policy
        deny_account_removal = jsonencode({
          Version = "2012-10-17"
          Statement = [{
            Effect   = "Deny"
            Action   = ["organizations:RemoveAccountFromOrganization", "organizations:CloseAccount", "organizations:DeleteOrganization"]
            Resource = "*"
          }]
        })
      }
    }
  }
}
