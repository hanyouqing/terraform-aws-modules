# Terraform plan usage

## Local module / example

For local state, comment out the example's S3 backend block before initializing.
For an existing S3 backend, configure it and omit `-- -backend=false`.

```bash
cd vpc/examples/basic
cp terraform.tfvars.example terraform.tfvars   # edit placeholders
infra tf init -s . -- -backend=false
infra tf plan -s . -- -out=tfplan
infra tf show -s . -- -no-color tfplan
```

## From the repository root

```bash
infra tf plan -s ./vpc/examples/basic
```

## Terragrunt

```bash
cd terragrunt/dev/personal/us-east-1/vpc
infra tg plan -s .
```

## Production habits

1. Always review plan before apply.
2. Prefer saved plans (`-out=`) for apply in CI.
3. Do not commit plan files (they may contain sensitive values).
4. Use `TF_IN_AUTOMATION=true` in CI.
