# Terraform state

为 S3 远程状态提供 bucket 和按对象键授权的 IAM 策略。默认启用 S3 lockfile，DynamoDB 用于过渡期。使用已有 IAM Identity Center 或短期角色。建议从 [单账号 bootstrap 示例](examples/single-account/) 开始。

Terragrunt 的账号配置可设置 `state_region`、`state_kms_arn`，并通过 `state_role_arns` 将每个完整对象键映射到其短期 backend 角色 ARN。角色建议使用 `backend_access_policies` 为对应对象键生成的策略。已有 backend 先按下方双锁流程迁移。

## DynamoDB 迁移

1. 冻结 backend 自动化变更，盘点操作员、CI、Terragrunt 和所有 workspace。备份各 state、S3 version ID、配置和现有 table 名。旧模块升级前传入 `enable_dynamodb_lock = true` 及现有 table 名，保留 bucket 默认管理路径。模块的 `moved` 块迁移 bucket 及 table 的 state 地址。
2. 升级全部客户端并授予精确 state key 和 `.tflock` 权限。需要双锁的角色用输出中的 DynamoDB 权限。为已纳管的 Terragrunt 账号显式保留 `state_lock_table`（示例读取 `TF_BACKEND_DYNAMODB_TABLE`），同时启用 `use_lockfile`。保持 bucket、region、key 和 workspace 前缀一致。只更新锁配置时执行 `infra tf init -s . -- -reconfigure`，Terragrunt 使用相应的 `infra tg init -s . -- -reconfigure`。
3. 在测试 key 上验证新客户端同时竞争 S3、DynamoDB 锁，确认旧客户端仍会被 DynamoDB 锁阻止。对每种实际执行方式确认 state lineage、serial、S3 版本和可正常读取的 plan。
4. 确认所有客户端都用双锁后，冻结写入并逐一移除 backend 的 `dynamodb_table`，重新初始化，同时保留表。解冻后复测 S3 锁竞争。回滚时冻结写入，再统一恢复双锁。确认旧客户端无法写入、观察期通过且批准退役后，先备份并受控解管 table（`infra tf state -s . -- rm 'module.tfstate.aws_dynamodb_table.terraform_state_lock[0]'`），再关闭模块选项并由维护角色删除 AWS 表。若 table 仍服务其他 backend 或 workspace，继续保留。

## 存量 backend 切换

保持已有 bucket 的管理配置时，保留 `state_bucket = null`。只有已由其他配置管理的 bucket 才传入 `state_bucket`。若同一 bucket 需要换 Terraform 所有者，先备份两个 state，规划 bucket 及其版本控制、加密、public access block、ownership、lifecycle 和 bucket policy 的地址迁移。先在隔离环境演练，维护窗口中保持单一写入者，并确认两边计划均没有 bucket 或附件删除。该所有权迁移与 Terraform state 文件迁移分别审批。

确需更换 backend bucket、Region 或 key 时，冻结相关 root 的写入，记录源及目标 backend 配置，逐个 workspace 备份 state 并核验目标加密、权限、版本控制与锁。使用获批短期角色运行 `infra tf init -s . -- -migrate-state`，核对目标 state 的 lineage、serial、地址清单及空变更计划，再切换所有写入者。源 state 保持只读以便回退。若切换后已有目标写入，回退前先冻结并核对最新 state，避免回退到过期副本。

## 旧 IAM 凭证退役

