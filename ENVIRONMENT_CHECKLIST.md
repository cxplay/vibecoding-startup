# 开发环境检查清单（Agent 用）

> 用法：把本文件交给 agent，并说明「按 `ENVIRONMENT_CHECKLIST.md` 检查当前环境」。
> 目的：切换机器/重装系统后，快速判断当前开发环境是否满足本项目的 AI 开发工作流、手动记忆管理和构建要求。
> 恢复/安装方法见 [`docs/ai-development-workflow.md`](docs/ai-development-workflow.md) 第 10 章；本清单只负责**检查**。
> 模板说明：标有项目占位注释（HTML 注释）的部分由项目适配时分析仓库后补全。

## 执行规则（给 agent）

- **只检查，不修复**：不要安装/升级/卸载工具，不要修改 `opencode.json`、`PATH`、环境变量、profile、`.memory/`、git 状态或任何文件；不要重启服务；不要提交。
- 先判断操作系统，只执行「通用检查」+ 当前系统章节；不要跨系统执行命令。
- 优先只读命令与版本查询；默认不跑完整构建/测试、下载或上传。`markdownlint-cli2`、`lychee --offline`、本地 `opencode api get /api/info` 与（若已安装）只读 `betterleaks` 扫描属于检查项，可以执行。执行命令后同时核对退出码（PowerShell 用 `$LASTEXITCODE` 或 `$?`，Unix 用 `$?`）。
- 不打印任何密钥、token、私钥或环境变量值；只报告名称/路径/版本。`betterleaks` 扫描必须带 `--redact --no-banner --validate=false --analyze=false`，自动化或希望静默输出时可加 `--log-level warn`（只抑制 `INF` 日志，不改变退出码）；只报告命中路径/行号/规则 ID，不复述匹配内容；禁止使用 `-v`/`--validate`/`-a`/`--analyze`（会联系 provider，可能发送检测到的凭据）。
- 每条检查输出 `PASS`、`FAIL` 或 `INFO`：
  - **核心必需项**（OpenCode 二选一、Git、ripgrep）不满足记 `FAIL`；
  - **质量工具**（Node/npm、`markdownlint-cli2`、`lychee`）缺失记 `INFO`；已安装但检查命令失败记 `FAIL`；
  - **安全增强（可选推荐）**（`betterleaks`）：缺失记 `INFO`；已安装但扫描命令错误/不完整（退出码 `2`）记 `FAIL`；发现疑似泄漏（退出码 `1`）记 `FAIL`，只报告位置并提示按 `docs/ai-development-workflow.md` 第 10.4 节处理（疑似真实凭据安全处理；可接受字串由用户确认后最小范围放行），本清单不自行修复；
  - **可选推荐工具**（`yq`、`glow`、`delta`、`fzf`）、提示信息或需要人工在 TUI 确认的项记 `INFO`。
  - 不要因 `FAIL` 擅自善后，只报告证据与影响。
- 最后输出汇总表与一句结论；表格列：`编号 | 结果 | 证据/说明`。

## 通用检查（所有系统）

### 仓库文件与 OpenCode 项目配置

