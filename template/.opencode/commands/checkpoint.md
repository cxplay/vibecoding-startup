---
description: 快速保存当前进度到 .memory（长任务中途或高风险操作前）
subagent: false
---

按 `AGENTS.md`「Agent 记忆」执行 `/checkpoint`：不生成交接文档，不开始新任务，不修改项目代码/配置/业务文档，不提交 git。

备注：$ARGUMENTS

读取 `.memory/state/current.md` 与当天 `.memory/devlog/YYYY-MM-DD.md`（不存在则创建），把当前进度、下一步、阻塞/风险和未提交/未验证点简短追加到 devlog，并覆写 `state/current.md` 的「当前工作」；涉及未提交改动先用 `git status` 核对。正式决策提醒用 `/remember` 记录，最后简短汇报已更新文件。
