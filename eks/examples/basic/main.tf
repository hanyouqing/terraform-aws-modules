terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "eks" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//eks?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../"

  project                = var.project
  environment            = var.environment
  subnet_ids             = var.subnet_ids
  endpoint_public_access = false
  # Dev may omit KMS; production examples must set encryption_kms_key_arn
}
