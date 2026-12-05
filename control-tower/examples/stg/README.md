# STG OU 试点

将 [账号基线示例](../../../account-baseline/examples/pilot/) 的 `organization` 输出传入本目录。用 mgmt 短期角色部署，`logs` 承担 centralized logging，`sec` 承担 AWS Config aggregation 和安全角色。两个共享账号应位于根下同一个 Security OU。Landing Zone 4.0 在示例中由独立工作流管理 IAM Identity Center。AWS Backup 接入也通过独立变更启用。

1. 先按照 AWS API 部署指南检查配额、Home Region、组织完整功能、可信访问和 Landing Zone 所需服务角色。识别已有组织 CloudTrail、AWS Config aggregator、recorder、delivery channel、Control Tower 角色、StackSet 和启用的 controls。在共享账号、STG 及每个受治理 Region 逐项核对所有权。若存在冲突，保留配置、记录影响及回退方案，并按 AWS 的已有 Config 资源纳管流程审批后处理。Control Tower 现有资源先导入或保留其现有管理状态。
2. 保持 `enroll_stg = false`，评审 Landing Zone plan，确认账号 ID、版本和 manifest。由授权运维在试点组织审核并执行变更。等待 Landing Zone operation 成功。
3. 在 Home Region 从 `aws controltower list-baselines` 和 [baseline 版本兼容矩阵](https://docs.aws.amazon.com/controltower/latest/userguide/table-of-baselines.html) 核对 ARN 与版本。设 `enroll_stg = true` 和真实 `stg_baseline`，选择适用于该 OU 和 Region 的控件。计划应仅包含 STG OU baseline 和批准的控件。验证已纳管账户状态，检查 PRD OU 未被注册。
4. 异步操作失败时用 operation ID 查询服务状态及失败资源，等待操作结束并纠正配置。若服务已创建对象而 state 尚无记录，先导入再重试。定期对照 Terraform plan、Landing Zone drift 与 enabled baseline drift，必要时先处理服务端漂移。
5. 升级时先备份版本、manifest 和 enabled baseline/control 清单，在隔离组织验证新 manifest 和服务角色要求，再升级 Landing Zone。验证操作成功后更新兼容的 OU baseline 和账户，复查控件。CI 仅运行 mock plan。

[AWS Control Tower API 前置条件与部署](https://docs.aws.amazon.com/controltower/latest/userguide/walkthrough-api-setup.html)

[AWS Config 已有资源纳管](https://docs.aws.amazon.com/controltower/latest/userguide/existing-config-resources.html)
