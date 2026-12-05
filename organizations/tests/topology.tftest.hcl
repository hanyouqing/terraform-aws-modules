mock_provider "aws" {
  mock_data "aws_organizations_organization" {
    defaults = {
      id    = "o-1234567890"
      roots = [{ id = "r-abcd" }]
    }
  }
  mock_resource "aws_organizations_organizational_unit" {
    defaults = { id = "ou-abcd-12345678" }
  }
  mock_resource "aws_organizations_account" {
    defaults = { id = "111122223333" }
  }
}

variables {
  project     = "test"
  environment = "stg"
  organizational_units = [
    { key = "workloads", name = "Workloads" },
    { key = "stg", name = "STG", parent_key = "workloads" },
    { key = "prd", name = "PRD", parent_key = "workloads" },
  ]
  accounts = [{
    key        = "pilot"
    name       = "Pilot"
    email      = "pilot@example.com"
    parent_key = "stg"
  }]
}

run "first_plan" {
  command = plan

  variables {
    service_control_policies = [
      { name = "Omitted", content = "{}" },
      { name = "Empty", content = "{}", targets = [] },
      { name = "Root", content = "{}", attach_to_root = true },
      { key = "pilot", name = "Pilot", content = "{}", ou_targets = { stg = "stg" }, account_targets = { pilot = "pilot" } },
    ]
  }

  assert {
    condition = toset(keys(aws_organizations_policy_attachment.scp_attachments)) == toset([
      jsonencode(["Root", "root"]), jsonencode(["pilot", "ou", "stg"]), jsonencode(["pilot", "account", "pilot"])
    ])
    error_message = "Only explicitly selected logical targets may produce attachments."
  }

  assert {
    condition     = aws_organizations_policy_attachment.scp_attachments[jsonencode(["Root", "root"])].target_id == "r-abcd"
    error_message = "The root attachment must point to the organization root."
  }
}

run "root_in_legacy_targets_rejected" {
  command = plan
  variables {
    service_control_policies = [{ name = "Root", content = "{}", targets = ["r-abcd"] }]
  }
  expect_failures = [aws_organizations_policy_attachment.scp_attachments]
}

run "original_account" {
  command = apply
}

run "rename_in_place" {
  command = plan
  variables {
    accounts = [{ key = "pilot", name = "Renamed Pilot", email = "pilot@example.com", parent_key = "stg" }]
  }
  assert {
    condition     = output.accounts["pilot"].id == run.original_account.accounts["pilot"].id && output.accounts["pilot"].name == "Renamed Pilot"
    error_message = "Renames must preserve the account ID and logical address."
  }
}

run "closing_accounts_rejected" {
  command = plan
  variables {
    accounts = [{ key = "pilot", name = "Pilot", email = "pilot@example.com", close_on_deletion = true }]
  }
  expect_failures = [var.accounts]
}

run "new_organization_first_plan" {
  command = plan
  variables {
    manage_organization = true
    service_control_policies = [{
      name           = "BootstrapPolicy"
      content        = "{}"
      attach_to_root = true
      ou_targets     = { stg = "stg" }
    }]
  }
  assert {
    condition     = length(aws_organizations_organization.this) == 1 && length(data.aws_organizations_organization.main) == 0
    error_message = "An explicit bootstrap must plan the organization without looking up an existing one."
  }
  assert {
    condition     = length(aws_organizations_policy_attachment.scp_attachments) == 2
    error_message = "Attachment resource addresses must be known while the new organization and target IDs are unknown."
  }
}
