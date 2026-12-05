# IAM Identity Center

管理已有 Organizations 实例的组、Permission Set、内联策略、AWS 托管策略、客户托管策略引用及组到账号的分配。AWS provider 使用组织实例所在 Region。本地组由 Terraform 创建或导入。外部组使用 IdP 同步后的 Identity Store GroupId。客户托管策略须在每个目标账号以相同 name 和 path 提前部署。

[组织引导与准入验收](examples/organization/)

账号首次分配可以和 Permission Set 在同轮计划生成。已有资源在匹配配置后先导入，用稳定逻辑键保留地址。以下标识顺序适用于 AWS provider 6.68.0。

- 组 `module.identity_center.aws_identitystore_group.local["ops"]` 使用 `IDENTITY_STORE_ID/GROUP_ID`。
- Permission Set `module.identity_center.aws_ssoadmin_permission_set.this["ops"]` 使用 `PERMISSION_SET_ARN,INSTANCE_ARN`。
- 分配 `module.identity_center.aws_ssoadmin_account_assignment.this["ops-stg"]` 使用 `GROUP_ID,GROUP,ACCOUNT_ID,AWS_ACCOUNT,PERMISSION_SET_ARN,INSTANCE_ARN`。

[AWS provider 账号分配导入](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/ssoadmin_account_assignment)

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
| [aws_identitystore_group.local](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/identitystore_group) | resource |
| [aws_ssoadmin_account_assignment.this](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/ssoadmin_account_assignment) | resource |
| [aws_ssoadmin_customer_managed_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/ssoadmin_customer_managed_policy_attachment) | resource |
| [aws_ssoadmin_managed_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/ssoadmin_managed_policy_attachment) | resource |
| [aws_ssoadmin_permission_set.this](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/ssoadmin_permission_set) | resource |
| [aws_ssoadmin_permission_set_inline_policy.this](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/ssoadmin_permission_set_inline_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_assignments"></a> [assignments](#input\_assignments) | Group-to-account assignments with configuration-defined keys | <pre>map(object({<br/>    group_key          = string<br/>    permission_set_key = string<br/>    account_id         = string<br/>  }))</pre> | `{}` | no |
| <a name="input_directory_type"></a> [directory\_type](#input\_directory\_type) | LOCAL for Identity Center groups or EXTERNAL for IdP-managed groups | `string` | n/a | yes |
| <a name="input_groups"></a> [groups](#input\_groups) | Stable group keys mapped to local display names or externally synced group IDs | <pre>map(object({<br/>    display_name = optional(string)<br/>    external_id  = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_identity_store_id"></a> [identity\_store\_id](#input\_identity\_store\_id) | Identity store ID belonging to the provided instance | `string` | n/a | yes |
| <a name="input_instance_arn"></a> [instance\_arn](#input\_instance\_arn) | ARN of the existing organization IAM Identity Center instance | `string` | n/a | yes |
| <a name="input_permission_sets"></a> [permission\_sets](#input\_permission\_sets) | Permission sets and their inline, AWS managed and customer managed policies | <pre>map(object({<br/>    name                = string<br/>    description         = optional(string)<br/>    session_duration    = optional(string, "PT1H")<br/>    inline_policy       = optional(string)<br/>    managed_policy_arns = optional(map(string), {})<br/>    customer_managed_policies = optional(map(object({<br/>      name = string<br/>      path = optional(string, "/")<br/>    })), {})<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_group_ids"></a> [group\_ids](#output\_group\_ids) | Local or synchronized Identity Store group IDs by key |
| <a name="output_permission_set_arns"></a> [permission\_set\_arns](#output\_permission\_set\_arns) | Permission set ARNs by logical key |
<!-- END_TF_DOCS -->
