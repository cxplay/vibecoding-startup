---
id: 20261228-configurable-memory-permissions
date: 2026-12-28
title: 记忆系统采用可配置写入权限等级（L0–L3，默认 L2）
status: accepted        # accepted | needs_review | superseded
scope: ["AGENTS.md", ".memory/**", "template/AGENTS.md", "template/.memory/**", "template/.opencode/commands/**"] # 目录/glob 列表 + 条件
supersedes:
superseded-by:
task: template-maintenance
last_verified: 2026-12-28
reopen_when: 写入权限模型或用户维护习惯发生实质变化时重新评估
cues: [记忆权限, L0-L3, 写入决策门, 自动写入, pending, 来源标签]
refs: [AGENTS.md, .memory/README.md, template/AGENTS.md, template/.memory/README.md]
---

## 背景

严格手动依赖用户持续执行命令，容易因遗忘导致重要知识不落盘；完全自动又会让防御性模型写入噪音或污染权威记录。需要明确人类与 AI 的写入权限优先级，并让用户按习惯选择可控等级。

## 决策

采用 L0–L3 单一写入权限等级，写入 `AGENTS.md`「记忆写入权限」，默认 L2（低风险自动）：用户显式命令始终优先，用户当前会话指令/禁止 > 项目等级 > AI 默认行为；L2 允许自动写工作快照、已验证 devlog、handoff 与 `state/pending.md` 草稿，决策/规则/事故正式条目需确认或显式命令（未确认候选入 pending 不丢失）；所有等级共同遵守写入决策门、来源标签不得洗白、历史不静默删除、预算与自动写入汇报。

## 被否决的方案

- 纯 L0 严格手动：依赖人的自觉，实践中易被遗忘。
- 纯 L3 全自动：防御性模型容易写入无关细节且决策/事故缺乏确认。
- 多套并行权限模型：agent 难以判断，违背单一规范原则。

## 适用范围与例外

适用于模板所有记忆写入路径与根仓库自举记忆；L0/L1 不自动写 pending；合规/安全需要的受控脱敏或擦除须审核并记录。

## 影响

影响 `AGENTS.md`、`.memory/README.md`、模板内规则与命令、环境检查 C10；`state/pending.md` 与相关模板字段需保持双字段（`proposal_status`/`evidence_source`）与确认留痕。

## 证据

- `[stated]` 用户明确确认默认等级使用 L2（2026-12-28），并要求在适配时由用户亲自选择等级。
- `[observed]` 相关实现提交：`389df3c`（权限等级与记忆重构）、`a5b32a4`（适配选择流程）、`b4208ad`（pending 草稿与审计）。
- 详见 `.memory/README.md`「写入权限等级」「写入决策门」与 `template/.memory/README.md`。
