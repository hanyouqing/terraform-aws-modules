terraform {
  required_version = ">= 1.16"
  required_providers {
    aws    = { source = "hashicorp/aws", version = "~> 6.68" }
    random = { source = "hashicorp/random", version = "~> 3.6" }
  }
}

provider "aws" { region = var.region }

module "rds" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//rds?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../"
  project                      = var.project
  environment                  = var.environment
  identifier                   = "${var.project}-${var.environment}-pg"
  engine                       = "postgres"
  instance_class               = "db.t4g.small"
  multi_az                     = true
  subnet_ids                   = var.subnet_ids
  vpc_security_group_ids       = var.vpc_security_group_ids
  backup_retention_period      = 14
  performance_insights_enabled = true
}
