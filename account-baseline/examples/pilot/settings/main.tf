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
  allowed_account_ids = [var.account_id]
}

module "baseline" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//account-baseline?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../.."
  account_id    = var.account_id
  account_alias = var.account_alias
  enable_taipei = var.enable_taipei
}
