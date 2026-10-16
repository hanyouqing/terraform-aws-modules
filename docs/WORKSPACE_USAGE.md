# Workspace usage

Manage Terraform workspaces for `dev`, `test`, `stg`, and `prod`.

## Wrapper

```bash
./terraform-wrapper.sh -e dev plan
./terraform-wrapper.sh -e prod apply
```

## Direct script

```bash
./scripts/terraform-workspace.sh -e dev
terraform plan
```

## Rules

- Always select the correct workspace before plan/apply when not using Terragrunt.
- Prefer Terragrunt env directories (`terragrunt/<account>/<region>/<env>/...`) for multi-env stacks; workspaces are optional for simple local runs.
- Never apply prod from a dev workspace by accident—verify with `terraform workspace show`.
