# infra-cli live wiring (EKS)

Same layout rules as `vpc/examples/infra-cli/`. Snippets only for a live `INFRA_REPO`.

```bash
infra tg plan -e dev -s personal/us-east-1/eks
infra tf -e stg -s platform/eks
```

Copy `_envcommon.eks.hcl.example` → `terragrunt/_envcommon/eks.hcl`.
Keep `examples/basic` for bare Terraform / CI.
