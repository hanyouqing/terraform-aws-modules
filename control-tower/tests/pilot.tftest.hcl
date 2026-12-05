mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = { account_id = "111122223333" }
  }
  mock_data "aws_organizations_organization" {
    defaults = {
      id                = "o-1234567890"
      master_account_id = "111122223333"
    }
  }
  mock_data "aws_partition" {
    defaults = { partition = "aws" }
  }
}

variables {
  home_region           = "us-east-1"
  governed_regions      = ["us-east-1"]
  landing_zone_version  = "4.0"
  manifest_json         = "{\"governedRegions\":[\"us-east-1\"]}"
  organization_id       = "o-1234567890"
  management_account_id = "111122223333"
}

run "pilot" {
  command = plan
  variables {
    ou_baselines = {
      stg = {
        ou_arn       = "arn:aws:organizations::111122223333:ou/o-1234567890/ou-abcd-12345678"
        baseline_arn = "arn:aws:controltower:us-east-1::baseline/EXAMPLE"
        version      = "4.0"
      }
    }
    controls = {
      pilot = {
        control_arn  = "arn:aws:controltower:us-east-1::control/EXAMPLE"
        baseline_key = "stg"
      }
    }
  }
  assert {
    condition     = aws_controltower_control.this["pilot"].target_identifier == var.ou_baselines["stg"].ou_arn
    error_message = "The pilot control must target the STG baseline OU."
  }
}

run "reject_mismatched_manifest" {
  command = plan
  variables {
    manifest_json = "{\"governedRegions\":[\"us-west-2\"]}"
  }
  expect_failures = [var.manifest_json]
}
