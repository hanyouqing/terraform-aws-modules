# Private EC2 production workloads

Deploy GitLab Community Edition, GitLab Runner, Vault Community and JumpServer
Community on existing AWS infrastructure. The module provisions private EC2
instances, attaches supplied EBS volumes, and optionally registers instances
with existing ALB or NLB target groups. Existing VPCs, load balancers, security
groups, DNS, data services and instance profiles are owned by the caller.

| Workload | EC2 topology | Existing dependencies |
|---|---|---|
| GitLab CE | Two or more Rails and Sidekiq nodes, three or more Praefect and Gitaly nodes, and two or more Runner managers | GitLab and Praefect PostgreSQL databases, Redis, object storage, internal web and Praefect load balancing, isolated Runner worker pools |
| Vault Community | Five or more odd-numbered Raft members. The module checks that any one AZ can be lost without losing quorum. | KMS key for auto-unseal, listener certificates, five or more dedicated encrypted EBS volumes, internal Vault API endpoint |
| JumpServer Community | Two or more application nodes across AZs | External PostgreSQL or supported database, Redis, shared recording storage, and internal WebSocket/protocol load balancing |

GitLab CE can run Gitaly Cluster (Praefect). Commercial vendor support for
Praefect requires a paid GitLab tier. JumpServer's documented topology and
features vary by installed version and edition. Confirm multi-node operation
with the chosen Community release in staging. Vault Community is free for the
self-managed deployment described here. Current HashiCorp Vault releases are
source-available under the Business Source License. [GitLab Praefect](https://docs.gitlab.com/administration/gitaly/praefect/) · [JumpServer topologies](https://www.jumpserver.com/docs/operations/deployment-topologies) · [Vault license](https://github.com/hashicorp/vault/blob/main/LICENSE)

## Network and external services

- Pass `network = module.vpc` when the module exposes `vpc_id` and
  `private_subnet_ids_map`. Existing subnets can also be passed as a
  name-to-ID map. Alternatively, pass `vpc_remote_state` with the S3 backend
  settings. Its reader needs access to the complete state object. Use direct
  inputs when the deployment role should only see network identifiers.
- Map each node to a private subnet using `subnet_key`. Use existing,
  role-specific security groups and SSM Session Manager. Restrict Vault 8200
  to API clients and peers and 8201 to Vault peers. Restrict Gitaly and Praefect
  traffic to GitLab roles. Allow internal target groups to reach only their
  assigned listener ports. Runner workers should have no access to deployment
  credentials or management networks.
- Set `application_endpoints.gitlab` and/or `application_endpoints.jumpserver`
  to the existing database writer and Redis primary endpoints. Use Amazon RDS
  Multi-AZ and ElastiCache with Multi-AZ failover, or stable private endpoints
  for independently operated HA database and Redis clusters. Configure
  authentication, TLS mode and trusted CAs in the native app configuration.
  Keep Praefect's separate database endpoint in its native configuration.
  JumpServer expects a supported Redis topology such as a primary endpoint or
  Sentinel. Configure Sentinel in the native file when using it.
- For incoming traffic, pass a per-node `target_groups` map of existing
  instance-mode target group ARNs in the same VPC. Use private load balancers.
  Keep target tracking, health checks, TLS and listener rules on the caller's
  load balancers. Use GitLab's readiness endpoint, JumpServer's
  `/api/health/` with the required host header, and Vault's
  `/v1/sys/health` with explicit standby and sealed-node response handling.
- Give each Vault and Gitaly node a stable private IP and a preformatted,
  dedicated, encrypted single-attach EBS data volume in its own AZ. Use Nitro
  instances and a filesystem that can mount by UUID. The module attaches
  volumes without formatting them. The volumes remain caller-owned across
  EC2 replacements.

## Images and bootstrap configuration

Use pinned, role-specific AMIs with cloud-init, AWS CLI v2, `jq`, and the
required software already installed from a verified upstream release. Bake
operating system updates, the trusted CA chain, and SSM access into the
images. Keep application services stopped in the image. Remove all source
instance credentials, instance identities, and seeded application data.

Each node receives just the Secrets Manager ARN and non-secret configuration
in user data. Store the following JSON objects outside Terraform. The instance
profile needs `secretsmanager:GetSecretValue` for its specific ARN and
`kms:Decrypt` on the applicable customer-managed secret key. Deny read access
from Runner workers. Bootstrap materializes root-only native config on the
instance. Native config files control software execution and should only be
writable by the deployment operators.

| Roles | JSON fields | AMI prerequisites |
|---|---|---|
| `gitlab_app`, `gitlab_sidekiq`, `gitlab_gitaly`, `gitlab_praefect` | `gitlab_rb` and `gitlab_secrets_json`, both file contents encoded as JSON strings | GitLab CE Linux package and `gitlab-ctl`. Include role-specific trusted TLS material and disable unused components. |
| `gitlab_runner` | `runner_toml`, the complete file as a JSON string | GitLab Runner, AWS Fleeting plugin, and enabled prerequisites for the chosen executor. |
| `jumpserver` | `jumpserver_config`, the complete `config.txt` as a JSON string | Pinned Community installer at `/opt/jumpserver`, Docker Compose, and the installer already prepared against the chosen external topology. Run the upstream database initialization once before expanding the application pool. |
| `vault` | `tls_cert`, `tls_key`, `tls_ca`, as PEM strings | Vault package at `/usr/bin/vault` and the vendor `vault.service`. Disable swap. Issue one certificate per node with the shared TLS server name and the SANs needed for private node and client endpoints. |

### GitLab CE and Runner

1. Prepare PostgreSQL databases for Rails and Praefect, TLS-enabled Redis,
   object storage buckets, and internal DNS and load balancing.
2. Configure each role using the Linux package reference architecture. All
   Rails and Sidekiq nodes must share the same `gitlab-secrets.json`. Put
   repository data under the mounted Gitaly data path
   `/var/opt/gitlab/git-data`. Point Rails and Sidekiq at the Praefect virtual
   storage and configure the same Gitaly/Praefect authentication tokens on
   their respective clients. Define database migrations on one designated
   Rails node and one designated Praefect node only. Stage readiness and
   migrations before allowing client traffic.
3. Create a Runner authentication token for each manager. Store the tokens
   inside separate `runner_toml` secrets. Use a distinct externally managed
   worker Auto Scaling group per Fleeting manager. [GitLab autoscaler configuration](https://docs.gitlab.com/runner/runner_autoscale/gitlab-runner-autoscaler/)
   Scope manager IAM to its own worker fleet. Set one job per ephemeral worker
   and use a separate worker role and security group. Verify a pipeline on
   each manager before enabling production tags.
4. Test a repository clone and push while failing over an application node
   and one Gitaly node. Use the GitLab/Praefect application-supported backup
   and coordinated restore procedure. [GitLab Linux package reference](https://docs.gitlab.com/administration/reference_architectures/3k_users/)

### Vault Community

Vault listens on TLS and uses static Raft retry-join private addresses. Every
instance profile needs `kms:Encrypt`, `kms:Decrypt` and
`kms:DescribeKey` on the same dedicated seal key. Use a separate IAM role for
backup operations. Initialize exactly one node via the secure operator
workflow and escrow recovery shares outside Terraform. Verify the other
nodes join with `vault operator raft list-peers`. Enable audit devices,
schedule and export encrypted Raft snapshots, and test restoring in an
isolated environment. Replace one node at a time. Preserve its existing
volume for same-node replacement, or remove the lost peer and join a new
node with an empty volume under the operational recovery procedure. [Vault
AWS deployment](https://developer.hashicorp.com/vault/docs/deploy/aws/run) ·
[Vault Raft configuration](https://developer.hashicorp.com/vault/docs/configuration/storage/raft)

### JumpServer Community

Configure a shared `SECRET_KEY` and `BOOTSTRAP_TOKEN`, an external database
and Redis, and shared recording storage. Use release-appropriate TLS and
secure cookie settings. Prepare storage mounts in the AMI before the app
starts, or configure the existing object storage service. Expose the UI
only after initial administrator setup through a restricted management path.
Verify preservation of audit records and recordings after node failover.
Apply listener-specific health checks for HTTPS and any enabled protocols.
[JumpServer configuration](https://www.jumpserver.com/docs/operations/configuration)

## Operating the deployment

Bootstrap runs once on a new instance. Applying a new secret ARN or changing
a version in Secrets Manager will not automatically reconfigure a running
instance. Roll out configuration or AMI updates in validated batches and
verify service health between changes. A node can be provisioned with
`bootstrap = false` for staged installation. To run bootstrap afterward,
replace it in a controlled rollout or run the equivalent bootstrap through
your approved host management workflow. EC2 termination protection defaults
to enabled. Turn it off for only the intended node before a planned
replacement. Keep data volume identities and addresses stable for
stateful replacements.

The repository tests the infrastructure plan with mocked AWS providers. Before
production use, rehearse node and AZ failures, Git repository restore, Vault
snapshot restore, JumpServer recordings and CI execution in a staging account.
