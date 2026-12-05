resource "aws_organizations_account" "accounts" {
  for_each = local.accounts_map

  name                       = each.value.name
  email                      = each.value.email
  parent_id                  = each.value.parent_key != null ? local.ous[each.value.parent_key].id : coalesce(each.value.parent_id, local.root_id)
  iam_user_access_to_billing = each.value.iam_user_access_to_billing
  role_name                  = each.value.role_name
  close_on_deletion          = false

  tags = merge(
    local.default_tags,
    {
      Name = each.value.name
    },
    each.value.tags
  )

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [role_name, iam_user_access_to_billing]
  }
}

resource "aws_organizations_organizational_unit" "ous" {
  for_each = local.top_level_ous

  name      = each.value.name
  parent_id = each.value.parent_id != null ? each.value.parent_id : local.root_id

  tags = merge(
    local.default_tags,
    {
      Name = each.value.name
    },
    each.value.tags
  )
}

resource "aws_organizations_organizational_unit" "children" {
  for_each = local.child_ous

  name      = each.value.name
  parent_id = aws_organizations_organizational_unit.ous[each.value.parent_key].id

  tags = merge(
    local.default_tags,
    {
      Name = each.value.name
    },
    each.value.tags
  )
}

resource "aws_organizations_policy" "scps" {
  for_each = local.service_control_policies_map

  name        = each.value.name
  description = each.value.description
  type        = each.value.type
  content     = each.value.content

  tags = merge(
    local.default_tags,
    {
      Name = each.value.name
    }
  )
}

resource "aws_organizations_policy_attachment" "scp_attachments" {
  for_each = local.attachments

  policy_id = aws_organizations_policy.scps[each.value.policy_key].id
  target_id = each.value.target_id

  lifecycle {
    precondition {
      condition     = each.value.root || !startswith(each.value.target_id, "r-")
      error_message = "Use attach_to_root to attach a policy to the organization root."
    }
  }
}

resource "aws_organizations_organization" "this" {
  count = var.manage_organization ? 1 : 0

  feature_set          = "ALL"
  enabled_policy_types = ["SERVICE_CONTROL_POLICY"]

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [aws_service_access_principals, enabled_policy_types]
  }
}
