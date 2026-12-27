---
description: 审计 .memory 的一致性与整洁度（断链、过期状态、重复、任务/生命周期、泄密）
subagent: false
---

现在审计 `.memory/` 和仓库内相关状态。只做审查；明显且无风险的修正（断链、索引漏项、过时的「当前焦点」）可以直接修正，涉及删除、归档、改变结论或修改代码的先报告并询问。不要提交 git。

检查项：

1. 结构与命名：`.memory/README.md` 所述目录与模板是否存在（`decisions/TEMPLATE.md`、`devlog/TEMPLATE.md`、`handoffs/README.md`、`handoffs/TEMPLATE.md`、`incidents/README.md`、`incidents/TEMPLATE.md`）；日期类文件是否符合 `YYYY/MM/YYYYMMDD-<slug>.md` 分片；`AGENTS.md`「记忆写入权限」当前等级是否为合法值 `L0`–`L3` 且与 `.memory/README.md` 定义一致；`index.md` 是否覆盖全部 decisions 与活动 handoffs（忽略 `README.md`、`TEMPLATE.md` 与 `status: superseded` 的历史 handoff），链接是否有效；有无未登记的决策/活动 handoff。检查 frontmatter 字段（`status` 枚举、日期/slug 命名、重复编号/同路径）。
2. 任务模型：每个 `task` 是否最多只有一份 `status: active` handoff；同一 task 的旧 handoff 是否已标 `superseded` + `superseded-by`；`index.md` 活动表每个 task 是否只有一行；`state/current.md`「当前焦点」的活动交接路径是否存在且为 active。
3. 开发日志：`devlog/` 是否单主题单文件、frontmatter 是否含 `date`/`title`（以及 task/refs）；有无未覆写冲突；条目是否重复。
4. 事故：`incidents/` frontmatter 是否含合法 `status`/`severity`/`opened`/`task`、路径是否符合分片；active incident（`investigating`/`mitigated`）是否被相关 handoff 关联；已解决/关闭状态是否有证据。
5. 一致性：`state/current.md`、`state/open-issues.md`、最新 devlog/handoff 与 git 现状（`git status`、`git log -5 --oneline`）是否矛盾；open-issues 中已解决的问题是否需要标注（先核实代码或文档证据，不确定标「待验证」）；交接记录的 HEAD/验证结果是否过期。
6. 生命周期：过期、重复或已被取代的 handoff 是否已标 `status: superseded`；被推翻的 decision 是否标 `superseded`；只提出归档或清理建议，不擅自删除或改写历史记录。
7. 安全：扫描 `.memory/` 与 `.opencode/commands/` 是否误写入密钥、token、私钥、真实凭据或带查询参数的敏感 URL；可用 `rg --hidden --no-ignore -n -i "(api[_-]?key|token|secret|password|authorization|bearer|private[ _-]?key)" .memory .opencode/commands` 辅助检查。确认 `.memory/` 未被忽略：`git check-ignore -v .memory`。如有发现，只报告文件与行号，不在回复中复述或打印秘密内容，并建议清理方式。
8. 不变量：核对 `state/verify.md` 是否仍只作为检查提示/命令与 `AGENTS.md` 的链接（不重复维护项目不变量全文），并检查是否与 `AGENTS.md`、项目权威文档关键点明显偏差（只做明显偏差检查，不替代测试）。

输出按严重度列出：问题、证据（文件/行/命令）、建议动作；说明已自动修正了哪些明显小问题。若一切正常，简短说明通过。
