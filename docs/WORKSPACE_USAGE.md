# Workspace usage

Manage Terraform workspaces for `dev`, `test`, `stg`, and `prod`. From the
example root, initialize the backend and select the workspace before planning.

```bash
infra tf init -s .
infra tf workspace -s . -- select -or-create dev
infra tf workspace -s . -- show
infra tf plan -s .
```

If `TF_WORKSPACE` is exported, unset it first to select a workspace on disk.
For Terragrunt, prefer separate environment directories under
`terragrunt/<env>/<account>/<region>/<stack>/`.
