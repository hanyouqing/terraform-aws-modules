output "vpc_id" {
  description = "VPC ID for downstream workloads."
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs for downstream workloads."
  value       = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
  description = "Public subnet IDs for downstream workloads."
  value       = module.vpc.public_subnet_ids
}
