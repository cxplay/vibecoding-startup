# 开发环境检查清单（Agent 用）

> 用法：把本文件交给 agent，并说明「按 `ENVIRONMENT_CHECKLIST.md` 检查当前环境」。
> 目的：切换机器/重装系统后，快速判断当前开发环境是否满足本项目的 AI 开发工作流、手动记忆管理和构建要求。
> 恢复/安装方法见 [`docs/ai-development-workflow.md`](docs/ai-development-workflow.md) 第 10 章；本清单只负责**检查**。
> 模板说明：标有项目占位注释（HTML 注释）的部分由项目适配时分析仓库后补全。

## 执行规则（给 agent）

- **只检查，不修复**：不要安装/升级/卸载工具，不要修改 `opencode.json`、`PATH`、环境变量、profile、`.memory/`、git 状态或任何文件；不要重启服务；不要提交。
- 先判断操作系统，只执行「通用检查」+ 当前系统章节；不要跨系统执行命令。
- 优先只读命令与版本查询；默认不跑完整构建/测试、下载或上传。`markdownlint-cli2`、`lychee --offline` 和本地 `opencode api get /api/info` 属于检查项，可以执行。执行命令后同时核对退出码（PowerShell 用 `$LASTEXITCODE` 或 `$?`，Unix 用 `$?`）。
- 不打印任何密钥、token、私钥或环境变量值；只报告名称/路径/版本。
- 每条检查输出 `PASS`、`FAIL` 或 `INFO`：
  - **核心必需项**（OpenCode 二选一、Git、ripgrep）不满足记 `FAIL`；
  - **质量工具**（Node/npm、`markdownlint-cli2`、`lychee`）缺失记 `INFO`；已安装但检查命令失败记 `FAIL`；
  - **可选推荐工具**（`yq`、`glow`、`delta`、`fzf`）、提示信息或需要人工在 TUI 确认的项记 `INFO`。
  - 不要因 `FAIL` 擅自善后，只报告证据与影响。
- 最后输出汇总表与一句结论；表格列：`编号 | 结果 | 证据/说明`。

## 通用检查（所有系统）

### 仓库文件与 OpenCode 项目配置

- [ ] **C01 仓库根目录**：当前目录是仓库根（存在 `AGENTS.md`、`opencode.json` 或 `opencode.jsonc` 或 `.opencode/opencode.json(c)`、`.memory/`、`.opencode/commands/`、`docs/ai-development-workflow.md`）。
- [ ] **C02 项目 OpenCode 配置**：按 OpenCode 合并优先级检查生效的项目配置（`.opencode/opencode.json(c)` 覆盖根目录 `opencode.json(c)`）：可解析，`compaction.auto === false`；`instructions` 未重复列出 `AGENTS.md`，agent `system` 未复制其内容（OpenCode 自动加载根目录 `AGENTS.md`）。`permissions` 若包含拒绝 `git push *` 的规则记 `PASS`，缺失记 `INFO` 并提示。
- [ ] **C03 自定义命令**：`.opencode/commands/` 下存在 `recap.md`、`resume.md`、`remember.md`、`checkpoint.md`、`memory-audit.md`、`commit.md`；每个文件含合法 YAML frontmatter（含 `description`、`subagent: false`）并含 `$ARGUMENTS` 占位符（`memory-audit.md` 的 `$ARGUMENTS` 用于可选继任演练参数）。
- [ ] **C04 手动记忆结构**：`.memory/VERSION`（含合法 `memory_schema`/`template_release`）、`.memory/README.md`、`.memory/index.md`、`.memory/rules.md`、`.memory/state/{current,verify,open-issues,pending}.md`、`.memory/decisions/TEMPLATE.md`、`.memory/devlog/TEMPLATE.md`、`.memory/handoffs/{README,TEMPLATE}.md`、`.memory/incidents/{README,TEMPLATE}.md`、`.memory/archive/{README,INDEX}.md`，以及 `decisions/`、`devlog/`、`handoffs/`、`incidents/`、`archive/` 目录均存在；日期类文件采用 `YYYY/MM/YYYYMMDD-<slug>.md` 分片。
- [ ] **C05 Markdown 配置**：根目录存在 `.markdownlint-cli2.jsonc`（自动发现名，不是 `.markdownlint-cli2.json`）；其中包含 `.memory/**/*.md` 与 `.opencode/commands/*.md` 的 globs，并按项目配置构建/缓存目录忽略项。
- [ ] **C06 隐藏目录检索**：`.memory/` 与 `.opencode/` 是隐藏目录。`rg --hidden --no-ignore -n "记忆" .memory` 能返回结果；PowerShell 用 `Get-ChildItem -Force .memory`、Unix 用 `ls -A .memory` 能看到文件（不能因普通搜索无结果判为缺失）。
- [ ] **C07 Markdown 检查（质量项）**：若已安装 `markdownlint-cli2` 与 `lychee`，运行 `markdownlint-cli2`（退出码 0）与 `lychee --offline --no-progress docs/ai-development-workflow.md .memory/README.md`（无错误链接），失败记 `FAIL`；任一工具缺失记 `INFO`（说明核心闭环不依赖它们）。
- [ ] **C08 Git 信息（INFO）**：报告当前分支、`git rev-parse --short HEAD`、`git status --short` 是否有未提交改动；工作区有改动不影响环境检查通过。
- [ ] **C09 适配占位（INFO）**：用 `rg --hidden --no-ignore -n '<!-- TODO\(project\):' AGENTS.md .memory docs/ai-development-workflow.md ENVIRONMENT_CHECKLIST.md` 检查根自举文档是否仍有未填写的项目占位注释；有则提示项目尚未完成适配（不影响工具链检查）。模板内预期占位在 `template/` 下单独核对。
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
| `yq` | 可选推荐（v4） | 校验 YAML/frontmatter |
| `glow` | 可选推荐（人工阅读 Markdown） | 预览 `.memory/` 文档 |
| `delta` | 可选推荐 | 更清晰的 `git diff` |
| `fzf` | 可选推荐 | 人工选择 handoff |
| 项目开发/构建/发布工具 | 由项目适配时补充 | 运行时、编译器、包管理器、测试工具等（见项目占位注释） |

