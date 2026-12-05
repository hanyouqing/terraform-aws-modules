terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "ecr" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//ecr?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../"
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
