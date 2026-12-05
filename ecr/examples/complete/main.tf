terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "ecr" {
  source = "../../"
  # source = "git::https://github.com/hanyouqing/terraform-aws-modules.git//ecr"
  project     = var.project
  environment = var.environment
  repositories = {
    api = {
      image_tag_mutability       = "IMMUTABLE"
      scan_on_push               = true
      lifecycle_keep_last_images = 50
    }
  }
}
