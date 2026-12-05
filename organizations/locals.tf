data "aws_organizations_organization" "main" {
  count = var.manage_organization ? 0 : 1
}

locals {
  organization = var.manage_organization ? {
    id                   = aws_organizations_organization.this[0].id
    arn                  = aws_organizations_organization.this[0].arn
    master_account_id    = aws_organizations_organization.this[0].master_account_id
    master_account_email = aws_organizations_organization.this[0].master_account_email
    root_id              = aws_organizations_organization.this[0].roots[0].id
    } : {
    id                   = data.aws_organizations_organization.main[0].id
    arn                  = data.aws_organizations_organization.main[0].arn
    master_account_id    = data.aws_organizations_organization.main[0].master_account_id
    master_account_email = data.aws_organizations_organization.main[0].master_account_email
    root_id              = data.aws_organizations_organization.main[0].roots[0].id
  }
  root_id = local.organization.root_id

  accounts_map = {
    for account in var.accounts : coalesce(account.key, account.name) => account
  }

  organizational_units_map = {
    for ou in var.organizational_units : coalesce(ou.key, ou.name) => ou
  }

  service_control_policies_map = {
    for scp in var.service_control_policies : coalesce(scp.key, scp.name) => scp
  }

  top_level_ous = {
    for key, ou in local.organizational_units_map : key => ou if ou.parent_key == null
  }

  child_ous = {
    for key, ou in local.organizational_units_map : key => ou if ou.parent_key != null
  }

  ous = merge(aws_organizations_organizational_unit.ous, aws_organizations_organizational_unit.children)

  attachments = merge({}, [
    for key, scp in local.service_control_policies_map : merge(
      {
        for target in toset(scp.targets) : "${key}-${target}" => {
          policy_key = key
          target_id  = target
          root       = false
        }
      },
      {
        for label, ou_key in scp.ou_targets : jsonencode([key, "ou", label]) => {
          policy_key = key
          target_id  = local.ous[ou_key].id
          root       = false
        }
      },
      {
        for label, account_key in scp.account_targets : jsonencode([key, "account", label]) => {
          policy_key = key
          target_id  = aws_organizations_account.accounts[account_key].id
          root       = false
        }
      },
      {
        for label, target in scp.id_targets : jsonencode([key, "id", label]) => {
          policy_key = key
          target_id  = target
          root       = false
        }
      },
      scp.attach_to_root ? {
        (jsonencode([key, "root"])) = {
          policy_key = key
          target_id  = local.root_id
          root       = true
        }
      } : {}
    )
  ]...)

  default_tags = merge(
    {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-aws-modules/organizations"
    },
    var.tags
  )
}

