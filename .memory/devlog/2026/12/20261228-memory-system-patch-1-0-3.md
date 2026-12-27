---
date: 2026-12-28
title: 吸收 1.0.2 升级反馈并发布模板 1.0.3 补丁
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [1.0.3, 升级反馈, 可选审计片段, 隐藏目录, 软预算, 连续补丁升级, 合并矩阵]
refs:
  - .memory/VERSION
  - template/.memory/VERSION
  - CHANGELOG.md
  - docs/upgrading-memory-system.md
  - template/doc/memory-audit-snippets.md
  - docs/memory-audit-snippets.md
  - template/.memory/archive/README.md
  - .memory/archive/README.md
  - template/AGENTS.md
  - AGENTS.md
  - template/doc/ai-development-workflow.md
  - docs/ai-development-workflow.md
  - template/.opencode/commands/memory-audit.md
  - .opencode/commands/memory-audit.md
---

## 结论

已吸收 `chunk-deliver` 对 `1.0.2` 的反馈，以补丁 `1.0.3` 发布（`memory_schema` 保持 `1.0.0`）：

- 升级指南执行边界补充连续补丁升级提交/覆盖 `template_release` 范围记录与通用分支名 `chore/memory-system-upgrade`。
- 明确完整模板章节主要面向新项目，已有项目默认本地化摘要 + 链接、不逐字同步长段落；补丁合并矩阵增加「常见已本地化形态 / 建议动作」列。
- 新增可选只读机械审计片段 `template/doc/memory-audit-snippets.md`（同步根 `docs/memory-audit-snippets.md`）：PowerShell 片段 + 可选 Python 3 标准库只读脚本，覆盖文件/VERSION、索引链接/活动 handoff、frontmatter/日期命名、当前焦点、非空行预算、归档/敏感位置与 gitignore；不强制运行时、不替代语义审查；已在本仓库试跑通过。
- 链接检查示例修正隐藏目录风险：主命令显式列出活动 `.memory/` 文件，`. ` 全仓扫描仅作补充并排除 `.memory/archive`；归档/工作流/审计同步。
- `AGENTS.md`/预算/审计口径明确 200 非空行为软预警而非硬失败，超限优先摘要化/拆分/归档，不删除项目不变量与仓库地图。
- 根/模板 `.memory/VERSION` `template_release` 更新为 1.0.3，`CHANGELOG.md` 增加 `1.0.2 → 1.0.3` 合并矩阵，README/升级指南同步版本。

## 改动 / 证据

- `[stated]` 反馈来源：`chunk-deliver` 1.0.2 升级反馈（用户提供，2026-12-28）；用户确认按评估范围发布 1.0.3。
- `[observed]` 变更见 refs；验证 `markdownlint-cli2`、`lychee --offline`、`git diff --check`；可选审计脚本在模板仓库根运行通过（errors=0 warnings=0）。
- 修正本仓库历史 devlog 文件名含点号不符合 slug 约定：重命名为 `...patch-1-0-1.md`/`...patch-1-0-2.md` 并重命名为当前 1-0-3。

## 踩坑 / 已排除方案

- 不把审计脚本设为强制依赖/必跑流程；不把模板长规则段落继续盲目复制进已有大 `AGENTS.md`；不因为预算软预警删除项目不变量/仓库地图。
