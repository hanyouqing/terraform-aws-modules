output "existing_account_id" {
  description = "ID at the stable imported account address"
  value       = module.organizations.accounts["existing"].id
}
