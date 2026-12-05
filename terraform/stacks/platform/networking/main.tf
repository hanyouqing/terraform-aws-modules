# Pure-TF consumer of the vpc module (infra-cli stacks layout).
#   infra tf -e stg -s platform/networking

module "vpc" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//vpc?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "../../../../vpc"

  project     = var.project
  environment = var.environment
  region      = var.region

  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  public_subnets     = var.public_subnets
  private_subnets    = var.private_subnets
  database_subnets   = var.database_subnets

  enable_nat_gateway = var.enable_nat_gateway
  single_nat_gateway = var.single_nat_gateway
}
