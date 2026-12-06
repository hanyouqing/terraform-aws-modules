# Terragrunt apply guide

## Layout (env-first)

```text
terragrunt/
├── root.hcl
├── _envcommon/          # shared module defaults (terraform source + inputs)
└── <env>/
    ├── env.hcl
    └── <account>/
        ├── account.hcl
        └── <region>/
            ├── region.hcl
            └── <stack>/terragrunt.hcl
```

Example: `terragrunt/dev/personal/us-east-1/vpc`

## Bootstrap order

1. Create/configure AWS credentials (SSO recommended).
2. Bootstrap remote state once with the `tfstate` module (local backend is fine for bootstrap).
3. Put bucket/table names into `account.hcl` / env vars used by `root.hcl`.
4. Apply stacks in dependency order (e.g. `vpc` before `ec2`).

## Commands

```bash
export INFRA_REPO=/path/to/terraform-aws-modules
infra tg plan -e dev -s personal/us-east-1/vpc

# Or from the unit directory
cd terragrunt/dev/personal/us-east-1/vpc
infra tg init -s .
infra tg plan -s .
infra tg apply -s .
```

## Notes

- Modules do not embed providers; Terragrunt generates `provider_tg.tf` and `backend.tf`.
- `disable_dependency_optimization = true` so `mock_outputs` work for plan/validate.
- Pin `terraform.source` to an approved Git tag or commit for production. To use the local checkout, switch to the adjacent commented source and rerun `infra tg init -s .`.
- External live repos: copy snippets from `vpc|eks|rds/examples/infra-cli/`.
