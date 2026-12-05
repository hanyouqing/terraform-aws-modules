terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "sns" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//sns?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../"
  project     = var.project
  environment = var.environment
  topics = {
    alerts = {
      subscriptions = []
    }
  }
}
