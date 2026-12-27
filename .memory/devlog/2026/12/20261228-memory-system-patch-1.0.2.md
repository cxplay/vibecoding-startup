---
date: 2026-12-28
title: 吸收 1.0.1 升级反馈并发布模板 1.0.2 补丁
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [1.0.2, 升级反馈, 提交约定, 规则权威落点, 项目本地化, 合并矩阵, changelog]
refs:
  - .memory/VERSION
  - template/.memory/VERSION
  - CHANGELOG.md
  - docs/upgrading-memory-system.md
  - template/AGENTS.md
  - template/.opencode/commands/commit.md
  - template/.memory/README.md
  - template/.memory/archive/README.md
  - template/doc/ai-development-workflow.md
  - docs/adapt-to-project.md
---

## 结论

已吸收 `chunk-deliver` 对 `1.0.1` 的升级反馈，以补丁 `1.0.2` 发布（`memory_schema` 保持 `1.0.0`）：

- 提交约定改为适配阶段一次性确认并写入 `AGENTS.md`，运行期不探测历史提交风格；`commit.md` 只保留触发句，工作流指南移除重复探测步骤，适配提示词增加一次性确认要求。
- `.memory/README.md` 新增「规则权威落点」表，明确写入权限/决策门/预算/归档、提交规范、环境工具链、操作流程的权威位置，其他文件只做摘要/引用。
- 升级指南新增执行边界摘要、项目本地化审阅（含 AGENTS 非空行 ≥150 默认推荐精简版、检查清单、本地化记录）、归档链接排除示例、非空行预算统计示例与补丁合并矩阵规范。
- `CHANGELOG.md` 新增 `1.0.2` 与 `1.0.1 → 1.0.2` 目标项目合并矩阵；根与模板 `.memory/VERSION` 的 `template_release` 更新为 1.0.2，`memory_schema` 仍为 1.0.0；README/升级指南同步当前版本。

## 改动 / 证据

- `[stated]` 反馈来源：`chunk-deliver` 1.0.1 升级反馈文件（`UPSTREAM_FEEDBACK_MEMORY_SYSTEM.md`，用户提供，2026-12-28）。
- `[observed]` 变更文件见 refs；验证：`markdownlint-cli2`、`lychee --offline`、`git diff --check`。

## 踩坑 / 已排除方案

- 不把提交约定探测留到每次 `/commit` 运行期；不把 1.0.2 作为 schema 变更；不覆盖目标项目既有提交规范/工具链定制。
