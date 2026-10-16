locals {
  common_tags = merge(
    {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-aws-modules/iam-role"
    },
    var.tags
  )

  role_assume_policies = {
    for k, role in var.roles : k => (
      role.assume_role_policy != null ? role.assume_role_policy : jsonencode({
        Version = "2012-10-17"
        Statement = concat(
          length(role.trusted_services) > 0 ? [{
            Effect    = "Allow"
            Principal = { Service = length(role.trusted_services) == 1 ? role.trusted_services[0] : role.trusted_services }
            Action    = "sts:AssumeRole"
          }] : [],
          length(role.trusted_principals) > 0 ? [{
            Effect    = "Allow"
            Principal = { AWS = length(role.trusted_principals) == 1 ? role.trusted_principals[0] : role.trusted_principals }
            Action    = "sts:AssumeRole"
          }] : [],
          role.github_oidc != null ? [{
            Effect    = "Allow"
            Principal = { Federated = role.github_oidc.provider_arn }
            Action    = "sts:AssumeRoleWithWebIdentity"
            Condition = {
              StringEquals = {
                "${replace(role.github_oidc.provider_arn, "/^arn:aws:iam::[0-9]+:oidc-provider\\//", "")}:aud" = role.github_oidc.audience
              }
              StringLike = {
                "${replace(role.github_oidc.provider_arn, "/^arn:aws:iam::[0-9]+:oidc-provider\\//", "")}:sub" = (
                  length(role.github_oidc.fully_qualified_subjects) > 0
                  ? role.github_oidc.fully_qualified_subjects
                  : [role.github_oidc.subject_condition]
                )
              }
            }
          }] : []
        )
      })
    )
  }
}
