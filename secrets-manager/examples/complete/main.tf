terraform {
  required_version = ">= 1.16"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

provider "aws" { region = var.region }

module "secrets" {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//secrets-manager?ref=main"
  # source = "../../"
  project     = var.project
  environment = var.environment
  secrets = {
    app = {
      description = "App secret"
      # secret_key_value set via TF_VAR_secrets in CI — not committed
    }
  }
}
