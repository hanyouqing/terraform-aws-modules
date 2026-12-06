mock_provider "aws" {}

variables {
  project     = "example"
  environment = "dev"
  secrets = {
    external = {}
    app      = { secret_value_version = 1 }
  }
  secret_values = { app = "synthetic fixture" }
}

run "plan_write_only_version" {
  command = plan

  assert {
    condition = (
      toset(keys(aws_secretsmanager_secret_version.this)) == toset(["app"]) &&
      aws_secretsmanager_secret_version.this["app"].secret_string_wo_version == 1
    )
    error_message = "Only the configured write-only payload should create a secret version."
  }
}