## Windows

### Windows Shell 与 OpenCode

- [ ] **W01 Shell 与编码**：`$PSVersionTable.PSEdition` 为 `Core` 且 `PSVersion` ≥ 7（若项目脚本要求 PowerShell 7）；控制台输出编码为 UTF-8。检查示例：`$PSVersionTable.PSEdition; $PSVersionTable.PSVersion; [Console]::OutputEncoding.WebName; $OutputEncoding.WebName`。`WebName` 不为 `utf-8` 记 `FAIL`（中文输出可能乱码）；非 Core 7+ 按项目要求判定并注明证据。
- [ ] **W02 OpenCode CLI**：`opencode --version` 或 `opencode-cli --version` 返回 V2.x 且退出码为 0；`opencode api get /api/info` 返回运行中的服务 JSON（服务未启动/连接失败记 `INFO`，说明服务状态，不判 `FAIL`）；`Get-Command opencode` 可用（若只有 `opencode-cli`、缺少 `opencode` shim，记 `INFO`，说明手动 compaction 命令需用 `opencode-cli` 或补 shim）。
- [ ] **W03 命令注册（INFO/人工确认）**：在 OpenCode TUI 输入 `/` 可见 `recap`、`resume`、`remember`、`checkpoint`、`memory-audit`、`commit`；必要时提示执行 `/reload`。agent 无法自动确认时记 `INFO`，不要改文件。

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

- [ ] **W05 质量与可选工具（INFO；已安装但检查失败记 FAIL）**：逐项检查 `node`、`npm`、`markdownlint-cli2`、`lychee`（质量工具）与 `yq`、`glow`、`delta`、`fzf`（可选推荐）。缺失记 `INFO`；已安装但版本/帮助命令失败记 `FAIL`。

  ```powershell
  foreach ($t in 'node','npm','markdownlint-cli2','lychee','yq','glow','delta','fzf') {
    $c = Get-Command $t -ErrorAction SilentlyContinue
    if ($c) { "{0}: {1}" -f $t, $c.Source } else { "MISSING (INFO): $t" }
  }
  ```

- [ ] **W06 非交互 PATH（INFO）**：若使用 Node 版本管理器，检查当前非交互 shell 能否解析 `node`、`npm`、`markdownlint-cli2`；仅交互 profile 生效时记 `INFO`，说明干净启动可能失效。
- [ ] **W07 项目工具**：本项目是纯 Markdown 模板仓库，无额外构建工具；验证依赖 `markdownlint-cli2`、`lychee`、`rg`（见根 `AGENTS.md`「环境与常用命令」）。

## Linux

### Linux Shell 与 OpenCode

