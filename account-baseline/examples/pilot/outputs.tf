output "organization" {
  description = "Organizations outputs for the Control Tower example and member account stacks"
  value = {
    id                    = module.organizations.organization_id
    management_account_id = module.organizations.master_account_id
    accounts              = module.organizations.accounts
    organizational_units  = module.organizations.organizational_units
  }
}

output "management_role_arn" {
  description = "Management account operator role with explicit denies"
  value       = module.management_role.role_arns["organization_operator"]
}
