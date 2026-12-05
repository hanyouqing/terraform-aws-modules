terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "cloudwatch" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//cloudwatch?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../"
  project     = var.project
  environment = var.environment
  log_groups  = { app = { retention_in_days = 14 } }
}
