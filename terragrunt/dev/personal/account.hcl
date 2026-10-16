# Account-level identity. Suggested cloud alias: personal-dev (on-disk dir: personal).
# Replace placeholders before apply. One account directory = one env tier.

locals {
  account_name   = get_env("TF_VAR_account_name", "personal")
  account_id     = get_env("TF_VAR_aws_account_id", "111122223333")
  aws_profile    = get_env("AWS_PROFILE", "default")
  project_prefix = get_env("TF_VAR_project", "acme")
  # Created once by the tfstate module (bootstrap with local backend first).
  state_bucket     = get_env("TF_BACKEND_BUCKET", "${local.project_prefix}-terraform-state-dev")
  state_lock_table = get_env("TF_BACKEND_DYNAMODB_TABLE", "${local.project_prefix}-terraform-state-lock-dev")
}
