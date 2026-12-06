# Terraform AWS 模块审查

基线为 `dee7b59`。范围包括仓库内 18 个根级 AWS 模块、Terraform networking stack、Terragrunt live 配置及 CI。验证使用 Terraform 1.16.5、AWS provider 6.68.0 和 Terragrunt 1.2.4。验证范围为静态检查、配置渲染和离线模拟。

| 编号 | 优先级 | 模块 | 问题和修复方向 | 状态 |
|---|---|---|---|---|
| A01 | P1 | EC2 | 可选字段为 null 时 try 不继承默认值，可能省略 IMDSv2 并清空加密设置。修正实例配置继承。 | 已修复 |
| A02 | P1 | EC2 | RHEL 8/9 查询实际返回 Amazon Linux。要求显式 AMI 或配置自定义查询。 | 已修复 |
| A03 | P1 | Terragrunt | EC2 声明了 VPC 依赖却未消费输出。接线并限制 mock 使用。 | 已修复 |
| A04 | P1 | Terragrunt / tfstate | tfstate unit 在创建 bucket 前依赖同一 bucket，且自定义后端名称未传给创建模块。加入明确的本地引导和迁移流程。 | 已改进，存量迁移待部署方执行 |
| A05 | P1 | Terraform networking stack | 缺少 S3 backend 声明，示例 backend 参数被忽略。声明后端、提供 VPC 输出并说明迁移。 | 已改进，存量迁移待部署方执行 |
| A06 | P1 | Secrets Manager | 现有 secret 值持久化到 state，且敏感值参与 for_each。新增 ephemeral/write-only 输入路径并保留旧接口的迁移能力。 | 已改进，存量迁移待部署方执行 |
| A07 | P2 | VPC | 显式子网列表少于 AZ 数量时产生下标错误，多余时被静默丢弃。增加输入校验。 | 已修复 |
| A08 | P2 | ECS | ECS Exec 的 OVERRIDE 模式没有目标日志配置。支持明确的 CloudWatch 日志组和校验。 | 已修复 |
| A09 | P2 | EKS | 可同时关闭公有和私有 API 端点。计划阶段拒绝该配置。 | 已修复 |
| A10 | P2 | RDS | 文档错误声称自管随机密码写入 Secrets Manager，固定的最终快照 ID 会在重建后冲突。更正文档并支持显式快照 ID。 | 已修复 |
| A11 | P2 | ALB | 侦听器引用未知目标组时产生下标错误，重复端口和截断后同名目标组未验证。 | 已修复 |
| A12 | P2 | S3 | 启用访问日志却未指定目标桶时静默跳过。 | 已修复 |
| A13 | P2 | IAM Role / SNS | 列表索引作为资源地址，调整顺序容易重建附件或订阅。提供可选稳定键，保留旧地址并记录 state 迁移方式。 | 已修复 |
| A14 | P2 | Identity Center / Control Tower | 不同逻辑键可以重复管理同一个分配或 OU baseline。拒绝重复组合。 | 已修复 |
| A15 | P3 | ECR / KMS / CloudWatch | 生命周期保留量、KMS 删除窗口及日志保留天数缺少完整输入验证。 | 已修复 |
| A16 | P3 | Account Baseline / Organizations | 已有错误账户保护（Account Baseline）和删除保护。补齐运维文档，明确不可逆动作、组织根 SCP 变更及锁定风险。 | 已修复 |
| A17 | P2 | CI | 本地示例验证在失败后仍返回成功，Terragrunt HCL 没有 CI 检查。修复失败传播并增加离线校验。 | 已修复 |
| A18 | P1 | EC2 | JumpServer 和 NetBird 内联凭据进入 Terraform state 和 EC2 user data。增加使用实例角色从 Secrets Manager 获取凭据的引导选项。 | 已改进，存量迁移待部署方执行 |

## 实践依据

- [AWS Terraform 模块结构与迁移](https://docs.aws.amazon.com/prescriptive-guidance/latest/terraform-aws-provider-best-practices/structure.html)
- [AWS 工作负载安全基线](https://docs.aws.amazon.com/prescriptive-guidance/latest/aws-startup-security-baseline/securing-your-workloads.html)
- [Terraform 敏感数据与 write-only 参数](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)
- [Terragrunt dependency](https://docs.terragrunt.com/reference/hcl/blocks/dependency/)
- [Terragrunt remote_state](https://docs.terragrunt.com/reference/hcl/blocks/remote_state/)

## 验证与存量迁移

- Terraform 格式、TFLint、19 个 Terraform 模块与 stack 的配置、40 个示例均通过本地验证。
- 24 项离线 Terraform 测试通过。独立的 Organizations 保护测试确认删除已受保护账号的计划会失败。
- Terragrunt HCL 格式和校验通过。分别渲染了默认 S3 与本地 bootstrap 后端，验证了自定义 bucket 名称和 EC2 的 VPC 依赖输入。
- JumpServer 与 NetBird 脚本通过 Bash 语法检查。模拟计划确认新引导路径只注入 secret ARN，并且不会生成或输出 JumpServer 数据库密码。
- AWS 上的实际 IAM 权限、S3 state 迁移和实例启动仍需在具备授权的测试账号中验证。对已有资源，先查看迁移说明，再核对真实计划。旧 state 版本中的凭据需要单独轮换和按保留策略处理。
