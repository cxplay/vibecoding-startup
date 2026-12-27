# 待确认记忆草稿（pending）

> 仅保存 L2/L3 自动捕获但尚未确认的候选决策/规则/事故/未决项；**草稿状态与证据来源分开**：`proposal_status: pending` 表示未确认，`evidence_source` 保留真实来源（`[stated]`/`[observed]`/`[inferred]`/`[suggested]`），不得因提升或草稿状态洗白。
> 用户确认后由 `/remember` 或 `/recap` 按正式路由提升到对应文件；条目改为 `[x] 已提升 → <路径>（确认人/日期）` 保留确认痕迹，不直接抹掉；已处理条目可由 `/memory-audit` 归档到 `.memory/archive/pending/`。
> 预算：≤60 行；超限或积压（如 >30 天）提醒用户批量确认/丢弃/归档，不得静默删除。草稿不得作为事实或权威记录引用。

## 待确认条目

<!-- 条目格式参考（替换占位）：
- [ ] `<type>`（decision / rule / incident / open-issue）候选摘要（task: <task-slug>，创建日期：YYYY-MM-DD）
  - proposal_status: pending（pending | promoted | discarded）
  - evidence_source: `[observed]`（`[stated]` / `[observed]` / `[inferred]` / `[suggested]`，保留真实来源）
  - 来源：相关文件/commit/日志/会话
  - 适用范围/条件：
  - 证据/依据：
  - 建议落点：`.memory/decisions/YYYY/MM/YYYYMMDD-<slug>.md` 等
-->
