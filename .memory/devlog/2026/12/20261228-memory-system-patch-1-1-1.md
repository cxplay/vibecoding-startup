---
date: 2026-12-28
title: 吸收 telegram-iv-bot 1.1.0 升级反馈并发布模板 1.1.1
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [1.1.1, 升级反馈, telegram-iv-bot, betterleaks, log-level, 裸 SemVer]
refs:
  - .memory/VERSION
  - template/.memory/VERSION
  - CHANGELOG.md
  - README.md
  - docs/upgrading-memory-system.md
  - docs/ai-development-workflow.md
  - template/doc/ai-development-workflow.md
  - ENVIRONMENT_CHECKLIST.md
  - template/ENVIRONMENT_CHECKLIST.md
  - AGENTS.md
  - .opencode/commands/memory-audit.md
  - template/.opencode/commands/memory-audit.md
  - docs/memory-audit-snippets.md
  - template/doc/memory-audit-snippets.md
  - .memory/state/verify.md
  - .memory/state/current.md
---

## 结论

已吸收 `telegram-iv-bot` 对模板 `1.0.5 → 1.1.0` 的真实升级反馈并发布 `1.1.1` 补丁（`memory_schema` 保持 `1.0.0`）：

- Betterleaks 常规扫描命令统一补充 `--log-level warn`：仅抑制 `INF` 级别的 `starting scan`/`scanned` 日志，保留 `WRN`/`ERROR`，退出码 `0`/`1`/`2` 语义不变；需要排查扫描过程时去掉该参数即可。
- 文档、环境检查 `C06a` 与恢复步骤明确 `betterleaks -V` 输出为裸 SemVer（如 `2.0.3`，无命令名前缀），自动化按裸 SemVer 解析主版本 ≥ 2。
- 保持 Betterleaks「可选安全增强」定位：缺失 `INFO`、不阻塞核心闭环，未安装时 `/memory-audit` 回退 `rg` 正则；`.betterleaksignore` 基线仍仅注释并由扫描显式 `--ignore-file`。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.1.1`；CHANGELOG 新增 `1.1.0 → 1.1.1` 合并矩阵；README/升级指南同步版本；反馈文件保留为临时文档不纳入项目提交。

## 改动 / 证据

- `[stated]` 反馈来源：`telegram-iv-bot` 升级执行者提交的 `UPSTREAM_FEEDBACK_MEMORY_SYSTEM_1_1_0.md`（用户转交，2026-12-28）；实际在 Windows/PowerShell 7 + Betterleaks v2.0.3 运行记忆/命令与暂存区扫描 0 findings，markdownlint/lychee 通过；建议补 `--log-level warn`（可选）、注明 `-V` 裸 SemVer 与保持可选定位。
- `[observed]` 本地复测 Betterleaks v2.0.3：`fs .memory .opencode/commands --redact --no-banner --log-level warn --validate=false --analyze=false --ignore-file .betterleaksignore` 退出码 0 且无 stderr `INF` 日志；含命中夹具仍输出 `WRN leaks found` 且退出码 1；`betterleaks -V` 输出 `2.0.3`。
- `[observed]` 变更见 refs；验证 `markdownlint-cli2`、`lychee --offline`、`git diff --check` 通过。

## 踩坑 / 已排除方案

- `--no-banner` 只去掉 banner，不关闭 `INF` 日志；静默自动化统一加 `--log-level warn` 而非用 shell 重定向吞掉错误输出。
- 不将 `betterleaks -V` 当带前缀字符串解析；按裸 SemVer 处理。
- 不因引入泄露扫描而把 Betterleaks 变成核心必需依赖或阻塞未安装项目。
