output "landing_zone_arn" {
  description = "Control Tower landing zone ARN"
  value       = aws_controltower_landing_zone.this.arn
}

output "enabled_baseline_arns" {
  description = "Enabled OU baseline ARNs by logical key"
  value       = { for key, baseline in aws_controltower_baseline.this : key => baseline.arn }
}
