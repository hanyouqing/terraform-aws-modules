mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = { account_id = "111122223333" }
  }
}

variables {
  account_id    = "111122223333"
  account_alias = "test-pilot-account"
}

run "taipei_requires_opt_in" {
  command = plan
  assert {
    condition     = length(aws_account_region.taipei) == 0
    error_message = "Taipei must be opt-in."
  }
}

run "enable_taipei_only" {
  command = plan
  variables {
    enable_taipei = true
  }
  assert {
    condition     = aws_account_region.taipei[0].region_name == "ap-east-2" && aws_account_region.taipei[0].enabled
    error_message = "Taipei must be the only Region changed."
  }
  assert {
    condition     = contains(jsondecode(output.deny_long_term_credentials_policy).Statement[0].Action, "iam:CreateAccessKey")
    error_message = "The member and management policy must deny creation of long-lived keys."
  }
}

run "deny_wrong_account" {
  command = plan
  variables {
    account_id = "999999999999"
  }
  expect_failures = [aws_iam_account_alias.this]
}