- [ ] **C01 仓库根目录**：当前目录是仓库根（存在 `AGENTS.md`、`opencode.json` 或 `opencode.jsonc` 或 `.opencode/opencode.json(c)`、`.memory/`、`.opencode/commands/`、`docs/ai-development-workflow.md`）；若存在按需切片目录 `docs/agents/`，检查根 `AGENTS.md` 有对应索引/标记且切片链接有效（没有则记 `INFO` 提示 `/agents-md-slice` 或忽略）。
- [ ] **C02 项目 OpenCode 配置**：按 OpenCode 合并优先级检查生效的项目配置（`.opencode/opencode.json(c)` 覆盖根目录 `opencode.json(c)`）：可解析，`compaction.auto === false`；`instructions` 未重复列出 `AGENTS.md`、未列出按需切片 `docs/agents/**`（OpenCode 自动加载根目录 `AGENTS.md`，切片由根索引按需读取），agent `system` 未复制其内容。`permissions` 若包含拒绝 `git push *` 的规则记 `PASS`，缺失记 `INFO` 并提示。
- [ ] **C03 自定义命令**：`.opencode/commands/` 下存在核心 6 个命令 `recap.md`、`resume.md`、`remember.md`、`checkpoint.md`、`memory-audit.md`、`commit.md`；可选命令 `agents-md-slice.md`、`template-localization.md` 存在时一并校验（新模板默认包含，老项目/裁剪项目可缺省或记 `INFO`）；每个已存在命令含合法 YAML frontmatter（含 `description`、`subagent: false`）并含 `$ARGUMENTS` 占位符（`memory-audit.md` 的 `$ARGUMENTS` 用于可选继任演练参数）。
- [ ] **C04 手动记忆结构**：`.memory/VERSION`（含合法 `memory_schema`/`template_release`）、`.memory/README.md`、`.memory/index.md`、`.memory/rules.md`、`.memory/state/{current,verify,open-issues,pending}.md`、`.memory/decisions/TEMPLATE.md`、`.memory/devlog/TEMPLATE.md`、`.memory/handoffs/{README,TEMPLATE}.md`、`.memory/incidents/{README,TEMPLATE}.md`、`.memory/archive/{README,INDEX}.md`，以及 `decisions/`、`devlog/`、`handoffs/`、`incidents/`、`archive/` 目录均存在；日期类文件采用 `YYYY/MM/YYYYMMDD-<slug>.md` 分片。
- [ ] **C05 Markdown 配置**：根目录存在 `.markdownlint-cli2.jsonc`（自动发现名，不是 `.markdownlint-cli2.json`）；其中包含 `.memory/**/*.md` 与 `.opencode/commands/*.md` 的 globs，并按项目配置构建/缓存目录忽略项。
- [ ] **C06 隐藏目录检索**：`.memory/` 与 `.opencode/` 是隐藏目录。`rg --hidden --no-ignore -n "记忆" .memory` 能返回结果；PowerShell 用 `Get-ChildItem -Force .memory`、Unix 用 `ls -A .memory` 能看到文件（不能因普通搜索无结果判为缺失）。
- [ ] **C06a 泄露扫描（安全增强，可选）**：若已安装 `betterleaks`（用 `betterleaks -V` 确认 v2+；输出为裸 SemVer 如 `2.0.3`，无命令名前缀），运行只读扫描：`betterleaks fs .memory .opencode/commands --redact --no-banner --log-level warn --validate=false --analyze=false --ignore-file .betterleaksignore`（若 `.betterleaksignore` 不存在则省略该参数并提示模板基线缺失；若存在按需切片目录 `docs/agents/` 可将其加入扫描范围，勿扫描 `.`）。不要直接扫描 `.`（会包含 `.git`）。按退出码判定：`0` 记 `PASS`；`1` 记 `FAIL`（疑似泄漏；只报告路径/行号/规则 ID，不打印或复述匹配内容，并提示处理方式：疑似真实凭据建议立即轮换/撤销并移除；若为可接受字串，须先由用户确认，再按 [`docs/ai-development-workflow.md`](docs/ai-development-workflow.md) 第 10.4 节用行内 `betterleaks:allow` 或 `.betterleaksignore` 精确值指纹最小范围处理；本清单只检查不修复）；`2` 记 `FAIL`（工具/扫描错误或不完整）；未安装记 `INFO`（核心闭环不依赖；`/memory-audit` 仍可用 `rg` 正则兜底）。
- [ ] **C07 Markdown 检查（质量项）**：若已安装 `markdownlint-cli2` 与 `lychee`，运行 `markdownlint-cli2`（退出码 0）与 `lychee --offline --no-progress docs/ai-development-workflow.md .memory/README.md`（若存在按需切片目录 `docs/agents/` 一并传入其 `*.md`；无错误链接），失败记 `FAIL`；任一工具缺失记 `INFO`（说明核心闭环不依赖它们）。
- [ ] **C08 Git 信息（INFO）**：报告当前分支、`git rev-parse --short HEAD`、`git status --short` 是否有未提交改动；工作区有改动不影响环境检查通过。
- [ ] **C09 适配占位（INFO）**：用 `rg --hidden --no-ignore -n --glob '!.memory/archive/**' '<!-- TODO\(project\):' AGENTS.md .memory docs/ai-development-workflow.md ENVIRONMENT_CHECKLIST.md` 检查根自举文档是否仍有未填写的项目占位注释（归档已排除）；有则提示项目尚未完成适配（不影响工具链检查）。模板内预期占位在 `template/` 下单独核对。
- [ ] **C10 记忆写入权限（INFO）**：`AGENTS.md`「记忆写入权限」中存在当前等级（`L0`–`L3` 之一，默认 `L2`），且与 `.memory/README.md`「写入权限等级」定义一致；若等级缺失或不是合法值记 `INFO`，提醒由用户亲自选择/修改，不要擅自改动等级。

