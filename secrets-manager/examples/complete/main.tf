terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "secrets" {
  source = "../../"
  # source = "git::https://github.com/hanyouqing/terraform-aws-modules.git//secrets-manager"
  project     = var.project
  environment = var.environment
  secrets = {
    app = {
      description = "App secret"
      # secret_key_value set via TF_VAR_secrets in CI — not committed
    }
  }
}
