output "dns" {
  description = "DNS name of the load balancer."
  value       = module.alb.lb_dns_name
}
