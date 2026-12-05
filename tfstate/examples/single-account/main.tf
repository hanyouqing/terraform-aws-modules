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
  allowed_account_ids = [var.account_id]
}

data "aws_partition" "current" {}

module "kms" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//kms?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../../kms"
  project     = "bootstrap"
  environment = "stg"
  keys = {
    state = {
      alias       = "terraform-state"
      description = "Encrypt Terraform state and lockfiles"
    }
  }
}

module "s3" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//s3?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../../s3"
  project     = "bootstrap"
  environment = "stg"
  buckets = {
    state = {
      bucket           = var.bucket_name
      sse_algorithm    = "aws:kms"
      kms_key_id       = module.kms.key_arns["state"]
      enable_lifecycle = false
    }
  }
}

module "state" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//tfstate?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../.."
  project     = "bootstrap"
  environment = "stg"
  region      = var.region
  kms_key_id  = module.kms.key_arns["state"]
  state_bucket = {
    name = module.s3.bucket_ids["state"]
    arn  = module.s3.bucket_arns["state"]
  }

  state_keys = {
    bootstrap = "bootstrap/terraform.tfstate"
    pilot     = "pilot/terraform.tfstate"
  }
}

module "state_roles" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//iam-role?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../../iam-role"
  project     = "bootstrap"
  environment = "stg"
  roles = {
    for key, policy in module.state.backend_access_policies : key => {
      assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
          Effect    = "Allow"
          Action    = "sts:AssumeRole"
          Principal = { AWS = "arn:${data.aws_partition.current.partition}:iam::${var.account_id}:root" }
          Condition = {
            ArnEquals = { "aws:PrincipalArn" = var.operator_role_arn }
          }
        }]
      })
      inline_policies = { state = policy }
    }
  }
}
