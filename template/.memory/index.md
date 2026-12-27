# 记忆索引

> 本索引是导航，不是事实源：只登记决策与活动交接；`state/` 为当前快照，`devlog/`、`incidents/` 不逐条登记（检索用 `rg --hidden --no-ignore -n "关键字" .memory`）。

## 当前状态（先读）

- [`state/current.md`](state/current.md) — 项目现状 + 当前焦点指针
- [`state/verify.md`](state/verify.md) — 修改前检查清单（不变量以 `AGENTS.md` 为准）
- [`state/open-issues.md`](state/open-issues.md) — 已知漂移与未决问题
- [`state/pending.md`](state/pending.md) — 待确认记忆草稿（L2 自动捕获的候选，不等于事实）
- [`rules.md`](rules.md) — 经验规则与死路（冷启动只读顶部索引表）
- [`README.md`](README.md) — 写入权限等级、写入决策门、任务模型、替代 compaction 的流程
- [`doc/ai-development-workflow.md`](../doc/ai-development-workflow.md) — 面向人类开发者的 AI 工作流与命令使用指南
- [`archive/INDEX.md`](archive/INDEX.md) — 冷归档索引（Cold，仅按需检索，不参与冷启动）

## 决策记录（decisions/）

> 新决策按 [`decisions/TEMPLATE.md`](decisions/TEMPLATE.md) 创建 `.memory/decisions/YYYY/MM/YYYYMMDD-<slug>.md` 并在此登记；被推翻时更新旧文件 `status: superseded` 与 `superseded-by`，不删除。

| 日期 | 编号 | 标题 | 状态 | 文件 |
|---|---|---|---|---|

## 会话交接（handoffs/）

> 只登记 `status: active` 的交接，且每个 `(task, branch, worktree)` 现场最多一行（同一现场最新 active handoff 即任务当前状态）；被新交接取代时把旧文件改为 `status: superseded` + `superseded-by`，`done`/`abandoned` 或取代的旧行从本表移除（文件保留）。约定见 [`handoffs/README.md`](handoffs/README.md) 与 [`handoffs/TEMPLATE.md`](handoffs/TEMPLATE.md)。

| 日期 | task | 现场（branch / worktree） | 主题 | 状态 | 文件 |
|---|---|---|---|---|---|

## 相关仓库文档

<!-- TODO(project): 列出项目权威文档/规格/代码与测试的优先级入口。示例：
1. `spec/` 或 `docs/` — 权威规格
2. `AGENTS.md` — 项目指南与不变量
3. `.memory/state/verify.md` — 修改前检查命令
-->
