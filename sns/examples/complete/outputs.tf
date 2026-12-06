output "topic_arns" {
  description = "IDs, names, or ARNs of the topic arns created by this example."
  value       = module.sns.topic_arns
}
