mock_provider "aws" {
  mock_resource "aws_kms_key" {
    override_during = plan
    defaults = {
      arn = "arn:aws:kms:us-east-1:111122223333:key/11111111-1111-1111-1111-111111111111"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition  = "aws"
      dns_suffix = "amazonaws.com"
    }
  }
}

run "fresh_bootstrap" {
  command = plan
  module {
    source = "./examples/single-account"
  }
  variables {
    account_id        = "111122223333"
    bucket_name       = "test-terraform-state-stg"
    operator_role_arn = "arn:aws:iam::111122223333:role/existing-operator"
  }
  assert {
    condition     = output.bootstrap_backend.use_lockfile && output.pilot_backend.key == "pilot/terraform.tfstate"
    error_message = "The initial plan must prepare distinct lockfile-enabled backend paths."
  }
}
