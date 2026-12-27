---
description: 快速保存当前焦点到 .memory（用户显式触发，或 L2/L3 按等级自动）
subagent: false
---

按 `AGENTS.md`「记忆写入权限」与「Agent 记忆」执行 `/checkpoint`。本流程可由用户显式触发；在 L2/L3 等级下，agent 也可在触发点自动执行并汇报。不生成交接文档，不开始新任务，不修改项目代码/配置/业务文档，不写 devlog/decisions/incidents，不提交 git。

备注：$ARGUMENTS

读取 `.memory/state/current.md`，涉及未提交改动时先用 `git status` 核对。只覆写 `state/current.md` 的「最近更新」与「当前焦点」：任务 `task` slug、活动交接路径（尚未生成则写「未生成」）、一句话摘要（当前状态/下一步，保持简短，不复制任务细节）；不要改动「项目现状」，不要向 devlog 追加。

如出现正式决策、事故案件或新的未决问题，只用一两句话提醒用户可用 `/remember` 记录。最后简短汇报已更新文件。
