---
description: 把当前会话或指定内容中值得长期保留的事实写入 .memory（用户显式触发，或按等级自动）
subagent: false
---

按 `AGENTS.md`「记忆写入权限」与「Agent 记忆」、以及 `.memory/README.md`「写入决策门（Writeback Gate）」执行 `/remember`。本流程可由用户显式触发；在 L2 等级下，agent 可在触发点自动写入 `devlog/`（有已验证结论时）、`state/open-issues.md`、`state/current.md` 与 `state/pending.md`（未确认候选草稿）；`decisions/`、`incidents/`、`rules.md` 的正式条目仍需用户确认或显式命令；L3 下可按路由自动写入全部类型。用户通过本命令确认 `pending.md` 中的候选时，按正式路由提升，并保留原 `evidence_source`、把条目改为 `[x] 已提升 → <路径>（确认人/日期）` 留痕（不直接抹掉，已处理条目可由 `/memory-audit` 归档）。不要修改项目代码/配置/业务文档，不要提交 git；只记录有长期价值的结论、决策、验证证据、可复用踩坑/规则或事故案件，不写推测、流水账或 Git/代码可直接推导的事实，无实质新增不写；遵守所有等级硬边界（不洗白来源标签），完成后简短汇报写入文件与结论。

内容或提示：$ARGUMENTS

若内容为空，回顾当前会话中尚未记录但下次需要的结论；写入前读相关 `.memory` 文件避免重复，并先过写入决策门（未来会改变什么行为 / 适用范围与例外 / 证据与来源标签 / 已有权威记录在哪里）。

按内容类型分派：

- 技术决策/取舍 → 按 `.memory/decisions/TEMPLATE.md` 新建 `.memory/decisions/YYYY/MM/YYYYMMDD-<slug>.md`（含 `scope`、`last_verified`、`reopen_when`、`cues`、`refs`（至少含涉及文件路径）、证据与 `[stated]`/`[observed]`/`[inferred]`/`[suggested]` 来源标签；`status` 支持 `accepted`/`needs_review`/`superseded`），并更新 `.memory/index.md` 决策表；被推翻时更新旧文件 `status` 与 `superseded-by`，不删除旧决策；`reopen_when` 条件触发或证据过期时标 `needs_review` 等待复核。
- 可复用规则/踩坑/死路 → 更新 `.memory/rules.md` 顶部索引表与详情条目（`R-YYYYMMDD-<slug>`：状态 active/needs_review/invalidated/superseded、范围、触发症状、规则事实、证据标签、最后验证、必填 reopen_when、cues；可选 error_signature/env_snapshot/失效说明）；先查重并检查复发门槛（`[inferred]` 需 3+ 信号跨 2+ 会话或用户确认）；失效保留不删（归档原文需用户确认）。
- 已验证进度/修复/踩坑/验证证据 → 按 `.memory/devlog/TEMPLATE.md` 新建单主题 `.memory/devlog/YYYY/MM/YYYYMMDD-<slug>.md`（frontmatter 含 `date`、`title`、`status`、`last_verified`、`task`、`cues`、`refs`（至少含涉及文件路径）；可附脱敏、自包含的最小证据切片；路径已存在则加后缀，不覆写）。
- 事故/故障案件 → 仅在满足 `.memory/incidents/README.md` 建案标准时，按 `.memory/incidents/TEMPLATE.md` 新建或更新 `.memory/incidents/YYYY/MM/YYYYMMDD-<slug>.md`（维护状态、时间线、假设与实验、已排除方案、根因、临时止血与根治修复分别记录、error_signature/reopen_when）；普通 debug 不建 incident，写入 devlog、rules.md 或 handoff。
- 未决问题/文档漂移 → `.memory/state/open-issues.md`（先查重；已解决标注后可列为归档候选）。
- 未确认候选 → `.memory/state/pending.md`（`<type>` decision/rule/incident/open-issue、`proposal_status: pending`、独立 `evidence_source`、创建日期、范围/条件、证据/依据、建议落点；不得写成事实；确认提升时**保留原 evidence_source**（除非补充新观察/用户确证并注明），并把条目改为 `[x] 已提升 → <路径>（确认人/日期）` 保留确认痕迹，不直接抹掉）。
- 当前方向/焦点变化 → 覆写 `.memory/state/current.md` 的「当前焦点」并刷新「最近更新」（只写 task、活动交接指针、一句话摘要）。
- 任务完成/放弃 → 用户明确确认后将对应 active handoff 的 `status` 改为 `done` 或 `abandoned`，从 `index.md` 活动表移除并刷新当前焦点（成为归档候选；移动归档仍需用户确认）。
- 证据过期/复核 → 若 `reopen_when` 条件发生、环境/依赖变化或审计发现引用文件有更新：将相关 rules/decisions 标记 `needs_review`（或按用户确认更新/失效/取代），不得按新旧或日期自动删除。

只记录事实，写清日期与相关文件/commit（若已知），不确定项标「待验证」。遇到记忆冲突不要按新旧决定：比较范围/证据/例外，未验证的矛盾先报告并询问用户。最后用一两句话汇报写入的文件与结论。