### 工具链版本参考

以下为通用工作流工具的分级；项目构建/开发工具在项目占位注释处补充。版本较新/较旧但能正常工作记 `PASS` 并注明版本；核心必需项缺失或版本命令失败记 `FAIL`，质量/可选工具缺失记 `INFO`、已安装但检查失败记 `FAIL`。安装/恢复命令见 [`docs/ai-development-workflow.md`](docs/ai-development-workflow.md) 第 10 章。

| 工具 | 分级 | 要求 / 说明 |
|---|---|---|
| OpenCode CLI（`opencode` 或 `opencode-cli`） | 核心必需（二选一） | V2（`--version` 可运行）；项目命令与 compaction 配置依赖 |
| Git | 核心必需 | 可用；`/recap` 核对历史、提交 `.memory` |
| ripgrep (`rg`) | 核心必需 | 支持 `--hidden` / `--no-ignore`；检索记忆 |
| Node.js（或版本管理器管理的 Node）与 `npm` | 质量工具 | 用于安装/运行 `markdownlint-cli2`；确保非交互 shell 可见 |
| `markdownlint-cli2` | 质量工具 | Markdown 检查 |
| `lychee` | 质量工具 | 本地链接检查 |
| `betterleaks`（v2+，可选推荐） | 安全增强 | 扫描 `.memory/`、`.opencode/commands/` 与暂存区中的机密；使用 `--redact` 与显式 `--ignore-file .betterleaksignore`；缺失记 `INFO` |
| `yq` | 可选推荐（v4） | 校验 YAML/frontmatter |
| `glow` | 可选推荐（人工阅读 Markdown） | 预览 `.memory/` 文档 |
| `delta` | 可选推荐 | 更清晰的 `git diff` |
| `fzf` | 可选推荐 | 人工选择 handoff |
| 项目开发/构建/发布工具 | 由项目适配时补充 | 运行时、编译器、包管理器、测试工具等（见项目占位注释） |

## Windows

### Windows Shell 与 OpenCode

- [ ] **W01 Shell 与编码**：`$PSVersionTable.PSEdition` 为 `Core` 且 `PSVersion` ≥ 7（若项目脚本要求 PowerShell 7）；控制台输出编码为 UTF-8。检查示例：`$PSVersionTable.PSEdition; $PSVersionTable.PSVersion; [Console]::OutputEncoding.WebName; $OutputEncoding.WebName`。`WebName` 不为 `utf-8` 记 `FAIL`（中文输出可能乱码）；非 Core 7+ 按项目要求判定并注明证据。
- [ ] **W02 OpenCode CLI**：`opencode --version` 或 `opencode-cli --version` 返回 V2.x 且退出码为 0；`opencode api get /api/info` 返回运行中的服务 JSON（服务未启动/连接失败记 `INFO`，说明服务状态，不判 `FAIL`）；`Get-Command opencode` 可用（若只有 `opencode-cli`、缺少 `opencode` shim，记 `INFO`，说明手动 compaction 命令需用 `opencode-cli` 或补 shim）。
- [ ] **W03 命令注册（INFO/人工确认）**：在 OpenCode TUI 输入 `/` 可见 `recap`、`resume`、`remember`、`checkpoint`、`memory-audit`、`commit`（新模板另含可选 `agents-md-slice`、`template-localization`）；必要时提示执行 `/reload`。agent 无法自动确认时记 `INFO`，不要改文件。

### Windows 工具链

