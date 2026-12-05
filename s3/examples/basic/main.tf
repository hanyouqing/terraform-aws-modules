terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "s3" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//s3?ref=main"
  # source = "../../"
  project     = var.project
  environment = var.environment
  buckets = {
    app = {}
  }
}
