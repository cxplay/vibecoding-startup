# 开发环境检查清单（Agent 用）

> 用法：把本文件交给 agent，并说明「按 `ENVIRONMENT_CHECKLIST.md` 检查当前环境」。
> 目的：切换机器/重装系统后，快速判断当前开发环境是否满足本项目的 AI 开发工作流、手动记忆管理和构建要求。
> 恢复/安装方法见 [`doc/ai-development-workflow.md`](doc/ai-development-workflow.md) 第 10 章；本清单只负责**检查**。
> 模板说明：标有「待填写/待项目」的部分由项目适配时分析仓库后补全。

## 执行规则（给 agent）

- **只检查，不修复**：不要安装/升级/卸载工具，不要修改 `opencode.json`、`PATH`、环境变量、profile、`.memory/`、git 状态或任何文件；不要重启服务；不要提交。
- 先判断操作系统，只执行「通用检查」+ 当前系统章节；不要跨系统执行命令。
- 优先只读命令与版本查询；默认不跑完整构建/测试、下载或上传。`markdownlint-cli2`、`lychee --offline` 和本地 `opencode api get /api/info` 属于检查项，可以执行。
- 不打印任何密钥、token、私钥或环境变量值；只报告名称/路径/版本。
- 每条检查输出 `PASS`、`FAIL` 或 `INFO`：必需项不满足记 `FAIL`；可选工具、提示信息或需要人工在 TUI 确认的项记 `INFO`。不要因 `FAIL` 擅自善后，只报告证据与影响。
- 最后输出汇总表与一句结论；表格列：`编号 | 结果 | 证据/说明`。

## 通用检查（所有系统）

### 仓库文件与 OpenCode 项目配置

- [ ] **C01 仓库根目录**：当前目录是仓库根（存在 `AGENTS.md`、`opencode.json` 或 `opencode.jsonc`、`.memory/`、`.opencode/commands/`、`doc/ai-development-workflow.md`）。
- [ ] **C02 项目 OpenCode 配置**：`opencode.json`（或 `opencode.jsonc`）可解析，且 `compaction.auto === false`；`instructions` 未重复列出 `AGENTS.md`，agent `system` 未复制其内容（OpenCode 自动加载根目录 `AGENTS.md`）。
- [ ] **C03 自定义命令**：`.opencode/commands/` 下存在 `recap.md`、`resume.md`、`remember.md`、`checkpoint.md`、`memory-audit.md`、`commit.md`；每个文件含合法 YAML frontmatter（含 `description`、`subagent: false`），除 `memory-audit.md` 外均含 `$ARGUMENTS` 占位符。
- [ ] **C04 手动记忆结构**：`.memory/README.md`、`.memory/index.md`、`.memory/state/{current,verify,open-issues}.md`、`.memory/handoffs/README.md`、`.memory/decisions/`、`.memory/devlog/` 均存在。
- [ ] **C05 Markdown 配置**：根目录存在 `.markdownlint-cli2.jsonc`（自动发现名，不是 `.markdownlint-cli2.json`）；其中包含 `.memory/**/*.md` 与 `.opencode/commands/*.md` 的 globs。
- [ ] **C06 隐藏目录检索**：`.memory/` 与 `.opencode/` 是隐藏目录。`rg --hidden -n "记忆" .memory` 能返回结果；PowerShell 用 `Get-ChildItem -Force .memory`、Unix 用 `ls -A .memory` 能看到文件（不能因普通搜索无结果判为缺失）。
- [ ] **C07 Markdown 检查**：`markdownlint-cli2` 退出码为 0；`lychee --offline --no-progress doc/ai-development-workflow.md .memory/README.md` 无错误链接。
- [ ] **C08 Git 信息（INFO）**：报告当前分支、`git rev-parse --short HEAD`、`git status --short` 是否有未提交改动；工作区有改动不影响环境检查通过。
- [ ] **C09 适配占位（INFO）**：用 `rg --hidden -n "待填写|待项目" AGENTS.md .memory doc ENVIRONMENT_CHECKLIST.md` 检查是否仍有未填写的项目占位；有则提示项目尚未完成适配（不影响工具链检查）。

### 工具链版本参考

以下为通用工作流工具的最低/参考要求；项目构建/开发工具在「待填写」处补充。版本较新/较旧但能正常工作记 `PASS` 并注明版本，版本过旧或缺失记 `FAIL`。安装/恢复命令见 [`doc/ai-development-workflow.md`](doc/ai-development-workflow.md) 第 10 章。

| 工具 | 最低/要求 | 说明 |
|---|---|---|
| OpenCode CLI | V2（`--version` 可运行） | 项目命令与 compaction 配置依赖 |
| Git | 可用 | `/recap` 核对历史、提交 `.memory` |
| ripgrep (`rg`) | 必需，支持 `--hidden` | 检索记忆 |
| Node.js（或版本管理器管理的 Node） | 用于 `markdownlint-cli2` 等 npm 工具 | 确保非交互 shell 可见 |
| `markdownlint-cli2` | 必需 | Markdown 检查 |
| `lychee` | 必需 | 本地链接检查 |
| `yq` | 推荐（v4） | 校验 YAML/frontmatter |
| `glow` | 推荐（人工阅读 Markdown） | 预览 `.memory/` 文档 |
| `delta` | 推荐 | 更清晰的 `git diff` |
| `fzf` | 推荐 | 人工选择 handoff |
| 项目开发/构建/发布工具（待填写） | 按项目要求 | 由项目适配时补充（运行时、编译器、包管理器、测试工具等） |

## Windows

### Windows Shell 与 OpenCode

