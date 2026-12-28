# 项目速览

`vibecoding-startup` 是面向 OpenCode（V2）的 vibe coding 工作区启动模板仓库：把仓库内可配置写入权限的 agent 记忆（`.memory/`）、项目命令（`.opencode/commands/`）、提交规范、环境检查清单与操作指南做成可复制到任意项目的 `template/` 产物。

- 核心产物：`template/`（直接复制/合并到目标项目根目录的模板）。
- 设计源与维护者文档：`docs/`（完整设计哲学 `memory-system-design-philosophy.md`、目标项目适配提示词 `adapt-to-project.md`、本仓库运行用的 `ai-development-workflow.md`）。
- 本仓库自举配置：根 `AGENTS.md`、`.memory/`、`.opencode/commands/`、`opencode.json`、`.markdownlint-cli2.jsonc`、`.betterleaksignore`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`。
- 本仓库无编程语言运行时/构建系统；核心工作是维护 Markdown 模板、命令与文档，并验证其结构与链接。