- [ ] **L01 系统与 Shell**：`uname -s` 为 `Linux`；记录 OpenCode shell 使用的 `$SHELL`；`command -v pwsh` 存在（仅当项目脚本需要 PowerShell 时必需，否则 `INFO`）。
- [ ] **L02 OpenCode CLI**：`opencode --version` 返回 V2.x 且退出码 0；`opencode api get /api/info` 返回运行中的服务 JSON（服务未启动/连接失败记 `INFO`）；`command -v opencode` 指向可用可执行文件；若只安装 `opencode-cli` 则按二选一处理并注明。
- [ ] **L03 命令注册（INFO/人工确认）**：在 OpenCode TUI `/` 列表确认 6 个命令；无法自动确认则记 `INFO`。

### Linux 工具链

- [ ] **L04 必需工具（核心）**：`command -v` 与版本/退出码检查：`opencode` 或 `opencode-cli`（二选一）、`git`、`rg`；任一缺失或报错记 `FAIL`。

  ```bash
  for t in git rg; do
    if command -v "$t" >/dev/null 2>&1; then "$t" --version; echo "EXIT: $?"; else echo "MISSING: $t"; fi
  done
  oc=$(command -v opencode || command -v opencode-cli)
  if [ -n "$oc" ]; then "$oc" --version; echo "EXIT: $?"; else echo "MISSING: opencode / opencode-cli"; fi
  ```

- [ ] **L05 质量与可选工具（INFO；已安装但检查失败记 FAIL）**：检查 `node`、`npm`、`markdownlint-cli2`、`lychee`（质量工具）与 `yq`、`glow`、`delta`、`fzf`（可选推荐）。缺失记 `INFO`；已安装但版本/帮助命令失败记 `FAIL`。

  ```bash
  for t in node npm markdownlint-cli2 lychee yq glow delta fzf; do
    if command -v "$t" >/dev/null 2>&1; then echo "$t: $(command -v "$t")"; else echo "MISSING (INFO): $t"; fi
  done
  ```

- [ ] **L06 Node / npm 全局工具（INFO）**：若使用 Node 版本管理器，检查当前非交互 shell 能否解析 `node`、`npm`、`markdownlint-cli2`；仅交互 profile 生效时记 `INFO`。
- [ ] **L07 项目工具**：本项目是纯 Markdown 模板仓库，无额外构建工具；验证依赖 `markdownlint-cli2`、`lychee`、`rg`（见根 `AGENTS.md`「环境与常用命令」）。

## macOS

### macOS Shell 与 OpenCode

- [ ] **M01 系统与 Shell**：`uname -s` 为 `Darwin`；记录 OpenCode shell 使用的 `$SHELL` 与架构（`uname -m`）；`command -v pwsh` 存在（仅当项目脚本需要 PowerShell 时必需，否则 `INFO`）。
- [ ] **M02 OpenCode CLI**：`opencode --version` 返回 V2.x 且退出码 0；`opencode api get /api/info` 返回运行中的服务 JSON（服务未启动/连接失败记 `INFO`）；`command -v opencode` 指向可用可执行文件；若只安装 `opencode-cli` 则按二选一处理并注明。
- [ ] **M03 命令注册（INFO/人工确认）**：在 OpenCode TUI `/` 列表确认 6 个命令；无法自动确认则记 `INFO`。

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

- [ ] **M05 质量与可选工具（INFO；已安装但检查失败记 FAIL）**：检查 `node`、`npm`、`markdownlint-cli2`、`lychee`（质量工具）与 `yq`、`glow`、`delta`、`fzf`（可选推荐）。缺失记 `INFO`；已安装但版本/帮助命令失败记 `FAIL`。

  ```bash
  for t in node npm markdownlint-cli2 lychee yq glow delta fzf; do
    if command -v "$t" >/dev/null 2>&1; then echo "$t: $(command -v "$t")"; else echo "MISSING (INFO): $t"; fi
  done
  ```

- [ ] **M06 Node / npm 全局工具（INFO）**：若使用 Node 版本管理器，检查非交互 shell 能否解析 `node`、`npm`、`markdownlint-cli2`；缺失或仅 profile 生效记 `INFO`。
- [ ] **M07 项目工具**：本项目是纯 Markdown 模板仓库，无额外构建工具；验证依赖 `markdownlint-cli2`、`lychee`、`rg`（见根 `AGENTS.md`「环境与常用命令」）。

## 最终报告模板

```text
环境检查结果（<OS> / <shell> / OpenCode <version>）
PASS: N
FAIL: [...]（仅核心必需项缺失或已安装检查失败；若为空写 无）
INFO: [...]（含缺失的质量/可选工具、服务未启动等提示）
核心闭环：可用 / 存在阻塞（列出最小修复项，仅报告，不执行）
质量检查：完整 / 缺少部分工具（仅报告，不执行修复）
```

只报告检查结果与证据；除非用户明确要求，不要执行任何修复动作。
