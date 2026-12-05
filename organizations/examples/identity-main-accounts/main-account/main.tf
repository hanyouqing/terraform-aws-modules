terraform {
  required_version = ">= 1.16"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.68"
    }
  }
}

provider "aws" {
  allowed_account_ids = [var.target_account_id]
  region              = var.region
  profile             = var.aws_profile

  dynamic "assume_role" {
    for_each = var.aws_assume_role_arn != null ? [1] : []
    content {
      role_arn     = var.aws_assume_role_arn
      session_name = var.aws_assume_role_session_name
      external_id  = var.aws_assume_role_external_id
    }
  }
}

data "aws_partition" "current" {}
data "aws_caller_identity" "current" {}

locals {
  account  = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}"
  sso_path = var.identity_center_region == "us-east-1" ? "" : "${var.identity_center_region}/"
}

module "operations" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//iam-role?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../../../iam-role"
  project     = "organizations"
  environment = "stg"
  tags        = var.tags

  roles = {
    for key, team in var.team_roles : key => {
      name                = team.role_name
      managed_policy_arns = team.policy_arns
      inline_policies     = team.inline_policies
      assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
          Effect    = "Allow"
          Action    = "sts:AssumeRole"
          Principal = { AWS = "${local.account}:root" }
          Condition = {
            ArnLike = {
              "aws:PrincipalArn" = "${local.account}:role/aws-reserved/sso.amazonaws.com/${local.sso_path}AWSReservedSSO_${team.permission_set_name}_????????????????"
            }
          }
        }]
      })
    }
  }
}
