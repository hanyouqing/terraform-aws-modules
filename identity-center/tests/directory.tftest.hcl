mock_provider "aws" {}

variables {
  instance_arn      = "arn:aws:sso:::instance/ssoins-1234567890abcdef"
  identity_store_id = "d-1234567890"
  directory_type    = "EXTERNAL"
  groups            = { readers = { external_id = "11111111-1111-1111-1111-111111111111" } }
  permission_sets   = { inventory = { name = "StgInventory" } }
}

run "assign_synced_group_to_stg" {
  command = plan
  variables {
    assignments = {
      stg = { group_key = "readers", permission_set_key = "inventory", account_id = "111122223333" }
    }
  }
  assert {
    condition     = length(aws_identitystore_group.local) == 0 && aws_ssoadmin_account_assignment.this["stg"].principal_id == var.groups["readers"].external_id
    error_message = "An externally synced group must be referenced without creating a local group."
  }
  assert {
    condition     = toset(keys(aws_ssoadmin_account_assignment.this)) == toset(["stg"])
    error_message = "The group must have exactly the declared STG assignment."
  }
}

run "reject_unknown_group" {
  command = plan
  variables {
    assignments = {
      invalid = { group_key = "unknown", permission_set_key = "inventory", account_id = "111122223333" }
    }
  }
  expect_failures = [var.assignments]
}
