terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.68.0"
    }
  }
}

module "organizations" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//organizations?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../.."
  providers   = { aws = aws }
  project     = "test"
  environment = "stg"

  accounts = [{
    key       = "existing"
    name      = "Existing Account"
    email     = "existing@example.com"
    parent_id = "r-abcd"
  }]
}

import {
  to = module.organizations.aws_organizations_account.accounts["existing"]
  id = "123456789012"
}
