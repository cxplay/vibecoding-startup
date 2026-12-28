---
date: 2026-12-29
title: 根仓库登记模板本地化基线（模板 1.6.0）
status: active
last_verified: 2026-12-29
task: template-maintenance
cues:
  - template-localization
  - 本地化基线
  - 1.6.0
  - docs/agents
  - AGENTS.md 按需拆分
refs:
  - .memory/state/verify.md
  - .memory/VERSION
  - template/.memory/VERSION
  - AGENTS.md
  - docs/agents/project-overview.md
  - docs/agents/environment.md
  - docs/agents/session-check.md
  - docs/agents/memory.md
  - docs/agents/commit.md
  - scripts/session-check.ps1
  - ENVIRONMENT_CHECKLIST.md
  - .memory/devlog/2026/12/20261229-agents-md-slice-root.md
---

## 结论

- `[observed]` 在根仓库 `.memory/state/verify.md`「模板本地化基线（可选）」登记生效基线：`base_template_release: 1.6.0`、`localized_scope: full`、`doc_dir: docs`、`session_script: scripts/session-check.ps1`、`agents_mode: sliced`、`last_localized: 2026-12-29`。
- `[observed]` `os_shell` 按仓库证据记为跨平台（Windows/Linux/macOS）与 PowerShell 7+；`required_tools` 为 OpenCode、Git、ripgrep 与 PowerShell 7+；质量/安全/辅助工具保留为可选（缺失 INFO/SKIP）；`excluded_items` 说明维护仓库保护模式不处理 `template/**` 与维护者文档。
- `[observed]` 本次仅登记既有本地化事实，未修改根正文、脚本、命令、`template/**` 或维护者文档；根自举已使用 `docs/`、`docs/agents/` 按需切片与 `scripts/session-check.ps1`。
- `[observed]` `.memory/state/verify.md` 由 50 非空行 / 6,361 bytes 变为 48 非空行 / 6,465 bytes（≤80 行预算）；基线小节标题 + 11 个键共 12 非空行（≤12 行限制）。

## 改动 / 证据

- `[observed]` 仓库证据：`.memory/VERSION` 与 `template/.memory/VERSION` 均为 `template_release: 1.6.0`；`AGENTS.md` 存在 `<!-- agents-md-slice:index -->` 与 `docs/agents/` 5 个切片；`scripts/session-check.ps1` 存在；`ENVIRONMENT_CHECKLIST.md` 覆盖 Windows/Linux/macOS 且将质量/安全工具列为 INFO。
- `[observed]` 验证：`pwsh -NoProfile -File scripts/session-check.ps1 -SummaryOnly` → `PASS 7 / FAIL 0 / SKIP 1`（`SKIP` 为无 staged changes 的暂存区 Betterleaks）；`markdownlint-cli2`、`lychee`、占位检查与 `git diff --check` 通过。
- `[observed]` 安全锚点：`AGENTS.md`、`scripts/session-check.ps1`、`template/scripts/session-check.ps1`、`opencode.json`、`.memory/VERSION`、历史记忆与归档零改动；未自动 commit/push。

## 踩坑 / 已排除方案

- 不将本机 Windows 观察写成单平台基线，不删除或折叠 Windows/Linux/macOS 章节；不将 `markdownlint-cli2`、`lychee`、`betterleaks` 等可选工具改为必需；不折叠/删除可选命令或任何章节。
- 不通过改 `localized_scope` 推进未实际确认的模板版本；本次 `full` 对应根自举范围，`template/**` 与维护者文档按保护模式明确排除。

## 排障证据（可选）

- 未涉及排障。
