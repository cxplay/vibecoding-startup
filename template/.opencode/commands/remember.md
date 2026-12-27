---
description: 把当前会话或指定内容中值得长期保留的事实写入 .memory（用户显式触发，或按等级自动）
subagent: false
---

按 `AGENTS.md`「记忆写入权限」与「Agent 记忆」的写入路由执行 `/remember`。本流程可由用户显式触发；在 L2 等级下，agent 可在触发点自动写入 `devlog/`（有已验证结论时）、`state/open-issues.md` 与 `state/current.md`，`decisions/`、`incidents/` 仍需用户确认或显式命令；L3 下可按路由自动写入全部类型。不要修改项目代码/配置/业务文档，不要提交 git；只记录有长期价值的结论、决策、验证证据、可复用踩坑或事故案件，不写推测或流水账，无实质新增不写；遵守所有等级硬边界，完成后简短汇报写入文件与结论。

内容或提示：$ARGUMENTS

若内容为空，回顾当前会话中尚未记录但下次需要的结论；写入前读相关 `.memory` 文件避免重复。按内容类型分派：

- 技术决策/取舍 → 按 `.memory/decisions/TEMPLATE.md` 新建 `.memory/decisions/YYYY/MM/YYYYMMDD-<slug>.md`，并更新 `.memory/index.md` 决策表；被推翻时更新旧文件 `status` 与 `superseded-by`，不删除旧决策。
- 已验证进度/修复/踩坑/验证证据 → 按 `.memory/devlog/TEMPLATE.md` 新建单主题 `.memory/devlog/YYYY/MM/YYYYMMDD-<slug>.md`（frontmatter 含 `date`、`title`、`task`、`refs`；可附脱敏最小证据切片；路径已存在则加后缀，不覆写）。
- 事故/故障案件 → 仅在满足 `.memory/incidents/README.md` 建案标准时，按 `.memory/incidents/TEMPLATE.md` 新建或更新 `.memory/incidents/YYYY/MM/YYYYMMDD-<slug>.md`（维护状态、时间线、假设与实验、已排除方案、根因/修复）；普通 debug 不建 incident，写入 devlog 或 handoff。
- 未决问题/文档漂移 → `.memory/state/open-issues.md`（先查重）。
- 当前方向/焦点变化 → 覆写 `.memory/state/current.md` 的「当前焦点」并刷新「最近更新」（只写 task、活动交接指针、一句话摘要）。

只记录事实，写清日期与相关文件/commit（若已知），不确定项标「待验证」。最后用一两句话汇报写入的文件与结论。
