terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "kms" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//kms?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../"
  project     = var.project
  environment = var.environment
  keys = {
    app = {
      alias                   = "${var.project}-${var.environment}-app"
      enable_key_rotation     = true
      deletion_window_in_days = 30
    }
  }
}
