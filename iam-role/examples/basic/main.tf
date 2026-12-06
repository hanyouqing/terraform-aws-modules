terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "iam_role" {
  source = "../../"
  # source = "git::https://github.com/hanyouqing/terraform-aws-modules.git//iam-role"
  project     = var.project
  environment = var.environment
  roles = {
    app = {
      trusted_services        = ["ec2.amazonaws.com"]
      managed_policy_arns     = ["arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"]
      create_instance_profile = true
    }
  }
}