- [ ] **W01 Shell 版本**：`$PSVersionTable.PSEdition` 为 `Core` 且 `PSVersion` ≥ 7（若项目脚本要求 PowerShell 7）；控制台输出编码为 `utf-8`。
- [ ] **W02 OpenCode CLI**：`opencode --version` 或 `opencode-cli --version` 返回 V2.x；`opencode api get /api/info` 返回运行中的服务 JSON；`Get-Command opencode` 可用（若只有 `opencode-cli`、缺少 `opencode` shim，记 `INFO`，说明手动 compaction 命令需用 `opencode-cli` 或补 shim）。
- [ ] **W03 命令注册（INFO/人工确认）**：在 OpenCode TUI 输入 `/` 可见 `recap`、`resume`、`remember`、`checkpoint`、`memory-audit`、`commit`；必要时提示执行 `/reload`。agent 无法自动确认时记 `INFO`，不要改文件。

### Windows 工具链

- [ ] **W04 必需工具**：用 PowerShell 循环检查以下命令均能 `Get-Command` 并输出版本：`opencode`（或 `opencode-cli`）、`git`、`rg`、`yq`、`glow`、`delta`、`fzf`、`markdownlint-cli2`、`lychee`、`node`、`npm`。任一缺失或报错记 `FAIL`。

  ```powershell
  foreach ($t in 'opencode','opencode-cli','git','rg','yq','glow','delta','fzf','markdownlint-cli2','lychee','node','npm') {
    $c = Get-Command $t -ErrorAction SilentlyContinue
    if ($c) { "{0}: {1}" -f $t, $c.Source } else { "MISSING: $t" }
  }
  ```

- [ ] **W05 非交互 PATH（INFO）**：若使用 Node 版本管理器，检查当前非交互 shell 能否解析 `node`、`npm`、`markdownlint-cli2`；仅交互 profile 生效时记 `INFO`，说明干净启动可能失效。
- [ ] **W06 项目工具（待填写）**：由项目适配时补充必须检查的项目构建/开发工具与版本要求。

## Linux

### Linux Shell 与 OpenCode

- [ ] **L01 系统与 Shell**：`uname -s` 为 `Linux`；记录 OpenCode shell 使用的 `$SHELL`；`command -v pwsh` 存在（仅当项目脚本需要 PowerShell 时必需，否则 `INFO`）。
- [ ] **L02 OpenCode CLI**：`opencode --version` 返回 V2.x；`opencode api get /api/info` 返回运行中的服务 JSON；`command -v opencode` 指向可用可执行文件。
- [ ] **L03 命令注册（INFO/人工确认）**：在 OpenCode TUI `/` 列表确认 5 个记忆命令与 `commit`；无法自动确认则记 `INFO`。

### Linux 工具链

- [ ] **L04 必需工具**：`command -v` 与版本检查：`opencode`、`git`、`rg`、`yq`、`glow`、`delta`、`fzf`、`markdownlint-cli2`、`lychee`、`node`、`npm`；任一缺失或报错记 `FAIL`。

  ```bash
  for t in opencode git rg yq glow delta fzf markdownlint-cli2 lychee node npm; do
    if command -v "$t" >/dev/null 2>&1; then echo "$t: $(command -v "$t")"; else echo "MISSING: $t"; fi
  done
  ```

- [ ] **L05 Node / npm 全局工具（INFO）**：若使用 Node 版本管理器，检查当前非交互 shell 能否解析 `node`、`npm`、`markdownlint-cli2`；仅交互 profile 生效时记 `INFO`。
- [ ] **L06 项目工具（待填写）**：由项目适配时补充必须检查的项目构建/开发工具与版本要求。

## macOS

### macOS Shell 与 OpenCode

- [ ] **M01 系统与 Shell**：`uname -s` 为 `Darwin`；记录 OpenCode shell 使用的 `$SHELL` 与架构（`uname -m`）；`command -v pwsh` 存在（仅当项目脚本需要 PowerShell 时必需，否则 `INFO`）。
- [ ] **M02 OpenCode CLI**：`opencode --version` 返回 V2.x；`opencode api get /api/info` 返回运行中的服务 JSON；`command -v opencode` 指向可用可执行文件。
- [ ] **M03 命令注册（INFO/人工确认）**：在 OpenCode TUI `/` 列表确认 5 个记忆命令与 `commit`；无法自动确认则记 `INFO`。

### macOS 工具链

- [ ] **M04 必需工具**：`command -v` 与版本检查：`opencode`、`git`、`rg`、`yq`、`glow`、`delta`、`fzf`、`markdownlint-cli2`、`lychee`、`node`、`npm`；同时记录 Homebrew 前缀（Apple Silicon `/opt/homebrew/bin`、Intel `/usr/local/bin`）是否在当前 PATH 中；任一必需工具缺失记 `FAIL`。

  ```bash
  for t in opencode git rg yq glow delta fzf markdownlint-cli2 lychee node npm; do
    if command -v "$t" >/dev/null 2>&1; then echo "$t: $(command -v "$t")"; else echo "MISSING: $t"; fi
  done
  echo "PATH=$PATH"
  ```

- [ ] **M05 Node / npm 全局工具（INFO）**：若使用 Node 版本管理器，检查非交互 shell 能否解析 `node`、`npm`、`markdownlint-cli2`；缺失或仅 profile 生效记 `INFO`。
- [ ] **M06 项目工具（待填写）**：由项目适配时补充必须检查的项目构建/开发工具与版本要求。

## 最终报告模板

```text
环境检查结果（<OS> / <shell> / OpenCode <version>）
PASS: N
FAIL: [...]（若为空写 无）
INFO: [...]
结论：环境可用 / 存在阻塞（列出最小修复项，仅报告，不执行）
```

只报告检查结果与证据；除非用户明确要求，不要执行任何修复动作。
