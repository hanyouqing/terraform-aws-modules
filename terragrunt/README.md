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

1. Sign in with the bootstrap AWS profile and set `TF_BACKEND_BUCKET` to the
   intended S3 bucket name. Set `TF_BACKEND_DYNAMODB_TABLE` only when maintaining
   compatibility with an existing DynamoDB lock during migration.
2. For an account without a backend, enter the `tfstate` unit directory and
   run `TG_BOOTSTRAP_LOCAL_STATE=true terragrunt run -- apply`. This creates the
   bucket specified by `TF_BACKEND_BUCKET` and uses the unit's local state file.
   Keep that file private.
3. From the same directory and using the same Terragrunt download directory,
   run `terragrunt run -- init -migrate-state` with the bootstrap flag unset.
   Confirm that remote state contains the bootstrap resources before archiving
   the local state securely. If a backend already exists, continue using the
   existing remote state and skip the local bootstrap.
4. Apply `vpc` before applying `ec2`. EC2 reads its network IDs from the VPC
   dependency. Placeholder dependency outputs support offline validation and
   speculative planning.


## Migration note

Legacy path `personal/us-east-1/development/…` was replaced by env-first
`dev/personal/us-east-1/…`. State keys now use `path_relative_to_include()`;
migrate remote state if you already applied under the old layout.

Module wiring snippets for external live repos: `vpc|eks|rds/examples/infra-cli/`.
