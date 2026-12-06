mock_provider "aws" {}

variables {
  project            = "example"
  environment        = "dev"
  region             = "us-east-1"
  availability_zones = ["us-east-1a", "us-east-1b"]
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnets    = ["10.0.11.0/24", "10.0.12.0/24"]
  database_subnets   = []
}

run "reject_extra_explicit_subnets" {
  command         = plan
  expect_failures = [var.public_subnets]
}
