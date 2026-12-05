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

module "tfstate" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//tfstate?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../"

  project     = var.project
  environment = var.environment
  region      = var.region

  enable_versioning             = true
  enable_server_side_encryption = true
  sse_algorithm                 = var.sse_algorithm
  kms_key_id                    = var.kms_key_id
  enable_lifecycle_rule         = true
  enable_public_access_block    = true


  code  = var.code
  owner = var.owner
  tags  = var.tags
}
