# Terraform AWS Modules

Production-ready Terraform modules for AWS, aligned with [`terraform-oci-modules`](https://github.com/hanyouqing/terraform-oci-modules) enterprise standards.

Coverage goal (names/topics only): the public [terraform-aws-modules](https://github.com/orgs/terraform-aws-modules/repositories) org. This repo is an **independent original** implementation (map/`for_each` APIs, secure defaults)—not a fork, mirror, or affiliated product. See [NOTICE](./NOTICE).

## Modules

### Foundation

| Module | Description |
|--------|-------------|
| **[vpc](./vpc/)** | Multi-AZ VPC (public/private/database), endpoints, flow logs, DNS/ACM |
| **[tfstate](./tfstate/)** | S3 lockfile and state-key access for short-lived roles |
| **[identity-center](./identity-center/)** | Permission sets and group assignments for an existing organization instance |
| **[control-tower](./control-tower/)** | Landing zone, OU baselines and controls |
| **[account-baseline](./account-baseline/)** | Account aliases, Taipei opt-in and a management/STG pilot |
| **[organizations](./organizations/)** | Accounts, OUs, SCPs |
| **[security-group](./security-group/)** | VPC security groups (deny-by-default ingress) |
| **[acm](./acm/)** | ACM certificates (+ optional Route53 validation) |
| **[route53](./route53/)** | Hosted zones and records |
| **[key-pair](./key-pair/)** | EC2 key pairs (+ optional TLS private key) |

### Compute & containers

| Module | Description |
|--------|-------------|
| **[ec2](./ec2/)** | EC2 (+ optional JumpServer/GitLab/Netbird, ASG/ALB); least-privilege IAM |
| **[autoscaling](./autoscaling/)** | Auto Scaling groups + launch templates |
| **[eks](./eks/)** | EKS cluster + managed node group (private API preferred) |
| **[eks-pod-identity](./eks-pod-identity/)** | EKS Pod Identity associations + IAM roles |
| **[ecs](./ecs/)** | ECS cluster with Fargate capacity providers |
| **[lambda](./lambda/)** | Lambda functions (+ optional IAM role / log group) |
| **[batch](./batch/)** | Batch compute environments, queues, job definitions |
| **[app-runner](./app-runner/)** | App Runner services |
| **[emr](./emr/)** | EMR clusters (Spark defaults) |
| **[atlantis](./atlantis/)** | Atlantis on ECS Fargate (+ ALB) |

### Networking & edge

| Module | Description |
|--------|-------------|
| **[alb](./alb/)** | Application Load Balancer, target groups, listeners |
| **[elb](./elb/)** | Classic Elastic Load Balancer |
| **[cloudfront](./cloudfront/)** | CloudFront distributions |
| **[global-accelerator](./global-accelerator/)** | Global Accelerator + listeners / endpoint groups |
| **[apigateway-v2](./apigateway-v2/)** | API Gateway HTTP APIs (v2) |
| **[transit-gateway](./transit-gateway/)** | Transit Gateway + VPC attachments |
| **[vpn-gateway](./vpn-gateway/)** | VPN / customer gateways + connections |
| **[network-firewall](./network-firewall/)** | Network Firewall + policies |
| **[wafv2](./wafv2/)** | WAFv2 web ACLs (+ optional IP sets) |

### Data & messaging

| Module | Description |
|--------|-------------|
| **[s3](./s3/)** | Private encrypted buckets (map API) |
| **[rds](./rds/)** | PostgreSQL/MySQL/MariaDB with secure defaults |
| **[rds-aurora](./rds-aurora/)** | Aurora clusters (+ optional Serverless v2) |
| **[rds-proxy](./rds-proxy/)** | RDS Proxy |
| **[dynamodb](./dynamodb/)** | DynamoDB tables (PITR + encryption on) |
| **[elasticache](./elasticache/)** | ElastiCache Redis replication groups / Memcached |
| **[elasticache-acl-user](./elasticache-acl-user/)** | ElastiCache ACL users added to an existing replication group's user group |
| **[memory-db](./memory-db/)** | MemoryDB for Redis |
| **[redshift](./redshift/)** | Redshift clusters |
| **[opensearch](./opensearch/)** | OpenSearch domains |
| **[msk](./msk/)** | Managed Streaming for Kafka |
| **[efs](./efs/)** | EFS file systems + mount targets |
| **[fsx](./fsx/)** | FSx for Lustre |
| **[sqs](./sqs/)** | SQS queues (+ optional DLQ) |
| **[sns](./sns/)** | SNS topics + subscriptions |
| **[eventbridge](./eventbridge/)** | EventBridge buses, rules, targets |
| **[step-functions](./step-functions/)** | Step Functions state machines |
| **[dms](./dms/)** | DMS replication instances + endpoints |

### IAM suite

| Module | Description |
|--------|-------------|
| **[iam-account](./iam-account/)** | Account alias + password policy |
| **[iam-user](./iam-user/)** | IAM users (no access keys by default) |
| **[iam-group](./iam-group/)** | Groups + memberships + policies |
| **[iam-role](./iam-role/)** | Roles (+ trust helpers: services / principals / GitHub OIDC) |
| **[iam-policy](./iam-policy/)** | Customer managed policies |
| **[iam-oidc-provider](./iam-oidc-provider/)** | OIDC identity providers |

### Security & ops

| Module | Description |
|--------|-------------|
| **[kms](./kms/)** | Customer managed keys (rotation on) |
| **[secrets-manager](./secrets-manager/)** | Secrets (inject values via CI, not git) |
| **[ssm-parameter](./ssm-parameter/)** | SSM Parameter Store |
| **[cloudwatch](./cloudwatch/)** | Log groups + metric alarms |
| **[notify-slack](./notify-slack/)** | SNS → Lambda → Slack webhook notifications |
| **[datadog-forwarders](./datadog-forwarders/)** | Datadog log forwarder (stub or official zip) |
| **[ecr](./ecr/)** | Container registries (immutable + scan-on-push) |
| **[appconfig](./appconfig/)** | AppConfig applications / profiles / hosted config |
| **[appsync](./appsync/)** | AppSync GraphQL APIs + datasources |
| **[managed-service-prometheus](./managed-service-prometheus/)** | Amazon Managed Prometheus workspaces |
| **[managed-service-grafana](./managed-service-grafana/)** | Amazon Managed Grafana workspaces |
| **[solutions](./solutions/)** | CloudWatch log retention manager (Lambda + schedule) |
| **[pricing](./pricing/)** | AWS Pricing API cost estimates (us-east-1) |

Standards: **[GEMINI.md](./GEMINI.md)**. Pre-release review: **[docs/REVIEW_REPORT.md](./docs/REVIEW_REPORT.md)**.

## Intentionally not mirrored

| Upstream | Reason |
|----------|--------|
| `customer-gateway` | Covered by `vpn-gateway` |
| `ebs-optimized`, `s3-object` | Archived upstream |
| `.github`, `meta`, `atlantis-demo` | Org meta / demo repos |

## Quick Start

```bash
cp .env.sh.example .env.sh && source .env.sh
export TF_CLI_CONFIG_FILE="$(pwd)/.terraformrc"
mkdir -p ~/.terraform.d/plugin-cache

make help
make fmt validate-modules docs
```

### Run an example with infra-cli

Install `infra` from the adjacent infra-cli checkout, or use an existing
installation with the `tf` and `tg` commands.

```bash
pipx install --editable '../infra-cli[server]'
infra --version
```

From the repository root, configure the example variables and review its plan
before running apply. If you sourced `.env.sh` above, enable the interactive
approval prompt with `TF_INPUT=true` for this apply.

```bash
infra tf init -s ./tfstate/examples/basic
infra tf plan -s ./tfstate/examples/basic
TF_INPUT=true infra tf apply -s ./tfstate/examples/basic
```

After configuring `terragrunt/dev/personal/account.hcl`, preview the VPC unit.

```bash
infra tg plan -s ./terragrunt/dev/personal/us-east-1/vpc
```

Use `-s .` when already in the example directory. Put native options and
positional arguments after `--`, as in `infra tf plan -s . -- -out=tfplan`.

### Switch between SSH and local module sources

Examples use the GitHub SSH source by default and require GitHub SSH access.
For a local checkout, comment the active `source` and uncomment the adjacent
local `source`. Then rerun `infra tf init -s .` or `infra tg init -s .` from the
example directory. Terragrunt source paths are relative to its configuration
via the enclosing `root.hcl`. Adjust the commented paths if you copy a template
to a different repository layout. Remote sources are pinned to the merged commit used for this change. Update the SHA
after reviewing a release. CI selects the local sources in its checkout so example
validation, lint and mock tests exercise the changes under review without GitHub
SSH credentials.

## Prerequisites

- Terraform `>= 1.16`
- AWS provider `~> 6.68`
- AWS CLI (SSO recommended)
- Optional: Terragrunt `>= 0.55`, tflint, tfsec, terraform-docs

## Quality Gate

```bash
make quality          # fmt + docs + validate-modules
make install-hooks    # enable .githooks pre-commit (runs make quality)
make pre-commit       # quality + lint
make ci
```

After Terraform edits, Cursor hooks (`.cursor/hooks.json`) auto-fmt/docs; agent `stop` runs the full quality gate. Git pre-commit does the same before commit.

CI: [.github/workflows/ci.yml](./.github/workflows/ci.yml)

## Hard Rules

1. Modules never configure `provider "aws"`.
2. Every module ships `examples/basic` and `examples/complete`.
3. Secure-by-default; no world-open SG defaults unless explicitly public.
4. Commit `make docs` output (inject markers).

## License

Apache License 2.0 — see [LICENSE](./LICENSE) and [NOTICE](./NOTICE).

- Copyright © 2025–2026 Youqing Han
- Independent of the community `terraform-aws-modules` GitHub organization
- Do not copy upstream module source/docs verbatim; keep original APIs and prose in this repo
- `datadog-forwarders` stub is original; official Datadog packages remain under Datadog’s terms
