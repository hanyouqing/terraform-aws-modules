resource "aws_identitystore_group" "local" {
  for_each = var.directory_type == "LOCAL" ? var.groups : {}

  identity_store_id = var.identity_store_id
  display_name      = each.value.display_name
}

resource "aws_ssoadmin_permission_set" "this" {
  for_each = var.permission_sets

  instance_arn     = var.instance_arn
  name             = each.value.name
  description      = each.value.description
  session_duration = each.value.session_duration
}

resource "aws_ssoadmin_permission_set_inline_policy" "this" {
  for_each = { for key, entry in var.permission_sets : key => entry if entry.inline_policy != null }

  instance_arn       = var.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.key].arn
  inline_policy      = each.value.inline_policy
}

locals {
  managed_policies = merge({}, [
    for set_key, config in var.permission_sets : {
      for policy_key, arn in config.managed_policy_arns : jsonencode([set_key, policy_key]) => {
        set_key = set_key
        arn     = arn
      }
    }
  ]...)
  customer_policies = merge({}, [
    for set_key, config in var.permission_sets : {
      for policy_key, policy in config.customer_managed_policies : jsonencode([set_key, policy_key]) => {
        set_key = set_key
        name    = policy.name
        path    = policy.path
      }
    }
  ]...)
  group_ids = var.directory_type == "LOCAL" ? {
    for key, group in aws_identitystore_group.local : key => group.group_id
    } : {
    for key, group in var.groups : key => group.external_id
  }
}

resource "aws_ssoadmin_managed_policy_attachment" "this" {
  for_each = local.managed_policies

  instance_arn       = var.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.value.set_key].arn
  managed_policy_arn = each.value.arn
}

resource "aws_ssoadmin_customer_managed_policy_attachment" "this" {
  for_each = local.customer_policies

  instance_arn       = var.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.value.set_key].arn
  customer_managed_policy_reference {
    name = each.value.name
    path = each.value.path
  }
}

resource "aws_ssoadmin_account_assignment" "this" {
  for_each = var.assignments

  instance_arn       = var.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.value.permission_set_key].arn
  principal_id       = local.group_ids[each.value.group_key]
  principal_type     = "GROUP"
  target_id          = each.value.account_id
  target_type        = "AWS_ACCOUNT"

  depends_on = [
    aws_ssoadmin_permission_set_inline_policy.this,
    aws_ssoadmin_managed_policy_attachment.this,
    aws_ssoadmin_customer_managed_policy_attachment.this,
  ]
}
