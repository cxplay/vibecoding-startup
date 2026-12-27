# 待确认记忆草稿（pending）

> 仅保存 L2/L3 自动捕获但尚未确认的候选决策/规则/事故/未决项；**草稿状态与证据来源分开**：`proposal_status: pending` 表示未确认，`evidence_source` 保留真实来源（`[stated]`/`[observed]`/`[inferred]`/`[suggested]`），不得因提升或草稿状态洗白。
> 用户确认后由 `/remember` 或 `/recap` 按正式路由提升到对应文件；条目改为 `[x] 已提升 → <路径>（确认人/日期）` 保留确认痕迹，不直接抹掉；已处理条目可由 `/memory-audit` 归档到 `.memory/archive/pending/`。
> 预算：≤60 行；超限或积压（如 >30 天）提醒用户批量确认/丢弃/归档，不得静默删除。草稿不得作为事实或权威记录引用。

## 待确认条目

- [x] 已提升 → `.memory/decisions/2026/12/20261228-betterleaks-leak-scanning.md`（确认人：用户 / 2026-12-28）
  - 原候选：`decision` 泄露扫描以 Betterleaks v2+ 为唯一模板工具基线，定位为可选安全增强并置于 `markdownlint` 等质量检查之前；可接受字串由用户确认后按「单行 `betterleaks:allow` → `.betterleaksignore` 精确值指纹显式 `--ignore-file` → 项目自维护配置路径过滤」最小范围处理，AI 不得自行放行（task: template-maintenance，创建日期：2026-12-28）
  - proposal_status: promoted
  - evidence_source: `[stated]`（用户 2026-12-28 明确设计方向；实现与本地实测见 `.memory/devlog/2026/12/20261228-leak-scanning-betterleaks.md`）
  - 来源：用户会话指令与模板 1.1.0 实现；用户确认提升（2026-12-28）
  - 适用范围/条件：vibecoding-startup 模板及其目标项目工作流；不引入第二工具差异比较
  - 证据/依据：gitleaks 已 feature complete 且作者转向 Betterleaks；Betterleaks v2.0.3 在仓库记忆目录实测 0 误报/可用退出码与暂存区管道
  - 提升落点：`.memory/decisions/2026/12/20261228-betterleaks-leak-scanning.md`

<!-- 条目格式参考（替换占位）：
- [ ] `<type>`（decision / rule / incident / open-issue）候选摘要（task: <task-slug>，创建日期：YYYY-MM-DD）
  - proposal_status: pending（pending | promoted | discarded）
  - evidence_source: `[observed]`（`[stated]` / `[observed]` / `[inferred]` / `[suggested]`，保留真实来源）
  - 来源：相关文件/commit/日志/会话
  - 适用范围/条件：
  - 证据/依据：
  - 建议落点：`.memory/decisions/YYYY/MM/YYYYMMDD-<slug>.md` 等
-->
