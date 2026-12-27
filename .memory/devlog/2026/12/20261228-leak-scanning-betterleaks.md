---
date: 2026-12-28
title: 接入 Betterleaks 可选泄露扫描工作流并发布模板 1.1.0
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [betterleaks, 泄露扫描, 可接受字串, 误报, markdownlint, 安全增强, 1.1.0]
refs:
  - template/doc/ai-development-workflow.md
  - docs/ai-development-workflow.md
  - template/ENVIRONMENT_CHECKLIST.md
  - ENVIRONMENT_CHECKLIST.md
  - template/.betterleaksignore
  - .betterleaksignore
  - template/.opencode/commands/memory-audit.md
  - .opencode/commands/memory-audit.md
  - docs/memory-audit-snippets.md
  - template/doc/memory-audit-snippets.md
  - template/AGENTS.md
  - AGENTS.md
  - template/.memory/state/verify.md
  - .memory/state/verify.md
  - README.md
  - CHANGELOG.md
  - docs/adapt-to-project.md
  - docs/upgrading-memory-system.md
  - template/.memory/VERSION
  - .memory/VERSION
---

## 结论

按用户设计决定，仅以 **Betterleaks v2+** 作为模板泄露扫描工具基线（不纳入其他工具差异），把泄露扫描细化为 AI 开发工作流的可选安全增强，并明确可接受字串（误报）处理流程；以此发布模板 `1.1.0`（`memory_schema` 保持 `1.0.0`）。

- 工作流新增 10.4 节，规定扫描位于 `markdownlint-cli2` 等质量检查之前（fail-fast），目录/暂存区命令统一带 `--redact --no-banner --validate=false --analyze=false`，禁止 `-v`/`-a` 与直接 `fs .`（会扫入 `.git`），退出码 `0`/`1`/`2` 分别代表无发现/有发现/工具错误。
- 命中处理：AI 停止并只报告路径/行号/规则 ID；真实凭据建议轮换/撤销并移除；可接受字串必须由用户确认后按最小范围处理（单行 `betterleaks:allow` → `.betterleaksignore` 精确值指纹且扫描显式 `--ignore-file` → 项目自维护 `.betterleaks.toml` 路径/模式过滤），AI 不得自行放行或改写历史。
- 新增根/模板 `.betterleaksignore` 注释基线；`ENVIRONMENT_CHECKLIST.md` 新增安全增强分级与 `C06a 泄露扫描`（保留既有 C07–C10 编号，避免记忆引用漂移）；`/memory-audit` 第 11 步与审计片段优先调用 `betterleaks`，未安装回退 `rg` 正则；`AGENTS.md`、`state/verify.md`、README、适配提示词与升级指南同步。

## 改动 / 证据

- `[stated]` 用户要求：可接受字串被误报时要提示如何处理；泄露扫描细化为 AI 开发工作流的一部分；目前只使用 Betterleaks 作为工具基线做模板设计，不考虑与 gitleaks 的差异（2026-12-28）。
- `[observed]` 本地以 Betterleaks v2.0.3 Windows 二进制在临时目录实测：`fs .memory` 约 109 KB / ~107 ms；`fs .memory .opencode/commands --redact --no-banner --validate=false --analyze=false --ignore-file .betterleaksignore` 0 findings；临时夹具中隐藏 `.memory/` 命中、`--redact` 使 JSON `match.value=REDACTED`、暂存区 `git diff --cached | betterleaks stdin --git-diff --redact` 命中、退出码语义可用；`fs .` 会把 `.git` 一并扫入（已转换为工作流禁止项）。
- `[observed]` 根/模板版本更新 `1.1.0`；验证 `betterleaks` 扫描根 `.memory .opencode/commands` 通过（0 findings）、`markdownlint-cli2` 0 issues、`lychee --offline`（根与模板相关文档）0 errors、`git diff --check` 通过、根占位检索无命中、模板保留预期占位且无设计哲学路径。

## 踩坑 / 已排除方案

- Betterleaks v2 中 `-v` 表示验证凭据（可能外发），不是 verbose；文档与命令统一禁止 `-v`/`-a` 并显式 `--validate=false --analyze=false`，版本用 `-V`。
- `betterleaks fs .` 不会自动忽略 `.git`（实测会把同一值在 `.git/objects` 重复报告）；默认只扫描 `.memory .opencode/commands`，全仓库扫描需自维护配置 prefilter 排除 `.git`。
- PowerShell 管道生成指纹可能附加换行/改变字节；推荐交互式 `betterleaks fingerprint` 或从脱敏 JSON 报告复制 `match.fingerprint`，不把秘密放在命令行参数里。
- 新检查项使用 `C06a` 而非重排 C07–C10，避免改写既有的历史决策引用（如 C10 记忆写入权限）。
