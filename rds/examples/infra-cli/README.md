# infra-cli live wiring (RDS)

Same layout rules as `vpc/examples/infra-cli/`. Snippets only for a live `INFRA_REPO`.

```bash
infra tg plan -e dev -s personal/us-east-1/rds
infra tf -e stg -s platform/rds
```

Copy `_envcommon.rds.hcl.example` → `terragrunt/_envcommon/rds.hcl`.
Run the standalone example with `infra tf plan -s ./rds/examples/basic` from the modules repository root.
