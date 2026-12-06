# Per-env / per-account backend — do not share with prod.
bucket         = "acme-terraform-state-stg"
key            = "stacks/platform/networking/terraform.tfstate"
region         = "us-east-1"
encrypt        = true
use_lockfile   = true
dynamodb_table = "acme-terraform-state-lock-stg"
