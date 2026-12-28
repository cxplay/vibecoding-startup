# 环境与常用命令

无构建/安装步骤；使用 OpenCode、Git、ripgrep 与 Markdown 检查工具（`betterleaks` 为可选安全增强）。常用验证命令（在仓库根执行；默认先运行会话检查脚本，单条命令仅用于无脚本或补充检查；泄露扫描放在质量检查之前）：

```powershell
# 默认：先运行项目本地化会话检查（提交前须在 git add 暂存后运行；结果处理见「会话启动/收尾检查」）
pwsh -NoProfile -File scripts/session-check.ps1
# 无脚本或仅需补跑单条/子集时再使用以下命令（Betterleaks 放在 markdownlint 之前）
betterleaks fs .memory .opencode/commands --redact --no-banner --log-level warn --validate=false --analyze=false --ignore-file .betterleaksignore
markdownlint-cli2
lychee --offline --no-progress README.md AGENTS.md ENVIRONMENT_CHECKLIST.md docs/ai-development-workflow.md docs/adapt-to-project.md docs/memory-system-design-philosophy.md .memory/README.md .memory/index.md .memory/rules.md
rg --hidden --no-ignore -n '<!-- TODO\(project\):' template
rg --hidden --no-ignore -n "memory-system-philosophy|memory-system-design-philosophy|哲学依据" template
```

- 上述占位注释检索应只命中 `template/` 中预期占位；根自举文档（AGENTS/.memory/docs/ENVIRONMENT）应无占位注释。
- 默认会话检查与结果处理见「会话启动/收尾检查」与 `docs/ai-development-workflow.md` 第 5.4 节；提交前须在 `git add` 暂存后运行并确认暂存区 Betterleaks `PASS`，门禁 `FAIL` 一律停止。
- 完整项目工具分级见 `ENVIRONMENT_CHECKLIST.md`；环境恢复见 `docs/ai-development-workflow.md` 第 10 章。
