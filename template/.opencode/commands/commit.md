---
description: 按项目提交规范将当前改动拆分为原子提交（不 push）
subagent: false
---

严格按 `AGENTS.md`「提交规范（`/commit`）」执行一次规范提交，不要 `git push`。

开始前先探测当前仓库的提交约定（最近提交历史与提交说明、项目文档）；若仓库没有提交或无法判断，使用 `AGENTS.md` 中的默认中文约定。随后按逻辑主题拆分并提交。

补充说明或指定范围：$ARGUMENTS
