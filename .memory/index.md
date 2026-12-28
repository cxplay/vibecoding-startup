# 记忆索引

> 本索引是导航，不是事实源：只登记决策与活动交接；`state/` 为当前快照，`devlog/`、`incidents/` 不逐条登记（检索用 `rg --hidden --no-ignore -n "关键字" .memory`）。

## 当前状态（先读）

- [`state/current.md`](state/current.md) — 项目现状 + 当前焦点指针
- [`state/verify.md`](state/verify.md) — 修改前检查清单（不变量以 `AGENTS.md` 为准）
- [`state/open-issues.md`](state/open-issues.md) — 已知漂移与未决问题
- [`state/pending.md`](state/pending.md) — 待确认记忆草稿（L2 自动捕获的候选，不等于事实）
- [`rules.md`](rules.md) — 经验规则与死路（冷启动只读顶部索引表）
- [`README.md`](README.md) — 写入权限等级、写入决策门、任务模型、替代 compaction 的流程
- [`docs/ai-development-workflow.md`](../docs/ai-development-workflow.md) — 面向人类开发者的 AI 工作流与命令使用指南
- [`archive/INDEX.md`](archive/INDEX.md) — 冷归档索引（Cold，仅按需检索，不参与冷启动）

## 决策记录（decisions/）

> 新决策按 [`decisions/TEMPLATE.md`](decisions/TEMPLATE.md) 创建 `.memory/decisions/YYYY/MM/YYYYMMDD-<slug>.md` 并在此登记；被推翻时更新旧文件 `status: superseded` 与 `superseded-by`，不删除。

| 日期 | 编号 | 标题 | 状态 | 文件 |
|---|---|---|---|---|
| 2026-12-28 | 20261228-configurable-memory-permissions | 记忆系统采用可配置写入权限等级（L0–L3，默认 L2） | accepted | [`decisions/2026/12/20261228-configurable-memory-permissions.md`](decisions/2026/12/20261228-configurable-memory-permissions.md) |
| 2026-12-28 | 20261228-template-product-boundary | 设计哲学作为模板设计源，不随 template 产物分发 | accepted | [`decisions/2026/12/20261228-template-product-boundary.md`](decisions/2026/12/20261228-template-product-boundary.md) |
| 2026-12-28 | 20261228-task-handoff-pending-archive | 单一任务模型：按现场 handoff、pending 草稿与冷归档 | accepted | [`decisions/2026/12/20261228-task-handoff-pending-archive.md`](decisions/2026/12/20261228-task-handoff-pending-archive.md) |
| 2026-12-28 | 20261228-memory-system-versioning | 引入模板发布与记忆格式版本标记及升级指南 | accepted | [`decisions/2026/12/20261228-memory-system-versioning.md`](decisions/2026/12/20261228-memory-system-versioning.md) |
| 2026-12-28 | 20261228-maintainer-error-correction | 记忆系统哲学原则：让未来维护者有能力纠正现在的错误 | accepted | [`decisions/2026/12/20261228-maintainer-error-correction.md`](decisions/2026/12/20261228-maintainer-error-correction.md) |
| 2026-12-28 | 20261228-preserve-rationale-before-history | 记忆系统哲学原则：在成为历史前保存选择依据 | accepted | [`decisions/2026/12/20261228-preserve-rationale-before-history.md`](decisions/2026/12/20261228-preserve-rationale-before-history.md) |
| 2026-12-28 | 20261228-ai-curates-not-invents-history | 记忆系统哲学原则：AI 整理知识但不擅自创造历史 | accepted | [`decisions/2026/12/20261228-ai-curates-not-invents-history.md`](decisions/2026/12/20261228-ai-curates-not-invents-history.md) |
| 2026-12-28 | 20261228-ai-makes-knowledge-preservation-affordable | 记忆系统哲学背景：生成式 AI 让持续保存创造过程知识足够廉价 | accepted | [`decisions/2026/12/20261228-ai-makes-knowledge-preservation-affordable.md`](decisions/2026/12/20261228-ai-makes-knowledge-preservation-affordable.md) |
| 2026-12-28 | 20261228-betterleaks-leak-scanning | 以 Betterleaks v2+ 为唯一模板工具基线的可选泄露扫描与可接受字串处理 | accepted | [`decisions/2026/12/20261228-betterleaks-leak-scanning.md`](decisions/2026/12/20261228-betterleaks-leak-scanning.md) |
| 2026-12-28 | 20261228-dual-license-mit-cc0 | 模板仓库采用 MIT OR CC0-1.0 整仓库双许可 | accepted | [`decisions/2026/12/20261228-dual-license-mit-cc0.md`](decisions/2026/12/20261228-dual-license-mit-cc0.md) |

## 会话交接（handoffs/）

> 只登记 `status: active` 的交接，且每个 `(task, branch, worktree)` 现场最多一行（同一现场最新 active handoff 即任务当前状态）；被新交接取代时把旧文件改为 `status: superseded` + `superseded-by`，`done`/`abandoned` 或取代的旧行从本表移除（文件保留）。约定见 [`handoffs/README.md`](handoffs/README.md) 与 [`handoffs/TEMPLATE.md`](handoffs/TEMPLATE.md)。

| 日期 | task | 现场（branch / worktree） | 主题 | 状态 | 文件 |
|---|---|---|---|---|---|
| 2026-12-28 | template-maintenance | main | 模板记忆系统自举接入 | active | [`handoffs/2026/12/20261228-template-memory-bootstrap.md`](handoffs/2026/12/20261228-template-memory-bootstrap.md) |

## 相关仓库文档

1. `AGENTS.md` — 本仓库自举 agent 指南与不变量
2. `docs/memory-system-design-philosophy.md` — 设计哲学源文档（维护者参考，不随 template 分发）
3. `docs/adapt-to-project.md` — 目标项目适配提示词
4. `docs/ai-development-workflow.md` — 本仓库自举操作指南
5. `template/` — 分发产物（目标项目根目录布局）
6. `ENVIRONMENT_CHECKLIST.md` — 环境只读检查清单
7. `.memory/state/verify.md` — 修改前检查命令
