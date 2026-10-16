# Terraform stacks (optional pure-TF path)

```text
terraform/stacks/<stack>/
  *.tf
  envs/<env>.tfvars
  envs/<env>.backend.hcl
```

```bash
export INFRA_REPO=/path/to/this-repo
infra tf -e stg -s platform/networking
```

Prefer Terragrunt under `terragrunt/` for multi-account / dependencies.
