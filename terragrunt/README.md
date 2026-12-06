# Terragrunt live wiring (env-first)

This tree is the **live demo** of how modules in this repo are consumed. Prefer a
separate `INFRA_REPO` in production; keep module source pinned by git tag there.

## Layout

```text
terragrunt/
├── root.hcl
├── _envcommon/<stack>.hcl          # terraform { source } + shared inputs
└── <env>/<account>/<region>/<stack>/terragrunt.hcl
```

Example unit: `dev/personal/us-east-1/vpc`

- On-disk account: `personal` (not `personal-dev`)
- Advisory alias / profile: `personal-dev`, `personal-admin-dev`

## CLI (infra-cli)

```bash
export INFRA_REPO=/path/to/terraform-aws-modules   # or a dedicated live repo
infra tg plan -e dev -s personal/us-east-1/vpc
infra tg plan -e dev -s personal/us-east-1/ec2
```

To run from the unit directory:

```bash
cd terragrunt/dev/personal/us-east-1/vpc
infra tg plan -s .
```

## Bootstrap

1. AWS credentials / SSO profile.
2. Apply `tfstate` once (local backend OK for bootstrap).
3. Set `TF_BACKEND_BUCKET` / `TF_BACKEND_DYNAMODB_TABLE` or edit `account.hcl`.
4. Apply `vpc` before `ec2` (dependency block).

## Migration note

Legacy path `personal/us-east-1/development/…` was replaced by env-first
`dev/personal/us-east-1/…`. State keys now use `path_relative_to_include()`;
migrate remote state if you already applied under the old layout.

Module wiring snippets for external live repos: `vpc|eks|rds/examples/infra-cli/`.