先用旧版配置盘点 access key 的消费者和最近使用记录。在短期角色中部署并验证同等必需的访问，逐一替换流水线和本地配置，观察审计记录。经批准将旧 key 置为 inactive，在观察窗口内复测，再删除旧 key、内联权限及用户。旧调用方删除 `create_iam_user`、`create_iam_access_key` 和旧输出引用再升级。若资源仍在 state，升级计划中的 `removed` 块仅解除 Terraform 管理，原 AWS 凭证仍须按上述流程退役。旧 S3 版本、CI 工件和本地备份可能含历史密钥，按事件与保留策略限制访问和清理。

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.68 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.68.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_dynamodb_table.terraform_state_lock](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/dynamodb_table) | resource |
| [aws_s3_bucket.terraform_state](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_lifecycle_configuration.terraform_state](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_lifecycle_configuration) | resource |
| [aws_s3_bucket_ownership_controls.terraform_state](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_ownership_controls) | resource |
| [aws_s3_bucket_policy.terraform_state](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.terraform_state](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.terraform_state](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.terraform_state](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_bucket_name"></a> [bucket\_name](#input\_bucket\_name) | S3 bucket name for Terraform state. Defaults to '{project}-terraform-state-{environment}' | `string` | `null` | no |
| <a name="input_code"></a> [code](#input\_code) | Code repository and path tag (e.g. 'reponame:path/to/tfstate') | `string` | `null` | no |
| <a name="input_dynamodb_table_name"></a> [dynamodb\_table\_name](#input\_dynamodb\_table\_name) | DynamoDB table name for state locking. Defaults to '{project}-terraform-state-lock-{environment}' | `string` | `null` | no |
| <a name="input_enable_dynamodb_lock"></a> [enable\_dynamodb\_lock](#input\_enable\_dynamodb\_lock) | Keep a DynamoDB table for migration or legacy clients. | `bool` | `false` | no |
| <a name="input_enable_lifecycle_rule"></a> [enable\_lifecycle\_rule](#input\_enable\_lifecycle\_rule) | Enable lifecycle rule for non-current object versions | `bool` | `true` | no |
| <a name="input_enable_public_access_block"></a> [enable\_public\_access\_block](#input\_enable\_public\_access\_block) | Enable S3 public access block (all four settings) | `bool` | `true` | no |
| <a name="input_enable_server_side_encryption"></a> [enable\_server\_side\_encryption](#input\_enable\_server\_side\_encryption) | Enable server-side encryption for S3 bucket | `bool` | `true` | no |
| <a name="input_enable_versioning"></a> [enable\_versioning](#input\_enable\_versioning) | Enable versioning for S3 bucket | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (dev, test, stg, prod) | `string` | n/a | yes |
| <a name="input_kms_key_id"></a> [kms\_key\_id](#input\_kms\_key\_id) | KMS key ID/ARN for encryption (required when sse\_algorithm is aws:kms) | `string` | `null` | no |
| <a name="input_noncurrent_version_expiration_days"></a> [noncurrent\_version\_expiration\_days](#input\_noncurrent\_version\_expiration\_days) | Days after which non-current versions are deleted | `number` | `90` | no |
| <a name="input_owner"></a> [owner](#input\_owner) | Owner tag for resources | `string` | `null` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | AWS region for the state bucket and lock table | `string` | `"us-east-1"` | no |
| <a name="input_sse_algorithm"></a> [sse\_algorithm](#input\_sse\_algorithm) | Server-side encryption algorithm (AES256 or aws:kms) | `string` | `"AES256"` | no |
| <a name="input_state_bucket"></a> [state\_bucket](#input\_state\_bucket) | Optional preconfigured versioned, encrypted private state bucket. Keep null for existing tfstate-managed buckets. | <pre>object({<br/>    name = string<br/>    arn  = string<br/>  })</pre> | `null` | no |
| <a name="input_state_keys"></a> [state\_keys](#input\_state\_keys) | Map of names to exact state object keys for generated backend role policies. Use the default Terraform workspace. | `map(string)` | <pre>{<br/>  "default": "terraform.tfstate"<br/>}</pre> | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_backend_access_policies"></a> [backend\_access\_policies](#output\_backend\_access\_policies) | IAM policy JSON per named state key for short-lived backend roles |
| <a name="output_backend_config"></a> [backend\_config](#output\_backend\_config) | Backend configuration for the default state object |
| <a name="output_dynamodb_table_arn"></a> [dynamodb\_table\_arn](#output\_dynamodb\_table\_arn) | Legacy lock table ARN, when enabled |
| <a name="output_dynamodb_table_name"></a> [dynamodb\_table\_name](#output\_dynamodb\_table\_name) | Legacy lock table name, when enabled |
| <a name="output_s3_bucket_arn"></a> [s3\_bucket\_arn](#output\_s3\_bucket\_arn) | ARN of the S3 bucket for Terraform state |
| <a name="output_s3_bucket_name"></a> [s3\_bucket\_name](#output\_s3\_bucket\_name) | Name of the S3 bucket for Terraform state |
<!-- END_TF_DOCS -->
