# Account baseline

每个 AWS provider 实例面向一个账号。模块核对调用账号，管理 IAM alias 和显式启用 Taipei 的设置。N. Virginia `us-east-1` 默认启用；Taipei `ap-east-2` 需 opt-in。已纳管的 Taipei 不能通过删除 Terraform 配置隐式关闭。Console 的个人默认 Region、主题和语言由用户在 Console 设置。

[12 账号拓扑和 mgmt/STG 试点](examples/pilot/)

账号已有 alias 时将当前 alias 导入 `module.baseline.aws_iam_account_alias.this`。如果已启用 Taipei，在设置 `enable_taipei = true` 后用 `ap-east-2` 导入 `module.baseline.aws_account_region.taipei[0]`。配置目标账号的区域状态用 `aws account list-regions` 查验 `us-east-1` 为 `ENABLED_BY_DEFAULT`，`ap-east-2` 按预期为 `ENABLED`。

[Account Management 区域管理](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-regions.html)

在启用 Taipei 前，先核对短期会话的账号 ID 与该环境的账号清单，并审查会向新区域传播的 IAM 权限和区域级审计覆盖。维护窗口内按账号逐步启用。若要退出区域，先盘点并迁移其中的工作负载，再通过单独审批走 AWS Account Management 的停用流程。

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | = 6.68.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.68.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_account_region.taipei](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/account_region) | resource |
| [aws_iam_account_alias.this](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/iam_account_alias) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/data-sources/caller_identity) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_account_alias"></a> [account\_alias](#input\_account\_alias) | Globally unique IAM alias for this account | `string` | n/a | yes |
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | Expected account ID for the configured AWS provider | `string` | n/a | yes |
| <a name="input_enable_taipei"></a> [enable\_taipei](#input\_enable\_taipei) | Opt in to Asia Pacific (Taipei). Keep true once managed. | `bool` | `false` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_deny_long_term_credentials_policy"></a> [deny\_long\_term\_credentials\_policy](#output\_deny\_long\_term\_credentials\_policy) | Explicit deny JSON for member SCPs and management-account role inline policies |
<!-- END_TF_DOCS -->
