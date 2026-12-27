---
id: 20261228-betterleaks-leak-scanning
date: 2026-12-28
title: 以 Betterleaks v2+ 为唯一模板工具基线的可选泄露扫描与可接受字串处理
status: accepted        # accepted | needs_review | superseded
scope: ["template/doc/ai-development-workflow.md", "docs/ai-development-workflow.md", "template/ENVIRONMENT_CHECKLIST.md", "ENVIRONMENT_CHECKLIST.md", "template/.betterleaksignore", ".betterleaksignore", "template/.opencode/commands/memory-audit.md", ".opencode/commands/memory-audit.md"]
supersedes:
superseded-by:
task: template-maintenance
last_verified: 2026-12-28
reopen_when: Betterleaks 主版本/CLI/配置模型发生不兼容变化、工具停止维护、模板闭环或安全检查分级策略改变时
cues: [betterleaks, 泄露扫描, 可接受字串, 误报, markdownlint, 安全增强, 工具基线]
refs: [template/doc/ai-development-workflow.md, docs/ai-development-workflow.md, template/ENVIRONMENT_CHECKLIST.md, ENVIRONMENT_CHECKLIST.md, template/.betterleaksignore, .betterleaksignore, template/.opencode/commands/memory-audit.md, .opencode/commands/memory-audit.md, docs/memory-audit-snippets.md, template/doc/memory-audit-snippets.md, template/AGENTS.md, AGENTS.md, template/.memory/state/verify.md, .memory/state/verify.md, README.md, CHANGELOG.md, .memory/devlog/2026/12/20261228-leak-scanning-betterleaks.md]
---

## 背景

- 记忆写入的硬边界已在 `AGENTS.md` 与 `.memory/README.md` 明确为“不写密钥/凭据/敏感 URL”，但 `.memory/` 随 git 提交，仍需在写入后、提交前有可选的机械化兜底。
- gitleaks 已宣布功能冻结（仅安全维护）并把重点转向 Betterleaks；用户提出可接受字串被误报时需要有明确处理提示，要求把泄露扫描细化为 AI 开发工作流的一部分，并且当前只以 Betterleaks 作为模板工具基线，不做多工具差异适配。
- 本地以 Betterleaks v2.0.3 实测：仓库 `.memory` 扫描 0 findings；临时夹具可命中隐藏 `.memory/`、`--redact` 可脱敏终端与 JSON 报告、暂存区管道可用；退出码 `0/1/2` 可区分无发现/有发现/工具错误。同时发现 `fs .` 会扫入 `.git`、v2 的 `-v` 表示凭据校验而非 verbose，需要写入安全命令约束。

## 决策

- **唯一工具基线**：模板工作流、检查清单与命令示例只采用 **Betterleaks v2+**；不维护第二工具的命令/差异分支。
- **定位**：泄露扫描是**可选安全增强**，不是核心必需项或核心闭环依赖；缺失记 `INFO`，`/memory-audit` 回退 `rg` 敏感模式检查。
- **时机与顺序**：在验证/提交门禁中放在 `markdownlint-cli2` 等质量检查**之前**（fail-fast）；`/commit` 前扫描暂存区；环境检查清单中作为独立检查项 `C06a` 报告，不因失败跳过其他检查。
- **安全命令约束**：统一 `--redact --no-banner --validate=false --analyze=false`；禁止 `-v`/`-a` 与直接 `fs .`（会扫入 `.git`）；默认只扫描 `.memory .opencode/commands`。退出码 `0` 通过、`1` 疑似泄漏停止、`2` 工具/扫描错误。
- **命中处理**：AI 停止并只报告路径/行号/规则 ID，不打印或复述内容。疑似真实凭据提示轮换/撤销并移除；已入 git 历史由用户确认受控清理，不自动改写历史。
- **可接受字串（误报）处理**：必须由用户确认后按最小范围放行：单行/单处用 `betterleaks:allow`；多处或无法改行时用精确值指纹写入 `.betterleaksignore` 并在扫描命令显式 `--ignore-file .betterleaksignore`；最后手段才使用项目自维护 `.betterleaks.toml` 的窄范围 `prefilter`/`filter` 并显式 `--config`。AI 不得自行判定可接受、添加忽略、改配置或删除文件；不保存被放行的秘密原值。
- **配置基线**：模板随附仅含注释的 `.betterleaksignore`；不预置 `.betterleaks.toml`（v2 不自动加载配置/忽略文件，需要项目显式选择）。
- **模板版本**：作为模板 `1.1.0` 次要版本发布，`memory_schema` 保持 `1.0.0`。

