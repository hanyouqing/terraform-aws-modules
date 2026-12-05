# 单账号 backend bootstrap

在隔离的测试账号中使用已有授权的 Identity Center profile（`aws sso login --profile bootstrap`）或短期角色。填写变量并通过 `aws sts get-caller-identity` 核对账号。已有登录角色须获得对两个新 state role 的 `sts:AssumeRole` 授权。Terraform AWS provider 保持使用原始部署角色，backend 独立 AssumeRole。

1. 本目录初始用 local backend。运行 `infra tf init -s .`、`infra tf plan -s . -- -out=bootstrap.plan`，审核后使用 `infra tf apply -s . -- bootstrap.plan` 创建 bucket、KMS key 和两个 state 角色。保护本地 state 和 plan 文件。
2. 查看 `infra tf output -s . -- -json bootstrap_backend`，在本地新增含 `terraform { backend "s3" {} }` 的 `backend.tf`，将输出逐项写成 backend HCL。以相同短期 profile 运行 `infra tf init -s . -- -migrate-state -backend-config=bootstrap.s3.hcl`，核对 `infra tf state -s . -- pull` 的 lineage、资源与原 local state 一致。保留受控的迁移备份。第二个 root 的 backend 使用 `pilot_backend` 以及独立 state key。使用 default workspace。
3. 在测试 key 上并行运行两个持锁操作。让第一个在输出变更的 apply 确认界面等待，第二个执行 `infra tf plan -s . -- -lock-timeout=5s`，预期锁超时。取消第一个操作后复跑第二个，预期正常拿锁。保留两个终端结果。
4. 使用有单独历史恢复权限的短期角色，在测试 key 制造两个 state 版本。冻结写入，用 `aws s3api list-object-versions` 和 `get-object --version-id` 下载指定版本。检查 lineage、serial 和实际资源，对当前版本另存备份。在确认恢复计划后经批准将历史内容写回同一个 key（保留原版本记录），再 `infra tf plan -s .` 复核 AWS 资源和 state 的差异。普通 state 角色不授予版本列举和历史版本读取。
5. 正向验证授权会话能初始化 backend、读写自己的 state key 和释放锁。反向用 pilot role 读取 bootstrap key、删除 state 对象，预期 `AccessDenied`。再用未经授权的另一账号角色尝试 AssumeRole 和访问 state，预期被拒。上述集成验收仅在隔离测试账号执行。

[HashiCorp S3 backend 权限与锁配置](https://developer.hashicorp.com/terraform/language/backend/s3)
