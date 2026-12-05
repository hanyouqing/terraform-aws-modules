# 现有组织级 IAM Identity Center

1. 在预定管理账号使用已授权的短期会话，在选定 Home Region 的 AWS 控制台启用 **组织实例**。需要时先在同一管理账号建立启用全部功能的 AWS Organizations。选择本地目录或外部 IdP，配置 MFA 或 IdP 条件访问及恢复入口。
2. 在管理账号手工建立首个 mgmt bootstrap Permission Set、管理员组及管理账号分配。用完整的新会话验证入口和恢复手段。管理账号分配只能在管理账号管理。组织管理员从 IAM Identity Center 控制台注册独立 identity 成员账号作为委派管理员，委派账号负责成员账号分配。
3. 从 `aws sso-admin list-instances --region <home-region>` 核对同一实例的 ARN 和 IdentityStoreId。外部 IdP 先经 SCIM 同步，并用 Identity Store 的实际 GroupId 填写 `stg_readers_group_id`。本地目录模式使用 `directory_type = "LOCAL"` 和组显示名，成员由 Identity Center 管理员管理。
4. 根据 [模块说明](../../README.md) 导入 Terraform 要接管的已有资源。mgmt bootstrap 在验证恢复入口后，可以由管理账号的独立 Terraform root 接管。成员账号示例以委派管理账号身份登录，再创建 STG 组分配和权限集。
5. 准入验收使用 STG readers 的新会话，门户直接显示 STG，执行 `aws ec2 describe-instances --profile stg-inventory` 成功。拒绝验收使用没有 STG assignment 的用户登录确认门户缺少 STG，并使用 readers 会话执行 `aws iam list-users` 验证权限集拒绝了超出清单读取的动作。仅在测试组织验收。

[AWS IAM Identity Center 组织实例与委派管理](https://docs.aws.amazon.com/singlesignon/latest/userguide/delegated-admin.html)
