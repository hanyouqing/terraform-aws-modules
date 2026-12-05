mock_provider "aws" {
  alias = "offline"

  mock_data "aws_organizations_organization" {
    defaults = { roots = [{ id = "r-abcd" }] }
  }
}

run "import_existing_account" {
  command = plan
  providers = {
    aws = aws.offline
  }
  module {
    source = "./tests/fixtures/import-account"
  }

  override_resource {
    target          = module.organizations.aws_organizations_account.accounts["existing"]
    override_during = plan
    values = {
      id    = "123456789012"
      name  = "Existing Account"
      email = "existing@example.com"
    }
  }

  assert {
    condition     = output.existing_account_id == "123456789012"
    error_message = "The existing account must be managed at its stable logical key."
  }
}
