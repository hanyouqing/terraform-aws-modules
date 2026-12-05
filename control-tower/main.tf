data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_organizations_organization" "current" {}

resource "aws_controltower_landing_zone" "this" {
  region        = var.home_region
  version       = var.landing_zone_version
  manifest_json = var.manifest_json

  lifecycle {
    prevent_destroy = true
    precondition {
      condition = (
        data.aws_caller_identity.current.account_id == var.management_account_id &&
        data.aws_organizations_organization.current.id == var.organization_id &&
        data.aws_organizations_organization.current.master_account_id == var.management_account_id
      )
      error_message = "Run Control Tower in the declared organization's management account."
    }
  }
}

resource "aws_controltower_baseline" "this" {
  for_each = var.ou_baselines

  region              = var.home_region
  baseline_identifier = each.value.baseline_arn
  baseline_version    = each.value.version
  target_identifier   = each.value.ou_arn

  dynamic "parameters" {
    for_each = each.value.parameters
    content {
      key   = parameters.key
      value = parameters.value
    }
  }

  depends_on = [aws_controltower_landing_zone.this]

  lifecycle {
    prevent_destroy = true
    precondition {
      condition     = startswith(each.value.ou_arn, "arn:${data.aws_partition.current.partition}:organizations::${var.management_account_id}:ou/${var.organization_id}/")
      error_message = "The target must be an OU of the declared organization."
    }
  }
}

resource "aws_controltower_control" "this" {
  for_each = var.controls

  region             = var.home_region
  control_identifier = each.value.control_arn
  target_identifier  = aws_controltower_baseline.this[each.value.baseline_key].target_identifier

  dynamic "parameters" {
    for_each = each.value.parameters
    content {
      key   = parameters.key
      value = parameters.value
    }
  }
}