## 被否决的方案

- **保留 gitleaks 作为并列基线或兼容分支**：用户明确当前只以 Betterleaks 为工具基线，且 gitleaks 已功能冻结；维护两套命令与差异说明会增加模板复杂度。
- **把泄露扫描列为质量工具或核心必需项**：会让没有安装 Betterleaks 的项目阻塞核心闭环；保持可选与 `INFO` 缺失分级，命中/错误时 `FAIL` 已足够。
- **在 `markdownlint-cli2` 配置内集成泄露扫描**：两者职责不同；只在验证流程中先后执行，扫描前置以 fail-fast。
- **默认扫描仓库根目录 `fs .`**：实测会包含 `.git` 并重复报告对象内容；仅扫描 `.memory .opencode/commands`，全仓库扫描需项目自维护 prefilter 排除 `.git`。
- **无人值守自动放行/自动写 ignore**：可接受字串判断涉及安全取舍，必须由用户确认且保留最小范围与审查痕迹；不自动改写历史。

## 适用范围与例外

- 适用于 `vibecoding-startup` 模板及其目标项目的 AI 开发工作流与记忆保护；不适用于其他宿主机/项目强制依赖。
- 可选工具安装由项目自行决定；未安装时跳过泄露扫描并继续使用 `/memory-audit` 的 `rg` 正则兜底，不阻塞核心闭环。
- 接受字串的放行仅限用户确认后的测试夹具、文档示例、占位符等；真实凭据不得通过任何 ignore/配置机制规避。
- 如 Betterleaks 发生不兼容主版本变化、停止维护或项目引入自身安全工具链，按 `reopen_when` 重新评估。

## 影响

- 工作流新增 10.4 节「泄露扫描与可接受字串处理（Betterleaks）」，原隐藏目录/恢复步骤顺延为 10.5/10.6；章节引用同步到 `.memory/README.md`。
- 根/模板 `ENVIRONMENT_CHECKLIST.md` 新增安全增强分级与 `C06a 泄露扫描`（保持既有 C07–C10 编号不变），各系统工具检查与最终报告模板更新。
- 根/模板 `AGENTS.md`、`.memory/state/verify.md`、`/memory-audit`、`memory-audit-snippets.md`、README、适配提示词、升级指南与 CHANGELOG 同步；新增 `.betterleaksignore` 注释基线；根/模板 `VERSION` 更新为 `template_release: 1.1.0`。
- 记忆写入侧 `state/pending.md` 条目已提升并保留确认痕迹。

## 证据

- `[stated]` 用户 2026-12-28 提出：可接受字串被误报时应提示如何处理，泄露扫描应细化为 AI 开发工作流的一部分，目前只使用 Betterleaks 作为工具基线做模板设计、不考虑两个工具差异；随后确认「同意以 Betterleaks 建立基线」并同意将 pending 决策提升为正式决策。
- `[observed]` Betterleaks v2.0.3 本地实测（临时目录）：`.memory` 约 109 KB / ~107 ms 无发现；临时夹具命中隐藏目录且 `--redact` 将 JSON `match.value` 脱敏为 `REDACTED`；`git diff --cached | betterleaks stdin --git-diff --redact` 可命中暂存区；退出码 `0`（干净）/`1`（命中）/`2`（错误）；`fs .` 会扫入 `.git`；v2 文档/`--help` 确认 `-v`/`-a` 为凭据校验/分析开关。
- `[observed]` 模板与根自举对应文件见 refs；验证 `betterleaks fs .memory .opencode/commands --redact --no-banner --validate=false --analyze=false --ignore-file .betterleaksignore` 0 findings、`markdownlint-cli2` 0 issues、`lychee --offline` 根/模板相关文档 0 errors、`git diff --check` 通过。
