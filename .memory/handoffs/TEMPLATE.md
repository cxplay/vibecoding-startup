---
status: active        # active | superseded | done | abandoned
date: YYYY-MM-DD
task: task-slug
branch: branch-name
worktree:             # 可选：并行 worktree 标识/路径
head: short-hash
supersedes:
refs: []
---

# <主题>

## 目标

<!-- 用户要什么、范围与非目标。 -->

## 当前状态

<!-- 已完成 / 进行中 / 未开始；附证据：文件、commit、测试结果。 -->

## 已做决策与影响

<!-- 链接到 .memory/decisions/ 与相关项目文档。 -->

## 改动文件与未提交内容

<!-- 改了哪些文件；哪些未提交；`refs` 至少包含涉及的项目内文件路径。 -->

## 验证情况

<!-- 运行过的命令和结果（含会话检查 PASS/FAIL/SKIP 汇总、SKIP 原因与未处理 FAIL；未处理 FAIL 同步列入未决问题/风险）；未运行的注明原因；HEAD 变化后标「需复验」。 -->

## 排障证据（可选，涉及排障 / 复现时填写）

- 复现命令与退出码：
- 错误签名（error_signature）：
- 关键报错切片（≤20 行，自包含且已脱敏；临时日志路径仅作辅助）：
- 环境快照（env_snapshot）：
- 当前假设：
- 已排除方案与依据：
- reopen_when（什么条件变化后需复核/重试）：

## 关联事故 / 未决问题

<!-- 可选：关联 .memory/incidents/ 文件与 .memory/state/open-issues.md 条目。 -->

## 未决问题 / 风险 / 需确认

<!-- 需要用户确认或后续处理的问题。 -->

## 下一步

<!-- 按优先级排序的具体动作，能直接执行。 -->

## 重载清单

<!-- 新会话最少要读的文件/文档，按顺序列出。 -->

## 踩坑与不要再尝试的方案

<!-- 可选：失败尝试及其原因。 -->
