# infra-cli live wiring (VPC)

Snippets only — copy into a separate live `INFRA_REPO`. Do not treat this modules
repo as the live account tree.

## Layout (env-first)

```text
INFRA_REPO/
├── terragrunt/
│   ├── root.hcl
│   ├── _envcommon/vpc.hcl          ← from _envcommon.vpc.hcl.example
│   └── <env>/<account>/<region>/vpc/terragrunt.hcl   # thin leaf
└── terraform/stacks/platform/networking/   # optional pure-TF path
    ├── main.tf                     ← from stacks.main.tf.example
    └── envs/<env>.{tfvars,backend.hcl}
```

On-disk account dir is a short name (`personal` / `workload`), not `personal-dev`.
Advisory cloud alias / profile: `personal-dev`, `personal-admin-dev`.

## CLI

```bash
export INFRA_REPO=/path/to/live-infra
infra tg scaffold -e dev -s personal/us-east-1/vpc
# then replace _envcommon/vpc.hcl with the example (pin a tag for prod)
infra tg plan -e dev -s personal/us-east-1/vpc

# Pure Terraform stacks alternative:
infra tf -e stg -s platform/networking
```

## Files here

| File | Drop into |
|------|-----------|
| `_envcommon.vpc.hcl.example` | `terragrunt/_envcommon/vpc.hcl` |
| `stacks.main.tf.example` | `terraform/stacks/platform/networking/main.tf` |
| `leaf.terragrunt.hcl.example` | leaf `terragrunt.hcl` (optional; matches scaffold) |

Run the standalone example with `infra tf plan -s ./vpc/examples/basic` from the modules repository root.
