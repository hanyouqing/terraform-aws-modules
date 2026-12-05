mock_provider "aws" {
  mock_data "aws_organizations_organization" {
    defaults = { roots = [{ id = "r-abcd" }] }
  }
  mock_resource "aws_organizations_account" {
    defaults = { id = "111122223333" }
  }
}

variables {
  project     = "test"
  environment = "stg"
}

run "seed_managed_account" {
  command = apply

  variables {
    accounts = [{ key = "pilot", name = "Pilot", email = "pilot@example.com" }]
  }
}

run "remove_managed_account" {
  command = plan

  variables {
    accounts = []
  }
}
