output "nodes" {
  description = "EC2 inventory for DNS and acceptance tests."
  value       = module.production.nodes
}
