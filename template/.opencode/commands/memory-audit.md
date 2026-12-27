---
description: 审计 .memory 的一致性与整洁度（断链、过期状态、重复、泄密）
subagent: false
---

现在审计 `.memory/` 和仓库内相关状态。只做审查；明显且无风险的修正（断链、索引漏项、过时的「当前工作」）可以直接修正，涉及删除、归档、改变结论或修改代码的先报告并询问。不要提交 git。

检查项：

1. 结构：`.memory/README.md` 所述目录是否存在；`index.md` 是否覆盖全部 decisions、devlog 与 handoffs，链接是否有效；有无游离或未登记文件。
2. 一致性：`state/current.md`、`state/open-issues.md`、最新 devlog/handoff 与 git 现状（`git status`、`git log -5 --oneline`）是否矛盾；open-issues 中已解决的问题是否需要标注（先核实代码或文档证据，不确定标「待验证」）。
3. 交接文档：`.memory/handoffs/` 中是否有过期、重复或已被新交接取代的文档；只提出归档或清理建议，不擅自删除或改写历史记录。
4. 安全：扫描 `.memory/` 与 `.opencode/commands/` 是否误写入密钥、token、私钥、真实凭据或带查询参数的敏感 URL；如有，只报告文件与行号，不在回复中复述或打印秘密内容，并建议清理方式。
5. 不变量：核对 `state/verify.md` 是否仍与 `AGENTS.md`、项目权威文档的关键点一致（只做明显偏差检查，不替代测试）。

输出按严重度列出：问题、证据（文件/行/命令）、建议动作；说明已自动修正了哪些明显小问题。若一切正常，简短说明通过。
