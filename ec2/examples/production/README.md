# Consume private production EC2 workloads

This example accepts direct VPC module output, explicit private subnet IDs
or an existing S3 state. Select one network input. Choose `gitlab.tfvars.example`, `vault.tfvars.example` or
`jumpserver.tfvars.example`. Replace the illustrative IDs, DNS names, host sizing
and secret ARNs with values from your staging account before running a plan.

```sh
infra tf init -s .
infra tf plan -s . -- -var-file=vault.tfvars.example
```

For a production root, configure your organization's encrypted remote
backend before applying. The [module guide](../../production/) covers GitLab,
Runner, Vault and JumpServer image configuration and acceptance checks.
