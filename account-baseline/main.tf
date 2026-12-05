data "aws_caller_identity" "current" {}

resource "aws_iam_account_alias" "this" {
  account_alias = var.account_alias

  lifecycle {
    precondition {
      condition     = data.aws_caller_identity.current.account_id == var.account_id
      error_message = "Use a provider authenticated to the specified account."
    }
  }
}

resource "aws_account_region" "taipei" {
  count = var.enable_taipei ? 1 : 0

  region_name = "ap-east-2"
  enabled     = true

  lifecycle {
    prevent_destroy = true
    precondition {
      condition     = data.aws_caller_identity.current.account_id == var.account_id
      error_message = "Use a provider authenticated to the specified account."
    }
  }
}
