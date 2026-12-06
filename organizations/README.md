# AWS Organizations

默认读取现有组织。账号、OU 和策略列表支持 `key`。省略时沿用 `name` 作为实例地址，现有按名称索引的输出继续可用。新配置应固定逻辑键，改显示名时保留键。账号改名需要管理账号角色具有 `account:PutAccountName`，并按 AWS Account Management 要求启用可信访问。

通过 `parent_key` 关联模块内的 OU，或通过 `parent_id` 指向已有外部 OU。模块支持两层逻辑 OU，例如 `Workloads/STG` 和 `Workloads/PRD`。上层 OU 沿用 `ous` 地址，下层使用 `children`。更深层级可由独立配置按已知父级 ID 管理。

```hcl
organizational_units = [
  { key = "workloads", name = "Workloads" },
  { key = "stg", name = "STG", parent_key = "workloads" },
  { key = "prd", name = "PRD", parent_key = "workloads" },
]
```

策略缺省或空 `targets` 只创建策略。显式设置 `attach_to_root = true` 才可挂到根。对同轮创建的资源使用 `ou_targets = { staging = "stg" }` 或 `account_targets = { pilot = "app-stg" }`。映射左侧是稳定挂载键，右侧是模块内资源键。外部目标使用 `id_targets = { audit = "123456789012" }`。已有显式、计划期已知的非根 ID 列表 `targets` 保留原地址。同一策略的同一目标应只声明一次。

## 导入与迁移

先暂停写入并安全备份 state，使用管理账号的短期角色。将真实名称、账号邮箱、现有父级和对应逻辑键写入配置。以下命令以调用方的 `module.organizations` 为例。

```sh
infra tf import -s . -- 'module.organizations.aws_organizations_organization.this[0]' o-example1234
infra tf import -s . -- 'module.organizations.aws_organizations_organizational_unit.ous["workloads"]' ou-abcd-11111111
infra tf import -s . -- 'module.organizations.aws_organizations_organizational_unit.children["stg"]' ou-abcd-22222222
infra tf import -s . -- 'module.organizations.aws_organizations_account.accounts["app-stg"]' 111122223333
```

组织自身的 import 仅用于选择 `manage_organization = true` 的调用方。现有组织默认通过 data source 读取。新建组织时，用预定的管理账号短期会话显式启用该选项。委派和可信访问按服务的引导流程配置。导入 OU 和账号后检查首次计划，确认现有资源没有创建、替换或移动。管理账号本身通过 `master_account_id` 引用。

存量资源改键、已有嵌套 OU 改用 `parent_key`，或旧隐式根挂载改显式挂载时，先添加调用方 `moved` 块，或在独占维护窗口运行对应 `infra tf state -s . -- mv`。例子使用旧账号键 `Pilot`、旧 OU 键 `STG` 和策略键 `Guardrail`。

```sh
infra tf state -s . -- mv 'module.organizations.aws_organizations_account.accounts["Pilot"]' 'module.organizations.aws_organizations_account.accounts["app-stg"]'
infra tf state -s . -- mv 'module.organizations.aws_organizations_organizational_unit.ous["STG"]' 'module.organizations.aws_organizations_organizational_unit.children["stg"]'
infra tf state -s . -- mv 'module.organizations.aws_organizations_policy_attachment.scp_attachments["Guardrail-r-abcd"]' 'module.organizations.aws_organizations_policy_attachment.scp_attachments["[\"Guardrail\",\"root\"]"]'
```

策略改键时还要移动 `scps` 实例和所有关联 attachment。可从 `infra tf state -s . -- list` 获取实际旧地址。保留每个既有根限制时，先显式声明并迁移挂载地址，再检查计划。若要解除既有根限制，将解除作为单独变更评审。已有挂载迁移到逻辑 OU 键时，新实例键为 `jsonencode([策略键, "ou", 挂载键])`。只有状态地址变动且 AWS 目标一致时，计划才应显示移动而无需解绑。

## 账号移出审批

账号设置 `prevent_destroy`，`close_on_deletion = true` 会被拒绝。日常部署角色应在角色策略或 permissions boundary 中显式拒绝 `organizations:RemoveAccountFromOrganization`、`organizations:CloseAccount` 和 `organizations:DeleteOrganization`。管理账号的角色示例见 [账号基线试点](../account-baseline/examples/pilot/)。

