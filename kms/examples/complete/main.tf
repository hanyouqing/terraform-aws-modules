terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "kms" {
  source = "../../"
  # source = "git::https://github.com/hanyouqing/terraform-aws-modules.git//kms"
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
