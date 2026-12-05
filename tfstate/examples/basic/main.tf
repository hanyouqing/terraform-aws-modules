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
  source = "../../"

  project     = var.project
  environment = var.environment
  region      = var.region

}