移出前由组织管理员与账号所有者审批账号 ID、独立付款和登录能力、服务与 Control Tower 依赖、日志归属和回滚计划。审批后由单独的维护角色执行 AWS Organizations 移出操作。使用备份 state，在同一维护窗口同步移除对应 Terraform 配置与 state 绑定并复核无创建或删除。可先通过调用方 `removed`（`destroy = false`，适用于整条资源地址）或受控 `infra tf state -s . -- rm` 解管指定实例。删除整段 module 配置会绕过模块内生命周期保护，因此日常 AWS 角色的拒绝权限必不可少。账号关闭独立于移出审批。

## SCP 发布顺序

先将新 SCP 附加到非生产试点 OU，验证部署、审计和应急角色所需操作，再逐步扩展。组织根的策略会继承到下级成员账号。根级变更需要单独审查生效范围和回滚路径，并保留管理账号的应急访问能力。[AWS SCP 指南](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html)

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
| [aws_organizations_account.accounts](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_account) | resource |
| [aws_organizations_organization.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_organization) | resource |
| [aws_organizations_organizational_unit.children](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_organizational_unit) | resource |
| [aws_organizations_organizational_unit.ous](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_organizational_unit) | resource |
| [aws_organizations_policy.scps](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_policy) | resource |
| [aws_organizations_policy_attachment.scp_attachments](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_policy_attachment) | resource |
| [aws_organizations_organization.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/organizations_organization) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_accounts"></a> [accounts](#input\_accounts) | List of AWS accounts to create | <pre>list(object({<br/>    key                        = optional(string)<br/>    parent_key                 = optional(string)<br/>    name                       = string<br/>    email                      = string<br/>    parent_id                  = optional(string, null)<br/>    iam_user_access_to_billing = optional(string, "ALLOW")<br/>    role_name                  = optional(string, "OrganizationAccountAccessRole")<br/>    close_on_deletion          = optional(bool, false)<br/>    tags                       = optional(map(string), {})<br/>  }))</pre> | `[]` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (dev, test, stg, prod) | `string` | n/a | yes |
| <a name="input_manage_organization"></a> [manage\_organization](#input\_manage\_organization) | Create or import the organization itself. The default reads the existing organization. | `bool` | `false` | no |
| <a name="input_organizational_units"></a> [organizational\_units](#input\_organizational\_units) | List of organizational units (OUs) to create | <pre>list(object({<br/>    key        = optional(string)<br/>    parent_key = optional(string)<br/>    name       = string<br/>    parent_id  = optional(string, null)<br/>    tags       = optional(map(string), {})<br/>  }))</pre> | `[]` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name used in default tags | `string` | n/a | yes |
| <a name="input_service_control_policies"></a> [service\_control\_policies](#input\_service\_control\_policies) | List of service control policies (SCPs) to create and attach | <pre>list(object({<br/>    key             = optional(string)<br/>    attach_to_root  = optional(bool, false)<br/>    ou_targets      = optional(map(string), {})<br/>    account_targets = optional(map(string), {})<br/>    id_targets      = optional(map(string), {})<br/>    name            = string<br/>    description     = optional(string, "")<br/>    content         = string<br/>    type            = optional(string, "SERVICE_CONTROL_POLICY")<br/>    targets         = optional(list(string), [])<br/>  }))</pre> | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags merged into all organization resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_accounts"></a> [accounts](#output\_accounts) | Created AWS accounts |
| <a name="output_master_account_email"></a> [master\_account\_email](#output\_master\_account\_email) | AWS Organizations master account email |
| <a name="output_master_account_id"></a> [master\_account\_id](#output\_master\_account\_id) | AWS Organizations master account ID |
| <a name="output_organization_arn"></a> [organization\_arn](#output\_organization\_arn) | AWS Organizations organization ARN |
| <a name="output_organization_id"></a> [organization\_id](#output\_organization\_id) | AWS Organizations organization ID |
| <a name="output_organizational_units"></a> [organizational\_units](#output\_organizational\_units) | Created organizational units |
| <a name="output_root_id"></a> [root\_id](#output\_root\_id) | Organization root ID |
| <a name="output_service_control_policies"></a> [service\_control\_policies](#output\_service\_control\_policies) | Created service control policies |
<!-- END_TF_DOCS -->
