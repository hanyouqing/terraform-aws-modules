# Control Tower

模块固定 AWS provider 6.68.0，管理 Landing Zone、OU baseline 和 controls。调用方提供 Home Region、受治理 Region、Landing Zone 版本与该版本的 manifest JSON。通过 Organizations 输出保持组织、管理账号和 OU 的对应关系。[STG 试点示例](examples/stg/)

Organizations 管理组织拓扑和已接管的账号状态。Control Tower 在该组织上管理治理资源。已有成员账号由 OU registration 或 enrollment 纳管。需要通过 Account Factory 交付的账号由 Account Factory 创建，再视所属工作流决定是否导入 Organizations state 进行拓扑管理。同一账号只保留一个创建方。Control Tower 所建 recorder、delivery channel、角色和 StackSet 由 Control Tower 管理。

已有 Landing Zone 使用 AWS provider 文档的 Landing Zone ID 导入 `module.control_tower.aws_controltower_landing_zone.this`，OU baseline 用 enabled baseline ARN，control 使用对应的 enabled control 导入标识。导入后检查当前 manifest 和 plan，先消除非预期差异。

[官方 manifest schema](https://docs.aws.amazon.com/controltower/latest/userguide/landing-zone-schemas.html)

[AWS provider Landing Zone 导入](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/controltower_landing_zone)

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
| [aws_controltower_baseline.this](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/controltower_baseline) | resource |
| [aws_controltower_control.this](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/controltower_control) | resource |
| [aws_controltower_landing_zone.this](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/controltower_landing_zone) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/data-sources/caller_identity) | data source |
| [aws_organizations_organization.current](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/data-sources/organizations_organization) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_controls"></a> [controls](#input\_controls) | Controls keyed by logical name and targeting the OU of an enabled baseline | <pre>map(object({<br/>    control_arn  = string<br/>    baseline_key = string<br/>    parameters   = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_governed_regions"></a> [governed\_regions](#input\_governed\_regions) | Regions managed by the landing zone, including the home Region | `set(string)` | n/a | yes |
| <a name="input_home_region"></a> [home\_region](#input\_home\_region) | Immutable Control Tower home Region | `string` | n/a | yes |
| <a name="input_landing_zone_version"></a> [landing\_zone\_version](#input\_landing\_zone\_version) | Control Tower landing zone version corresponding to manifest\_json | `string` | n/a | yes |
| <a name="input_management_account_id"></a> [management\_account\_id](#input\_management\_account\_id) | Organization management account ID that operates Control Tower | `string` | n/a | yes |
| <a name="input_manifest_json"></a> [manifest\_json](#input\_manifest\_json) | Version-specific Control Tower manifest JSON, including governedRegions | `string` | n/a | yes |
| <a name="input_organization_id"></a> [organization\_id](#input\_organization\_id) | ID of the existing organization managed by Organizations | `string` | n/a | yes |
| <a name="input_ou_baselines"></a> [ou\_baselines](#input\_ou\_baselines) | Enabled OU baselines keyed by logical enrollment name | <pre>map(object({<br/>    ou_arn       = string<br/>    baseline_arn = string<br/>    version      = string<br/>    parameters   = optional(map(string), {})<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_enabled_baseline_arns"></a> [enabled\_baseline\_arns](#output\_enabled\_baseline\_arns) | Enabled OU baseline ARNs by logical key |
| <a name="output_landing_zone_arn"></a> [landing\_zone\_arn](#output\_landing\_zone\_arn) | Control Tower landing zone ARN |
<!-- END_TF_DOCS -->