- [ ] **W04 必需工具（核心）**：检查 `opencode` 或 `opencode-cli`（二选一）、`git`、`rg` 均存在且版本命令退出码为 0；任一缺失或报错记 `FAIL`。

  ```powershell
  foreach ($t in @('git','rg')) {
    $c = Get-Command $t -ErrorAction SilentlyContinue
    if ($c) { & $t --version; "EXIT: $LASTEXITCODE" } else { "MISSING: $t" }
  }
  $oc = Get-Command opencode -ErrorAction SilentlyContinue
  if (-not $oc) { $oc = Get-Command opencode-cli -ErrorAction SilentlyContinue }
  if ($oc) { & $oc.Source --version; "EXIT: $LASTEXITCODE" } else { "MISSING: opencode / opencode-cli" }
  ```

- [ ] **W05 质量、安全与可选工具（INFO；已安装但检查失败记 FAIL）**：逐项检查 `node`、`npm`、`markdownlint-cli2`、`lychee`（质量工具）、`betterleaks`（安全增强，可选推荐）与 `yq`、`glow`、`delta`、`fzf`（可选推荐）。缺失记 `INFO`；已安装但版本/帮助命令失败记 `FAIL`。

  ```powershell
  foreach ($t in 'node','npm','markdownlint-cli2','lychee','betterleaks','yq','glow','delta','fzf') {
    $c = Get-Command $t -ErrorAction SilentlyContinue
    if ($c) { "{0}: {1}" -f $t, $c.Source } else { "MISSING (INFO): $t" }
  }
  ```

- [ ] **W06 非交互 PATH（INFO）**：若使用 Node 版本管理器，检查当前非交互 shell 能否解析 `node`、`npm`、`markdownlint-cli2`；仅交互 profile 生效时记 `INFO`，说明干净启动可能失效。
- [ ] **W07 项目工具**：本项目是纯 Markdown 模板仓库，无额外构建工具；验证依赖 `markdownlint-cli2`、`lychee`、`rg`（见根 `AGENTS.md`「环境与常用命令」）；`betterleaks` 为可选安全增强（见 C06a，缺失不阻塞）。

## Linux

### Linux Shell 与 OpenCode

- [ ] **L01 系统与 Shell**：`uname -s` 为 `Linux`；记录 OpenCode shell 使用的 `$SHELL`；`command -v pwsh` 存在（仅当项目脚本需要 PowerShell 时必需，否则 `INFO`）。
- [ ] **L02 OpenCode CLI**：`opencode --version` 返回 V2.x 且退出码 0；`opencode api get /api/info` 返回运行中的服务 JSON（服务未启动/连接失败记 `INFO`）；`command -v opencode` 指向可用可执行文件；若只安装 `opencode-cli` 则按二选一处理并注明。
- [ ] **L03 命令注册（INFO/人工确认）**：在 OpenCode TUI `/` 列表确认核心 6 个命令（新模板另含可选 `agents-md-slice`、`template-localization`）；无法自动确认则记 `INFO`。

### Linux 工具链

- [ ] **L04 必需工具（核心）**：`command -v` 与版本/退出码检查：`opencode` 或 `opencode-cli`（二选一）、`git`、`rg`；任一缺失或报错记 `FAIL`。

  ```bash
  for t in git rg; do
    if command -v "$t" >/dev/null 2>&1; then "$t" --version; echo "EXIT: $?"; else echo "MISSING: $t"; fi
  done
  oc=$(command -v opencode || command -v opencode-cli)
  if [ -n "$oc" ]; then "$oc" --version; echo "EXIT: $?"; else echo "MISSING: opencode / opencode-cli"; fi
  ```

- [ ] **L05 质量、安全与可选工具（INFO；已安装但检查失败记 FAIL）**：检查 `node`、`npm`、`markdownlint-cli2`、`lychee`（质量工具）、`betterleaks`（安全增强，可选推荐）与 `yq`、`glow`、`delta`、`fzf`（可选推荐）。缺失记 `INFO`；已安装但版本/帮助命令失败记 `FAIL`。

  ```bash
  for t in node npm markdownlint-cli2 lychee betterleaks yq glow delta fzf; do
    if command -v "$t" >/dev/null 2>&1; then echo "$t: $(command -v "$t")"; else echo "MISSING (INFO): $t"; fi
  done
  ```

