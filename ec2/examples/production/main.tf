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
  region              = var.region
  allowed_account_ids = [var.account_id]
}

module "production" {
  source = "../../production"

  name                  = var.name
  network               = var.network
  vpc_remote_state      = var.vpc_remote_state
  nodes                 = var.nodes
  vault                 = var.vault
  application_endpoints = var.application_endpoints
  tags                  = { Environment = "prod", ManagedBy = "Terraform" }
}
