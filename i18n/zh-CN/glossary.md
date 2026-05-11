# Temporal 文档中文术语表

> 统一 Temporal 官方文档的中文翻译术语，保证全文一致性。

## 核心概念

| 英文 | 中文 | 说明 |
|------|------|------|
| Workflow | 工作流 | Temporal 的核心抽象 |
| Workflow Execution | 工作流执行 | |
| Workflow Definition | 工作流定义 | |
| Workflow Id | 工作流 ID | |
| Workflow Type | 工作流类型 | |
| Workflow Client | 工作流客户端 | |
| Activity | 活动 | 工作流中调用的外部操作 |
| Activity Definition | 活动定义 | |
| Activity Execution | 活动执行 | |
| Activity Id | 活动 ID | |
| Activity Type | 活动类型 | |
| Activity Worker | 活动 Worker | |
| Worker | Worker | 执行工作流和活动的进程 |
| Worker Process | Worker 进程 | |
| Task | 任务 | |
| Task Queue | 任务队列 | Worker 拉取任务的队列 |
| Namespace | 命名空间 | Temporal Server 的隔离单元 |
| Cluster | 集群 | Temporal Server 集群 |
| Temporal Server | Temporal Server | 核心服务 |
| Temporal Cloud | Temporal Cloud | 云服务 |
| Temporal Platform | Temporal 平台 | |

## 通信与控制

| 英文 | 中文 |
|------|------|
| Signal | 信号 |
| Signal Handler | 信号处理器 |
| Query | 查询 |
| Query Handler | 查询处理器 |
| External Workflow Execution | 外部工作流执行 |
| Child Workflow | 子工作流 |
| Continue-As-New | 继续为新执行 |
| Workflow History | 工作流历史 |
| Event | 事件 |

## 可靠性

| 英文 | 中文 |
|------|------|
| Retry Policy | 重试策略 |
| Timeout | 超时 |
| Heartbeat | 心跳 |
| Idempotency | 幂等性 |
|Durable Execution | 持久执行 |
| Crash | 崩溃 |
| Failure | 失败 |
| Recovery | 恢复 |
| Fault Tolerance | 容错 |

## SDK 语言

| 英文 | 中文 |
|------|------|
| Go SDK | Go SDK |
| Java SDK | Java SDK |
| Python SDK | Python SDK |
| TypeScript SDK | TypeScript SDK |
| PHP SDK | PHP SDK |
| Ruby SDK | Ruby SDK |
| .NET SDK | .NET SDK |
| Rust SDK | Rust SDK |

## 部署与运维

| 英文 | 中文 |
|------|------|
| Self-Hosted | 自托管 |
| Docker | Docker |
| Kubernetes | Kubernetes (K8s) |
| Helm Chart | Helm Chart |
| Persistence | 持久化 |
| Archive | 归档 |
| Visibility | 可观测性 |
| Metrics | 指标 |
| Monitoring | 监控 |
| Alerting | 告警 |
| Logging | 日志 |

## UI 与工具

| 英文 | 中文 |
|------|------|
| Web UI | Web UI |
| Temporal Web | Temporal Web |
| tctl | tctl (CLI 工具，不翻译) |
| CLI | CLI (命令行工具) |
| Temporal Operator | Temporal Operator |

## 搜索与索引

| 英文 | 中文 |
|------|------|
| Search Attributes | 搜索属性 |
| Custom Search Attributes | 自定义搜索属性 |
| List Filter | 列表过滤器 |
| SQL-based Filtering | 基于 SQL 的过滤 |
