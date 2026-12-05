terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "cloudwatch" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//cloudwatch?ref=main"
  # source = "../../"
  project     = var.project
  environment = var.environment
  log_groups  = { app = { retention_in_days = 14 } }
}
