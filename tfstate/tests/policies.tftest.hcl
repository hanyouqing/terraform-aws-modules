mock_provider "aws" {
  mock_data "aws_partition" {
    defaults = { dns_suffix = "amazonaws.com" }
  }
  mock_resource "aws_s3_bucket" {
    defaults = {
      arn = "arn:aws:s3:::test-terraform-state-stg"
    }
  }
}

variables {
  project     = "test"
  environment = "stg"
  state_keys  = { pilot = "pilot/terraform.tfstate" }
}

run "s3_lockfile_default" {
  command = plan
  override_resource {
    target          = aws_s3_bucket.terraform_state[0]
    override_during = plan
    values = {
      arn = "arn:aws:s3:::test-terraform-state-stg"
    }
  }

  assert {
    condition     = output.backend_config.use_lockfile && output.dynamodb_table_name == null
    error_message = "New backends must use S3 lockfiles by default."
  }
  assert {
    condition = one([
      for statement in jsondecode(output.backend_access_policies.pilot).Statement : statement.Resource
      if contains(statement.Action, "s3:DeleteObject")
    ]) == "arn:aws:s3:::test-terraform-state-stg/pilot/terraform.tfstate.tflock"
    error_message = "Delete permission must be limited to the exact lock object."
  }
}

run "s3_kms_role_scope" {
  command = plan

  variables {
    region     = "us-east-1"
    kms_key_id = "arn:aws:kms:us-east-1:111122223333:key/11111111-1111-1111-1111-111111111111"
    state_bucket = {
      name = "test-terraform-state-stg"
      arn  = "arn:aws:s3:::test-terraform-state-stg"
    }
    state_keys = {
      bootstrap = "bootstrap/terraform.tfstate"
      pilot     = "pilot/terraform.tfstate"
    }
  }

  assert {
    condition = toset([
      for statement in jsondecode(output.backend_access_policies.pilot).Statement : statement.Resource
      if contains(statement.Action, "s3:GetObject") || contains(statement.Action, "s3:PutObject")
      ]) == toset([
      "arn:aws:s3:::test-terraform-state-stg/pilot/terraform.tfstate",
      "arn:aws:s3:::test-terraform-state-stg/pilot/terraform.tfstate.tflock",
    ])
    error_message = "The pilot role may read and write only its own state and lock objects."
  }

  assert {
    condition = one([
      for statement in jsondecode(output.backend_access_policies.pilot).Statement : statement
      if contains(statement.Action, "kms:Decrypt")
      ]).Condition.StringEquals["kms:ViaService"] == "s3.us-east-1.amazonaws.com" && one([
      for statement in jsondecode(output.backend_access_policies.pilot).Statement : statement.Resource
      if contains(statement.Action, "kms:Decrypt")
    ]) == var.kms_key_id
    error_message = "KMS access must use the selected S3 regional service and exact key."
  }
}

run "reject_wildcard_state_key" {
  command = plan
  variables {
    state_keys = { invalid = "pilot/*.tfstate" }
  }
  expect_failures = [var.state_keys]
}

run "legacy_dual_lock" {
  command = plan
  variables {
    enable_dynamodb_lock = true
    state_bucket = {
      name = "test-terraform-state-stg"
      arn  = "arn:aws:s3:::test-terraform-state-stg"
    }
  }
  override_resource {
    target          = aws_dynamodb_table.terraform_state_lock[0]
    override_during = plan
    values          = { arn = "arn:aws:dynamodb:us-east-1:111122223333:table/state-lock" }
  }

  assert {
    condition     = output.backend_config.use_lockfile && output.backend_config.dynamodb_table == "test-terraform-state-lock-stg"
    error_message = "Dual-lock migration must configure S3 and the declared DynamoDB table."
  }

  assert {
    condition = alltrue([
      for statement in jsondecode(output.backend_access_policies.pilot).Statement :
      try(contains(statement.Condition["ForAllValues:StringEquals"]["dynamodb:LeadingKeys"], "test-terraform-state-stg/pilot/terraform.tfstate-md5"), false)
      if contains(statement.Action, "dynamodb:PutItem")
    ])
    error_message = "Legacy DynamoDB writes must restrict the partition key to this backend's lock and digest."
  }
}