- [ ] **L06 Node / npm 全局工具（INFO）**：若使用 Node 版本管理器，检查当前非交互 shell 能否解析 `node`、`npm`、`markdownlint-cli2`；仅交互 profile 生效时记 `INFO`。
- [ ] **L07 项目工具**：本项目是纯 Markdown 模板仓库，无额外构建工具；验证依赖 `markdownlint-cli2`、`lychee`、`rg`（见根 `AGENTS.md`「环境与常用命令」）；`betterleaks` 为可选安全增强（见 C06a，缺失不阻塞）。

## macOS

### macOS Shell 与 OpenCode

- [ ] **M01 系统与 Shell**：`uname -s` 为 `Darwin`；记录 OpenCode shell 使用的 `$SHELL` 与架构（`uname -m`）；`command -v pwsh` 存在（仅当项目脚本需要 PowerShell 时必需，否则 `INFO`）。
- [ ] **M02 OpenCode CLI**：`opencode --version` 返回 V2.x 且退出码 0；`opencode api get /api/info` 返回运行中的服务 JSON（服务未启动/连接失败记 `INFO`）；`command -v opencode` 指向可用可执行文件；若只安装 `opencode-cli` 则按二选一处理并注明。
- [ ] **M03 命令注册（INFO/人工确认）**：在 OpenCode TUI `/` 列表确认核心 6 个命令（新模板另含可选 `agents-md-slice`、`template-localization`）；无法自动确认则记 `INFO`。

### macOS 工具链

- [ ] **M04 必需工具（核心）**：检查 `opencode` 或 `opencode-cli`（二选一）、`git`、`rg` 存在且版本命令退出码为 0；同时记录 Homebrew 前缀（Apple Silicon `/opt/homebrew/bin`、Intel `/usr/local/bin`）是否在当前 PATH 中；任一核心工具缺失或报错记 `FAIL`。

  ```bash
  for t in git rg; do
    if command -v "$t" >/dev/null 2>&1; then "$t" --version; echo "EXIT: $?"; else echo "MISSING: $t"; fi
  done
  oc=$(command -v opencode || command -v opencode-cli)
  if [ -n "$oc" ]; then "$oc" --version; echo "EXIT: $?"; else echo "MISSING: opencode / opencode-cli"; fi
  echo "PATH=$PATH"
  ```

- [ ] **M05 质量、安全与可选工具（INFO；已安装但检查失败记 FAIL）**：检查 `node`、`npm`、`markdownlint-cli2`、`lychee`（质量工具）、`betterleaks`（安全增强，可选推荐）与 `yq`、`glow`、`delta`、`fzf`（可选推荐）。缺失记 `INFO`；已安装但版本/帮助命令失败记 `FAIL`。

  ```bash
  for t in node npm markdownlint-cli2 lychee betterleaks yq glow delta fzf; do
    if command -v "$t" >/dev/null 2>&1; then echo "$t: $(command -v "$t")"; else echo "MISSING (INFO): $t"; fi
  done
  ```

- [ ] **M06 Node / npm 全局工具（INFO）**：若使用 Node 版本管理器，检查非交互 shell 能否解析 `node`、`npm`、`markdownlint-cli2`；缺失或仅 profile 生效记 `INFO`。
- [ ] **M07 项目工具**：本项目是纯 Markdown 模板仓库，无额外构建工具；验证依赖 `markdownlint-cli2`、`lychee`、`rg`（见根 `AGENTS.md`「环境与常用命令」）；`betterleaks` 为可选安全增强（见 C06a，缺失不阻塞）。

## 最终报告模板

```text
环境检查结果（<OS> / <shell> / OpenCode <version>）
PASS: N
FAIL: [...]（仅核心必需项缺失或已安装检查失败；若为空写 无）
INFO: [...]（含缺失的质量/可选工具、服务未启动等提示）
核心闭环：可用 / 存在阻塞（列出最小修复项，仅报告，不执行）
质量检查：完整 / 缺少部分工具（仅报告，不执行修复）
安全扫描：通过 / 未安装（INFO）/ 发现疑似泄漏或扫描错误（FAIL，见 C06a）
```

只报告检查结果与证据；除非用户明确要求，不要执行任何修复动作。
