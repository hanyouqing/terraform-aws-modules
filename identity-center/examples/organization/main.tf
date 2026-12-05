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
  region              = var.region
  allowed_account_ids = [var.admin_account_id]
}

module "identity_center" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//identity-center?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../.."
  instance_arn      = var.instance_arn
  identity_store_id = var.identity_store_id
  directory_type    = "EXTERNAL"

  groups = {
    stg_readers = { external_id = var.stg_readers_group_id }
  }
  permission_sets = {
    stg_inventory = {
      name = "StgInventory"
      inline_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
          Effect   = "Allow"
          Action   = ["ec2:DescribeRegions", "ec2:DescribeInstances"]
          Resource = "*"
        }]
      })
    }
  }
  assignments = {
    stg_inventory = {
      group_key          = "stg_readers"
      permission_set_key = "stg_inventory"
      account_id         = var.stg_account_id
    }
  }
}
