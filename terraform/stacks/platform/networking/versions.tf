terraform {
  required_version = ">= 1.16"

  backend "s3" {}
  required_providers {
    # Required to select the AWS provider version used by the child VPC module.
    # tflint-ignore: terraform_unused_required_providers
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.68"
    }
  }
}
