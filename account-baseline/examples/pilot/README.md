# mgmt 和 STG 账号试点

当前仓库未包含既定的 12 账号清单。随附样例以 mgmt、identity、Security/logs、Security/sec、两个平台账号、sandbox、两个 STG 和三个 PRD 账号补齐参考清单，部署时用已批准的真实清单替换。

1. 先用 [单账号 tfstate 示例](../../../tfstate/examples/single-account/) 引导 backend。将 `pilot_backend` 输出配置到本目录的 S3 backend，使用已授权短期会话。在已有组织中从 Organizations 管理账号执行，默认以数据源接管组织。若为新的单账号，先确认 AWS 账号将成为 mgmt，再显式开启 `manage_organization`。
2. 填写实际管理账号 ID、alias、短期会话源角色及经批准的工作权限。首次试点先部署 mgmt、OU 和 STG SCP，待挂载验证后仅向 `member_emails` 提供 `app-stg`。现有 STG 账号先导入。计划包含 OU、STG 账号、STG SCP 和 mgmt alias/角色。先审核 SCP 的继承，再由获批操作员部署。
3. 日常管理改用带显式拒绝的组织操作角色。mgmt bootstrap 权限和其他可操作的 mgmt 角色同样需施加限制并保留审批过的恢复入口。SCP 即使挂到根也不会约束管理账号。试点通过后按部署窗口把同一 SCP 增加到批准的其他成员 OU。审计已存在的 IAM 用户和长期密钥，按 [退役流程](../../../tfstate/README.md) 处理。
4. 通过 Identity Center 或已有的受控短期角色进入 STG，在 `settings` root 用 STG 的账号 ID 建立 baseline。给此 root 单独的 state key 和对应短期角色策略。验收两个账号的 alias，验证 N. Virginia 已默认启用，按需求启用 Taipei 并等状态稳定。
5. 在隔离试点使用获授权的短期测试角色评估 IAM 拒绝。验证 STG 的 SCP 拒绝 `iam:CreateUser`、`iam:CreateLoginProfile` 和 `iam:CreateAccessKey`，验证管理角色对应内联策略同样拒绝这些动作。已有环境使用经批准的 canary 和 CloudTrail 核对实际拒绝来源。账户移出及关闭用策略评审和 plan 删除保护验证，禁止调用真实移出或关闭操作。
