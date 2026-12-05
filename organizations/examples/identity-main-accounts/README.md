# Identity Center 与目标账号

本示例的 Organizations root 可配置已有或新建的 identity、main 成员账户。已有账号先按 [Organizations 导入说明](../../README.md) 接管。组织级 IAM Identity Center 启用、目录选择及首次分配参见 [引导示例](../../../identity-center/examples/organization/)。

identity 账号用于组织 IAM Identity Center 委派管理。员工在门户直接选择目标账号及 Permission Set 并获得该账号的 AWSReservedSSO 入口角色。日常访问由 Permission Set 约束。

若审批要求将少数操作隔离到自定义角色，在目标账号的 `main-account` 配置指定的 `team_roles`（默认空），并在获批 Permission Set 中仅允许 AssumeRole 到对应角色 ARN。信任策略使用目标账号 Principal，并以 `aws:PrincipalArn` 约束同账号的具体 Permission Set 角色路径。该账号以 provider `allowed_account_ids` 验证。允许场景使用获批 SSO profile，拒绝场景使用同账号另一 Permission Set 或另一账号的同名 Permission Set。

旧跳转角色的使用者先切换并验证目标账号直接访问。审批后用旧配置退役旧角色及策略，或在迁移窗口明确导入同名自定义角色到 `module.operations.aws_iam_role.this["团队键"]` 并先更新信任和迁移关联策略。旧版 identity 子配置已经移除。升级前应保留独立旧目录及 state 备份，审核任何旧角色/策略删除，避免中断依赖。
