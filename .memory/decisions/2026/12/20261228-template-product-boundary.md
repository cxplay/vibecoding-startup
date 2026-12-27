---
id: 20261228-template-product-boundary
date: 2026-12-28
title: 设计哲学作为模板设计源，不随 template 产物分发
status: accepted        # accepted | needs_review | superseded
scope: ["template/**", "docs/**", "README.md", "docs/adapt-to-project.md"]
supersedes:
superseded-by:
task: template-maintenance
last_verified: 2026-12-28
reopen_when: 需要向目标项目直接分发设计依据，或模板分发方式/产物边界发生改变时
cues: [设计哲学, 产物边界, template, docs, 上游, 自包含]
refs: [docs/memory-system-design-philosophy.md, .memory/rules.md, README.md, docs/adapt-to-project.md]
---

## 背景

设计哲学最初被复制到 `template/doc/memory-system-philosophy.md` 并在模板多处引用。评审指出：哲学是模板设计依据而非部署产物，双副本已出现漂移；目标项目的人/agent 日常只需执行自包含规则；模板应像软件产物一样不需要附带设计源。

## 决策

完整设计哲学只保存在模板仓库 `docs/memory-system-design-philosophy.md`，供模板维护者参考，**不复制到 `template/`**；模板产物自包含运行规则与精简“设计要点”，仅保留无链接的上游提示（不写绝对/相对路径）；删除模板内所有哲学引用、必备文件检查与继任演练白名单；根自举文档提供设计源入口。

## 被否决的方案

- 把哲学全文作为模板产物复制到 `template/doc/`：双副本漂移、增加目标项目读取/维护负担，且运行并不依赖。
- 模板内完全不保留任何设计理由：本地改造者会失去不可破坏边界（容易出现自动提升 pending、按日期失效等退化）。

## 适用范围与例外

模板分发物不含设计哲学副本与路径链接；模板内 `.memory/README.md` 保留精简设计要点与无链接上游提示；模板本地改造者可按自身需要调整规则，不依赖上游文档运行。

## 影响

影响 `template/AGENTS.md`、`template/.memory/README.md`、`template/doc/ai-development-workflow.md`、`template/ENVIRONMENT_CHECKLIST.md`、`memory-audit.md`、根 `README.md`、`docs/adapt-to-project.md`；根 `.memory/rules.md` 加维护规则。

## 证据

- `[stated]` 用户明确要求设计哲学是“源代码”，不应直接当产物发布；上游提示仅作无链接简单提醒（2026-12-28）。
- `[observed]` 删除 `template/doc/memory-system-philosophy.md` 与清理引用的提交 `5b1f51d`；边界说明更新 `90c62c2`；四份子代理评审通过（2026-12-28）。
