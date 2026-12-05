output "bootstrap_backend" {
  description = "Backend HCL values for this bootstrap stack"
  value = merge(module.state.backend_config, {
    key         = "bootstrap/terraform.tfstate"
    assume_role = { role_arn = module.state_roles.role_arns["bootstrap"] }
  })
}

output "pilot_backend" {
  description = "Backend HCL values for the STG pilot state"
  value = merge(module.state.backend_config, {
    key         = "pilot/terraform.tfstate"
    assume_role = { role_arn = module.state_roles.role_arns["pilot"] }
  })
}
