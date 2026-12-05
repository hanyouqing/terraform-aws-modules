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

  # Increase retry attempts for better reliability
  max_retries = 10

  # Optional: Uncomment if you need to skip credential validation (not recommended)
  # skip_credentials_validation = false
  # skip_metadata_api_check     = false
}

module "vpc" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//vpc?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../"

  project     = var.project
  environment = var.environment
  region      = var.region

  vpc_cidr = var.vpc_cidr

  availability_zones = var.availability_zones
  public_subnets     = var.public_subnets
  private_subnets    = var.private_subnets
  database_subnets   = var.database_subnets

  # Cost optimization: Disable NAT Gateway, Flow Logs, and VPC Endpoints by default for minimal cost
  enable_nat_gateway = var.enable_nat_gateway
  single_nat_gateway = var.single_nat_gateway

  enable_flow_log      = var.enable_flow_log
  enable_vpc_endpoints = var.enable_vpc_endpoints

  domain = var.domain

  tags = var.tags
}

