output "operation_role_arns" {
  description = "Approved custom operation roles in the target account"
  value       = module.operations.role_arns
}
