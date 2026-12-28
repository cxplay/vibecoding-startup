# 不变量与验证清单（修改前必读）

> 本文件是阅读提示与检查命令，不是权威来源：**行为事实以现行仓库文件、验证命令输出与权威文档为准；操作约束以 `AGENTS.md`（已按需拆分时含其索引指向的切片/同名存根）为准**。若与本文件冲突，以 `AGENTS.md` 与项目权威文档/测试为准。
>
> 项目不变量只在 `AGENTS.md`「不可破坏的不变量」维护一份（按需拆分时不变量始终保留根文件）；这里只放链接与检查命令，避免双写漂移。

## 项目不变量速查

- 完整不变量与权威说明：[`AGENTS.md`](../../AGENTS.md)「不可破坏的不变量」
- 修改前检查命令（仓库根执行）：

```powershell
# 若已安装 betterleaks v2+（可选）：先做泄露扫描；0 继续，1 停止并只报告位置，2 工具错误
betterleaks fs .memory .opencode/commands --redact --no-banner --log-level warn --validate=false --analyze=false --ignore-file .betterleaksignore
markdownlint-cli2
lychee --offline --no-progress README.md AGENTS.md ENVIRONMENT_CHECKLIST.md docs/ai-development-workflow.md docs/adapt-to-project.md docs/memory-system-design-philosophy.md .memory/README.md .memory/index.md .memory/rules.md
# 若存在按需切片目录 docs/agents/（模板目标项目为 doc/agents/），将其 *.md 加入 lychee/占位检查/扫描路径
rg --hidden --no-ignore -n --glob '!.memory/archive/**' '<!-- TODO\(project\):' AGENTS.md .memory docs/ai-development-workflow.md ENVIRONMENT_CHECKLIST.md
rg --hidden --no-ignore -n "memory-system-philosophy|memory-system-design-philosophy|哲学依据" template
```

- 上述占位注释检索根自举文档应为 0 命中；`template/` 保留预期项目占位注释，且不应包含设计哲学路径/链接或根记忆内容。
- 会话启动读取后、收尾/切换任务/`/recap` 前与提交前默认运行会话检查：`pwsh -NoProfile -File scripts/session-check.ps1`（只读；提交前须在 `git add` 暂存后运行并确认暂存区 Betterleaks `PASS`，门禁 `FAIL` 停止；`SKIP` 说明原因，普通收尾 `FAIL` 处理或明确报告；同一 `HEAD`/工作区/暂存区未变可复用结果；见 `AGENTS.md`「会话启动/收尾检查」与 `docs/ai-development-workflow.md` 第 5.4 节）。

## 工作流与安全（通用）

- [ ] 先核对 `AGENTS.md` 与项目权威文档，再修改模板/文档/配置。
- [ ] 记忆写入遵守 `AGENTS.md`「记忆写入权限」所选等级（默认 L2）：L2 下允许自动写 `state/current.md`、`state/open-issues.md`、`state/pending.md` 草稿、已验证 `devlog/` 与 `handoffs/`；`decisions/`/`incidents/`/`rules.md` 正式条目仍需用户确认或显式命令；用户当前会话指令/禁止优先；写入前过 `.memory/README.md`「写入决策门」并标注来源标签，不写推测或无关细节，不洗白来源标签。
- [ ] 待确认草稿遵守 `proposal_status` 与 `evidence_source` 分离；提升时保留原 `evidence_source` 并留下 `[x] 已提升 → <路径>（确认人/日期）` 痕迹；`pending` 未处理摘要不作为事实。
- [ ] 证据冲突按优先序（现行代码/测试/权威规格 > `[observed]` > `[stated]` > `[inferred]` > `[suggested]`/pending）比较，不按新旧决定；`reopen_when` 条件出现时标 `needs_review` 复核。
- [ ] 修改文件前先查 `.memory/rules.md` 索引与引用当前路径/症状的记忆；记忆与现场冲突时以现行仓库/权威文档为准，不按新旧决定，必要时报告并询问；`state/pending.md` 草稿不作为事实引用。
- [ ] 不把密钥、token、私钥、真实凭据写入 `.memory/`、日志、提交或仓库；日志/记忆中的敏感 URL 去凭据与查询参数；不记录与项目无关的个人特质/人格/价值观评价；仓库内记忆默认视为与仓库同等可见，写入前先做隐私审阅。
- [ ] 会话启动读取后、收尾/切换任务/`/recap` 前与提交前默认运行 `scripts/session-check.ps1`（若存在；提交前须在 `git add` 暂存后运行并确认暂存区 Betterleaks `PASS`，门禁 `FAIL` 停止；`-Skip*`/`no staged changes` 或脚本未覆盖的必需检查不能替代补跑）；`SKIP` 说明原因，普通收尾 `FAIL` 处理或在汇报/交接中明确，不自动修复/提交、不绕过检查；无脚本时回退本文件最小命令。
- [ ] 如已安装 `betterleaks`（可选，缺失不阻塞），验证/提交前先扫描 `.memory/`、`.opencode/commands/` 与暂存区（放在 `markdownlint-cli2` 之前；命令、退出码与可接受字串处理见 `docs/ai-development-workflow.md` 第 10.4 节）；发现疑似泄漏只报告位置、不打印内容，未经用户确认不添加忽略、不改写历史。
- [ ] `.memory/`、`.opencode/`、`opencode.json` 不参与项目构建或发布脚本。
- [ ] `.memory/` 必须随代码提交，不加入 `.gitignore`。
- [ ] 改动涉及模板不变量、记忆规则或产物边界时，同步更新 `AGENTS.md` 对应章节、模板内规则与权威文档/验证命令；本文件不重复维护不变量全文。

## 已知预算例外（INFO）

<!-- 可选：已确认接受的软预算例外在此登记（注释外列表项才有效），供 /memory-audit 识别；未登记的超限将提示 WARN。格式示例（`AGENTS.md` 超阈值可优先用 /agents-md-slice 无损拆分或登记 INFO 例外）：
- `<相对路径>`：<当前非空行>/<上限> 非空行；原因：<原因>；复核条件：<如 模板规则变化或该文件结构变化时复核>；记录人/日期：<user> / YYYY-MM-DD
-->

## 模板本地化基线（可选）

- base_template_release: 1.6.0
- localized_scope: full
- os_shell: cross-platform（Windows/Linux/macOS）；会话脚本 PowerShell 7+（pwsh）
- doc_dir: docs
- session_script: scripts/session-check.ps1
- required_tools: OpenCode（opencode/opencode-cli）、Git、ripgrep（rg）、PowerShell 7+（pwsh）
- optional_tools: markdownlint-cli2、lychee、betterleaks、yq、glow、delta、fzf（缺失 INFO/SKIP，不阻塞）
- agents_mode: sliced
- excluded_items: 无（维护仓库保护模式不处理 template/** 与维护者文档）
- last_localized: 2026-12-29
- devlog: .memory/devlog/2026/12/20261229-root-template-localization-baseline.md

## 备注

- 本清单是给 agent 的阅读提示，实际验证命令输出、仓库文件与 `AGENTS.md` 才是最终判据。
