output "deny_long_term_credentials_policy" {
  description = "Explicit deny JSON for member SCPs and management-account role inline policies"
  value = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "DenyLongTermIAMCredentials"
      Effect   = "Deny"
      Action   = ["iam:CreateUser", "iam:CreateLoginProfile", "iam:UpdateLoginProfile", "iam:CreateAccessKey", "iam:UpdateAccessKey"]
      Resource = "*"
    }]
  })
}
