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
  region = var.region
}

module "organizations" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//organizations?ref=main"
  # source = "../../"

  project     = var.project
  environment = var.environment
  tags        = var.tags

  accounts                 = var.accounts
  organizational_units     = var.organizational_units
  service_control_policies = var.service_control_policies
}
