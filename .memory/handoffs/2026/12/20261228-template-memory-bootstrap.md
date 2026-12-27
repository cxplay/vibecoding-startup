---
status: active        # active | superseded | done | abandoned
date: 2026-12-28
task: template-maintenance
branch: main
worktree:
head: 90c62c2
supersedes:
refs:
  - AGENTS.md
  - README.md
  - docs/memory-system-design-philosophy.md
  - docs/ai-development-workflow.md
  - docs/adapt-to-project.md
  - ENVIRONMENT_CHECKLIST.md
  - .memory/state/current.md
  - .memory/decisions/2026/12/20261228-configurable-memory-permissions.md
  - .memory/decisions/2026/12/20261228-template-product-boundary.md
  - .memory/decisions/2026/12/20261228-task-handoff-pending-archive.md
  - template/AGENTS.md
  - template/.memory/README.md
---

# 模板记忆系统自举接入

## 目标

完成 `vibecoding-startup` 模板记忆系统的设计收敛，并将同一套系统接入本模板仓库根目录作为真实 dogfooding 项目；保持 `template/` 为干净、自包含的目标项目产物，设计哲学源只留下 `docs/`。

## 当前状态

- 已完成：模板记忆系统核心设计（权限等级、写入决策门、规则/事故/元数据、pending 草稿、archive 冷归档、继任演练、哲学与产物边界）并多轮子代理复审通过；根目录已复制/适配模板运行配置与初始记忆（根 `AGENTS.md`、`.memory/**`、`.opencode/commands/**`、`opencode.json`、`.markdownlint-cli2.jsonc`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`）；根初始 decisions/devlog/rules/handoff/current 已填写。
- 进行中：本次自举接入改动尚未提交（基于 HEAD `90c62c2`）。
- 未开始：在真实目标项目执行完整模板适配与继任演练；可选的审计机械检查脚本化。

## 已做决策与影响

- 可配置记忆写入权限 L0–L3 默认 L2：`.memory/decisions/2026/12/20261228-configurable-memory-permissions.md`
- 设计哲学不随模板产物分发、只留 `docs/` 源文档：`.memory/decisions/2026/12/20261228-template-product-boundary.md`
- 单一任务模型/按现场 handoff、pending 草稿与冷归档：`.memory/decisions/2026/12/20261228-task-handoff-pending-archive.md`

## 改动文件与未提交内容

根新增自举文件：`AGENTS.md`、`.memory/**`（含模板骨架与本仓库实际 decisions/devlog/handoff/rules/state）、`.opencode/commands/**`、`opencode.json`、`.markdownlint-cli2.jsonc`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`；根 `README.md` 需同步目录树/自举说明；`docs/` 保留设计哲学源与适配提示词；`template/` 保持目标项目产物。

## 验证情况

- `markdownlint-cli2`：通过（根/模板 Markdown 检查，退出码 0）
- `lychee --offline`：通过（无错误链接）
- 根自举占位检查：根 `AGENTS.md`/`.memory`/`docs/ai-development-workflow.md`/`ENVIRONMENT_CHECKLIST.md` 无 `TODO(project)`；`template/` 保留预期占位
- 模板边界检索：`template/` 无设计哲学路径/链接残留
- 待复核：`docs/ai-development-workflow.md` 等根自举副本与模板对应文件的同步状态（见 `state/open-issues.md`）

## 关联事故 / 未决问题

- `.memory/state/open-issues.md`：真实目标项目适配与继任演练待验证；根自举文件与模板对应文件需手动同步。
- 无 incident。

## 未决问题 / 风险 / 需确认

- 根自举文件与 `template/` 副本为手动同步，模板后续修改需人工核对两边；是否需要同步检查脚本待用户决定。
- 真实目标项目试用前，模板 `TODO(project)` 占位与适配提示词需由目标项目 agent 填写。

## 下一步

1. 运行根自举验证（`markdownlint-cli2`、`lychee --offline`、占位/边界检索）并提交本次自举接入。
2. 在一个真实目标项目复制/合并 `template/`，按 `docs/adapt-to-project.md` 完成适配并执行 `/memory-audit`（含可选 `succession`）验证。
3. 根据试用结果更新根决策/规则与模板；评估是否补充机械审计脚本。

## 重载清单

1. `AGENTS.md`
2. `.memory/state/current.md`、`.memory/state/verify.md`、`.memory/state/open-issues.md`
3. `.memory/README.md`「写入权限等级」「写入决策门」「渐进式读取」
4. `.memory/rules.md` 顶部索引
5. `docs/memory-system-design-philosophy.md`
6. `docs/ai-development-workflow.md`
7. `template/.memory/README.md`

## 踩坑与不要再尝试的方案

- 设计哲学全文复制进 `template/doc/` 已废弃（双源漂移/产物负担）；只保留根 `docs/` 源文档与模板内自包含设计要点/无链接上游提示。
- 根仓库不要新建 `doc/` 与 `docs/` 并存；只保留 `docs/`，模板内 `doc/` 是目标项目约定。
