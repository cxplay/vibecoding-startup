# AI 开发工作流：OpenCode + 手动记忆管理

本文面向在项目仓库里使用 AI 编码代理（当前配置为 OpenCode V2）的人类开发者，说明怎样把「AI 协作开发」和「手动记忆管理」配合起来，让长任务可以跨会话稳定继续，同时不触碰项目的关键约束。

> 约定：本文是**人类操作指南**；agent 必须遵守的硬性约束在仓库根目录 [`AGENTS.md`](../AGENTS.md)；项目权威顺序见本文「文档与事实来源」。

## 1. 设计思路

本项目使用两层上下文管理，而不是依赖 OpenCode 的自动 compaction：

| 层 | 载体 | 生命周期 |
|---|---|---|
| 仓库内长期记忆 | `.memory/`（决策、开发日志、交接文档、状态快照） | 跨会话、跨分支、可审查、随 git 提交 |
| 会话内上下文 | OpenCode 当前会话消息 | 只存在于当前会话，结束或新开会话后清空 |

`opencode.json`（或 `opencode.jsonc`）中已设置：

```json
{
  "$schema": "https://opencode.ai/config.json",
  "compaction": { "auto": false }
}
```

这意味着：

- OpenCode 不会在上下文接近上限时自动把会话改写成有损摘要，也不会在 provider 报「请求过长」后自动压缩重试一次；
- 接近上限时由人触发 `/recap` 把关键结论写入 `.memory/handoffs/`，再新开会话用 `/resume` 或 `@` 交接文档恢复；
- 手动 compaction（`opencode api post /api/session/<session_id>/compact --data '{}'`；本机命令名可能是 `opencode-cli`）仍然可用，作为应急手段，但**不会**写入 `.memory/`，不能替代 `/recap`。

核心原则：把「值得留下的事实」显式写入仓库，损失可控；不把项目知识托付给不可见、不可审查的会话摘要。为什么这样做的完整理由见 [`.memory/README.md`](../.memory/README.md)。

## 2. 快速开始

仓库已包含全部配置，克隆后无需额外设置：

```text
opencode.json（或 opencode.jsonc） 项目级 OpenCode 配置（禁用自动 compaction）
.opencode/commands/*.md            项目命令（/recap、/resume、/remember、/checkpoint、/memory-audit、/commit）
.memory/                           手动 agent 记忆（随仓库提交）
AGENTS.md                          agent 的项目指南与项目不变量
doc/ai-development-workflow.md     本文件
ENVIRONMENT_CHECKLIST.md           环境只读检查清单
```

- OpenCode 会自动加载项目命令，保存 `.opencode/commands/*.md` 后热更新；如未生效可在 TUI 执行 `/reload`。
- OpenCode 会自动发现并加载根目录 `AGENTS.md`；不要把它再列进 `opencode.json` 的 `instructions`（会重复上下文），也不要复制到 agent 的 `system`（会替换基础提示词）。
- **命令名因安装方式而异**：可能是 `opencode` 或 `opencode-cli`。请按实际在 PATH 中的命令名替换本文示例。
- `.memory/` **应当随代码一起提交**，不要加入 `.gitignore`；它记录决策依据与交接状态，和项目文档同属项目资产。
- 切换环境后把根目录 [`ENVIRONMENT_CHECKLIST.md`](../ENVIRONMENT_CHECKLIST.md) 交给 agent 做只读检查（按操作系统章节 + 通用检查，只报告 `PASS/FAIL/INFO`，不自动修复）。
- **隐藏目录提醒**：`.memory/` 与 `.opencode/` 以点开头，是隐藏目录。shell 中 `rg pattern` 默认不会搜索它们，需用 `rg --hidden .memory ...` 或显式指定路径；PowerShell 列目录需要 `Get-ChildItem -Force`；部分工具/内置 glob 默认也忽略隐藏路径。不要因为普通搜索或列目录没看到就认为记忆/命令不存在。详见第 10.4 节。
- `.memory/` 与 `opencode.json` 不参与项目构建和发布脚本。

## 3. 目录与记忆职责

```text
.memory/
├── README.md         记忆约定、命令说明、禁用自动压缩的原因
├── index.md          全部决策 / devlog / handoff 的索引（新增条目要登记）
├── decisions/        决策记录（ADR 风格，一决策一文件，被推翻时追加状态而非改写历史）
├── devlog/           按日期追加的开发流水（YYYY-MM-DD.md）
├── handoffs/         会话交接文档（由 /recap 生成，新会话读取）
└── state/
    ├── current.md    当前工作、阻塞、下一步（会被覆写，始终反映最新现实）
    ├── verify.md     修改前必读的不变量检查清单
    └── open-issues.md 未决问题与已知文档/脚本漂移
```

各文件写什么：

- **decisions/**：难以逆转的技术选择，写清背景、决策、被否决方案、影响范围与证据（文件/commit/文档章节）。短小精悍，不复制大段设计文档，用链接引用。
- **devlog/**：一次连续工作或一个主题的过程与结果（做了什么、为什么、验证了什么、踩了什么坑）。不按每个 commit 抄写 `git log`。
- **handoffs/**：一次会话的交接快照，自包含，供下一次会话快速恢复；具体格式见第 6 节。
- **state/current.md**：整个项目的「现在进行到哪里」，每个会话结束前应更新。
- **state/verify.md**：给 agent 的修改前检查清单，是 `AGENTS.md` 项目不变量的速查版；冲突时以 `AGENTS.md` 和项目权威文档为准。
- **state/open-issues.md**：尚未解决的问题、已知文档/脚本漂移；解决后标注并保留记录。

禁止写入：密钥、token、私钥、真实凭据、带查询参数的敏感 URL、大段日志或完整代码。

## 4. 命令参考

命令定义在 `.opencode/commands/*.md`，项目级自动生效。每条命令都是一段提交给当前会话 agent 的提示模板：跨命令的提交/记忆约定固定在 `AGENTS.md`，高频命令（`/commit`、`/remember`、`/checkpoint`）只保留触发句与特定步骤，避免多次调用重复长提示词；低频且流程特有的 `/recap`、`/resume`、`/memory-audit` 保留命令内步骤。

| 命令 | 作用 | 典型时机 |
|---|---|---|
| `/recap [主题]` | 生成本轮会话的交接文档并同步 devlog、state、index | 上下文约 70%–80%、任务完成、准备切换任务 |
| `/resume [路径或主题]` | 读取交接文档与状态、核对仓库后继续开发 | 新会话第一件事 |
| `/remember [内容]` | 快速固化一条结论到合适的记忆文件 | 做出决策、踩坑、发现未决问题时 |
| `/checkpoint [备注]` | 轻量进度快照（只更新 devlog + `state/current.md`） | 长任务中途、大改或高风险操作前 |
| `/memory-audit` | 审计记忆库的结构、一致性、过期、重复与泄密 | 每隔一段时间或记忆看起来混乱时 |
| `/commit [范围或备注]` | 先探测仓库提交约定，将当前相关改动拆分为原子提交（不 push） | 一次工作完成、准备提交时 |

### `/recap [主题]`

```text
/recap 某功能修复
/recap
```

- 做什么：读取现有 memory，核对 `git status` / `git log`，在 `.memory/handoffs/YYYY-MM-DD-<slug>.md` 写出自包含交接文档，追加当天 devlog，必要时补决策/未决问题，登记 `index.md`，并更新 `state/current.md` 的「当前工作」与「下一步」。
- 不做：不开始新功能、不重构、不改项目代码/配置/业务文档、不提交 git。
- 注意：`/recap` 自身需要少量上下文和工具调用，**不要等到 95% 以上再执行**；建议在约 70%–80% 时运行。主题参数可省略，省略时由 agent 根据当前任务命名。
- 结束后用户只需要看最后回复里的交接文档路径和一行摘要，并记下启动提示（如 `/resume .memory/handoffs/YYYY-MM-DD-xxx.md`）。

### `/resume [路径或主题]`

```text
/resume .memory/handoffs/YYYY-MM-DD-xxx.md
/resume 关键词
/resume
```

- 做什么：找到并读取交接文档（显式路径 / 主题匹配 / 无参数取最新一份合法 handoff；`README.md` 会被忽略）、`state/current.md`、`state/verify.md` 及交接文档「重载清单」点名的文件；用 `git status --short --branch` 与最近 `git log --oneline` 核对现状。
- 行为：汇报目标、已验证状态、关键约束、未决问题和下一步；**如果仓库与交接一致、下一步明确且无破坏性，会直接开始下一步第一项**；若发现不一致、阻塞或需要用户选择，会先报告并提问。
- 也可以在新会话里直接用 `@` 附加交接文档（见第 6 节），不经过 `/resume`。

### `/remember [内容]`

```text
/remember 选择某方案，因为另一方案会破坏兼容性
/remember 发现某模块缺少边界测试
```

- 无参数时会从当前会话提取尚未记录的要点。
- 按内容类型分派：技术决策 → 新增 `decisions/NNNN-*.md` 并更新索引；进度/修复/坑/验证 → 追加当天 devlog；未决问题/漂移 → `state/open-issues.md`；方向/阻塞变化 → `state/current.md`。一条内容可能涉及多处，但不会重复全文。
- 只写事实，不确定的标「待验证」。

### `/checkpoint [备注]`

```text
/checkpoint 正在补齐某模块的校验，下一步补单测
```

- 只更新当天 devlog 与 `state/current.md` 的「当前工作」，不生成交接文档、不展开长篇。
- 适合在长任务中途或运行大改/长时间测试前保存进度，防止会话意外中断或上下文不足。

### `/memory-audit`

```text
/memory-audit
```

- 检查：目录与索引完整性、断链/游离文件、`state/current.md` 与 git/最新日志是否矛盾、过期或重复的交接文档、是否误写秘密、`state/verify.md` 与 `AGENTS.md`/项目权威文档是否明显偏移。
- 明显无风险的小问题（断链、索引漏项、过时当前工作）可直接修；删除/归档/改变结论/改代码会先报告并询问。安全扫描只报告文件与行号，不复述秘密内容。

### `/commit [范围或备注]`

```text
/commit
/commit 只提交记忆文档与命令改动
```

- 规范位置：详细提交规则固定在 `AGENTS.md`「提交规范（`/commit`）」，`.opencode/commands/commit.md` 只保留触发句；这样同一会话多次 `/commit` 不会反复把长提示词写入对话历史、挤占上下文。
- **提交约定优先级**：先探测当前仓库的既有约定（最近提交历史、提交说明、项目文档），沿用最一致的风格；若仓库没有提交（新仓库）或无法判断，默认使用 **英文 Conventional Commits 类型前缀 + 简体中文主题/正文**（如 `feat(sync): 支持两层校验`、`docs: 新增环境检查清单`）。
- 做什么：检查 `git status` / `git diff` / 最近提交，按逻辑主题拆分并逐个创建原子提交；默认只提交本次任务相关改动，不使用 `git add -A`，不暂存用户无关改动。
- 提交前：检查缓存区不含密钥/token/私钥/凭据/构建产物/临时文件；如本次尚未验证，运行项目最小相关检查，失败则停止。
- 不做：不 `git push`，不 `--amend`，不 `reset`/`restore`/`checkout`/`rebase`，不使用 `--no-verify` 绕过 hooks；不伪造作者/水印。
- 结束后报告每个提交的短 hash、主题与未提交剩余改动。

## 5. 推荐的会话工作流

### 5.1 一个主题一个会话

不要把一个会话无限延长到多个不相关主题。一个会话围绕一个可交付主题（一个功能/修复/设计收敛），结束时通过 `/recap` 冻结成果，再为新主题开新会话。

```text
新会话（主题：xxx）
  ↓
/recap（上一会话末尾生成交接文档）
  ↓
新会话第一条：/resume .memory/handoffs/YYYY-MM-DD-xxx.md
  ↓
agent 汇报状态 → 核对 git → 一致则执行 Next moves 第一项
  ↓
开发中：/remember、/checkpoint
  ↓
上下文约 70%–80% 或任务完成：/recap
  ↓
检查交接文档 → 提交代码与 .memory → 开下一个会话
```

### 5.2 一次完整流程示例

**会话 A（开始任务）**：

```text
你：实现某功能的边界校验，并补测试
（agent 阅读 AGENTS.md、.memory/state 与项目权威文档，开始实现）
...
（中间出现值得保留的决策）
你：/remember 选择方案 A，因为方案 B 会破坏现有调用方的兼容性
（上下文用到约 75%）
你：/recap 某功能校验
（agent 写出 .memory/handoffs/YYYY-MM-DD-xxx.md，更新 devlog/state/index）
你：检查交接文档，确认无误后提交代码与 .memory，关闭会话 A
```

**会话 B（继续任务）**：

```text
你：/resume .memory/handoffs/YYYY-MM-DD-xxx.md
（agent 读取交接、state、verify，核对 git 状态，汇报后继续下一步）
```

或者在新会话中直接把交接文档作为附件：

```text
@.memory/handoffs/YYYY-MM-DD-xxx.md 继续这个主题的开发
```

> 说明：`.opencode/commands/*.md` 里的模板不会自动展开 `@path`；在输入框用 composer 的 `@` 附件功能附加文件，或者直接给 `/resume` 传路径，都能正确读取交接文档。

### 5.3 什么时候用哪个命令

- 刚做决定或发现坑 → `/remember`
- 长任务改到一半、要跑久测试/大改前 → `/checkpoint`
- 上下文快满、任务完成、要切主题 → `/recap`
- 新会话开始 → `/resume <交接路径>`（或 `@` 交接文档）
- 一次工作完成准备提交 → `/commit`（先探测仓库约定，按主题拆分为原子提交，不 push）
- 几周后记忆变乱/怀疑过期/合并分支后 → `/memory-audit`

## 6. 交接文档规范

路径与命名：

```text
.memory/handoffs/YYYY-MM-DD-<slug>.md
```

- `slug` 用简短小写英文 kebab-case；同日同主题更新已有文档，不产生重复。
- 由 `/recap` 生成，同时需要在 `.memory/index.md` 的「会话交接（handoffs/）」表格登记，并把 `state/current.md` 同步到一致。
- 旧交接不覆盖、不删除；被新交接取代时在索引里标注。`/resume` 无参数时取最新的一份合法交接（忽略 `README.md`）。

内容要求：**自包含、可被下一次会话直接 `@` 阅读，建议不超过 150 行**，包含：

1. 标题、日期、分支/HEAD、未提交状态
2. 目标：用户要什么、范围与非目标
3. 当前状态：已完成/进行中/未开始，附证据（文件、commit、测试结果）
4. 已做决策与影响：链接到 `.memory/decisions/` 与相关项目文档
5. 改动文件与未提交内容
6. 验证情况：运行过的命令和结果；未运行的注明
7. 未决问题/风险/需要用户确认的点
8. 下一步：按优先级排序的具体动作
9. 重载清单：新会话最少要读的文件/文档
10. 踩坑与不要再尝试的方案（如果有）

质量底线：只写事实，不确定的标「待验证」；不写密钥、token、私钥、凭据、大段日志或完整代码。

## 7. 文档与事实来源（防止 agent 跑偏）

agent 在修改代码前应按项目约定的权威顺序确认事实。通用建议顺序（**项目适配时请在 `AGENTS.md`「文档导航与权威顺序」中补全本项目的具体文档**）：

1. 项目权威规格、接口文档或 schema：结构、行为规则、安全与兼容性边界
2. `AGENTS.md`：硬性边界、项目地图、要同步修改的文件
3. `.memory/state/verify.md`：快速检查清单（速查版）
4. 设计依据与历史背景文档

注意：历史设计文档与当前权威规格冲突时，以当前规格和代码/测试为准；`.memory/` 是开发过程记忆，不能覆盖项目规格。

## 8. 人类开发者的配合与审查要点

AI 负责执行与整理，人类负责目标、取舍和验收。建议：

- **任务下达**：给清目标、范围/非目标、验收标准、相关文件/文档；安全、兼容性敏感改动要求 agent 先给计划或先读权威文档，再动手。
- **开发中**：看到 agent 做出难以逆转的选择、发现文档漂移、遇到值得记住的坑，就让它 `/remember`；长任务中途 `/checkpoint`。
- **上下文管理**：关注 TUI 的上下文用量，在约 70%–80% 时主动触发 `/recap`，不要等请求被截断；`/recap` 后花一分钟检查交接文档是否准确、是否有「待验证」未处理。
- **审查重点**：
  - 是否触碰 `AGENTS.md` 与 `.memory/state/verify.md` 中的不变量；
  - 是否同步更新权威文档、测试与相关入口；
  - 是否验证通过（以项目约定的测试/lint/构建命令为准）；
  - `.memory/` 是否误写秘密或把猜测写成结论；
  - 提交时把代码、文档与本次记忆变更一起提交，并沿用仓库既有提交约定。
- **应急**：如果上下文已经非常高而来不及 `/recap`，可新建会话让 agent 直接读当前 `git status`、`state/current.md` 和最近改动继续；或用手动 compaction（`opencode api post /api/session/<session_id>/compact --data '{}'`）腾出空间，但压缩后仍应尽快 `/recap` 固化到仓库。

## 9. 常见问题与维护

- **`/` 列表里看不到命令**：确认文件在 `.opencode/commands/*.md` 且 frontmatter 合法；执行 `/reload`；项目命令优先级高于全局同名命令。
- **搜不到 `.memory/` 或 `.opencode/`**：它们是隐藏目录，`rg` 默认跳过；使用 `rg --hidden .memory`、显式路径或 `Get-ChildItem -Force`，详见第 10.4 节。
- **`/resume` 找不到交接文档**：确认路径相对于仓库根，或在 `.memory/handoffs/` 下；无参数时只会选最新合法 handoff（忽略 `README.md`）。
- **交接文档过期**：`/resume` 会用 git 现状核对并指出差异；若下一步已变化，先让 agent 更新记忆再继续。
- **记忆库变乱/重复/链接失效**：运行 `/memory-audit`；也可用 `markdownlint-cli2`、`lychee` 做本地检查（见第 10 节）；涉及删除或归档由人确认。
- **想调整工作流**：直接编辑 `.opencode/commands/*.md`（Markdown body 即提示模板，支持 `$ARGUMENTS`）与 `.memory/README.md`；OpenCode 自动热加载，无需重启。修改命令模板或记忆约定后同步更新本文与 `.memory/index.md`。
- **手动 compaction 与 `.memory/` 的区别**：手动 compaction 只改变当前会话消息，不生成仓库文件；`/recap` 才是跨会话、可审查的持久化。

## 10. 工具链与环境恢复

换机器、重装系统或切换到其他开发环境时，按本节恢复 AI 开发工作流。**最小闭环**只需要 OpenCode、Git、ripgrep，以及仓库内的 `opencode.json`、`.opencode/commands/`、`.memory/`、`AGENTS.md`；其余工具用于质量检查与人工查看。项目额外构建工具以 `AGENTS.md` 与 `ENVIRONMENT_CHECKLIST.md` 中「待填写」后的项目内容为准。

### 10.1 仓库内必须携带的配置

- `opencode.json`（或 `opencode.jsonc`）：项目级 OpenCode 配置，设置 `compaction.auto = false`（禁用自动压缩）。
- `.opencode/commands/*.md`：5 个手动记忆命令 + `/commit` 提交命令，项目级自动发现、热加载。
- `.memory/`：手动记忆全部内容（必须随代码提交，不能 `.gitignore`）。
- `AGENTS.md`：agent 约定、隐藏目录提醒与项目不变量。
- `doc/ai-development-workflow.md`：本指南。
- `ENVIRONMENT_CHECKLIST.md`：环境只读检查清单。

### 10.2 必需运行时与通用工具

| 工具 | 用途 / 恢复要点 |
|---|---|
| OpenCode Desktop / CLI | 需要 V2；确认 `opencode --version` 或 `opencode-cli --version` 可运行；如需统一命令名可自行创建 shim；确保项目命令出现在 TUI 的 `/` 列表 |
| Git | 版本历史、`/recap` 核对分支/HEAD、提交 `.memory` |
| 终端 | Windows 推荐 PowerShell 7+；Unix 用 bash/zsh 等；示例命令按当前 shell 调整 |
| ripgrep (`rg`) | 检索代码与记忆；`.memory` 是隐藏目录，需 `rg --hidden .memory` 或显式路径 |
| Node.js / 包管理器 | 安装/运行 `markdownlint-cli2` 等 npm 工具；确保非交互 shell 也能看到全局工具 |
| 项目开发工具（待填写） | 由项目适配时在 `AGENTS.md`「环境与常用命令」与 `ENVIRONMENT_CHECKLIST.md` 中补充 |

说明：若使用 Node 版本管理器，请确保非交互 shell（如 OpenCode 执行命令的环境）能解析 `node`/`npm`/`markdownlint-cli2`；修改 PATH 后需重启终端或 OpenCode 服务。`~/.config/opencode/opencode.json`（全局 provider、模型、agent、MCP、插件等）是机器/个人专属配置，不随仓库走，需要在新环境单独重建；项目级工作流只依赖仓库内文件与全局 OpenCode 安装。

### 10.3 记忆工作流辅助工具

| 工具 | 用途与示例 |
|---|---|
| `markdownlint-cli2` | 校验 Markdown 结构与格式；安装后先对改动文件运行 `markdownlint-cli2 doc/ai-development-workflow.md` 确认退出码 |
| `lychee` | 检查文档/记忆中的链接；本地离线检查示例：`lychee --offline --no-progress doc/ai-development-workflow.md` |
| `yq` | 处理 YAML；可提取 `.opencode/commands/*.md` 的 `---` frontmatter 后用 `yq eval` 校验（JSON 用 `jq`） |
| `glow` | 人类阅读 Markdown：`glow .memory/state/current.md`、`glow .memory/README.md` |
| `delta` | 更清晰的 `git diff`：`git config --global core.pager delta`（可选 `git config --global interactive.diffFilter "delta --color-only"`） |
| `fzf` | 人工模糊选择 handoff：`Get-ChildItem .memory/handoffs/*.md \| Select-Object -ExpandProperty FullName \| fzf` |
| `prettier` | 可选：格式化 Markdown/JSON |

说明：

- 仓库应提交 `.markdownlint-cli2.jsonc`（markdownlint-cli2 自动发现 `.jsonc`/`.yaml`；不自动发现 `.markdownlint-cli2.json`，后者需 `--config` 才能加载）。配置应包含 `**/*.md`、`.memory/**/*.md`、`.opencode/commands/*.md` 等 globs，并按项目忽略构建产物/生成目录。
- `lychee` 尚无仓库配置文件，按需用 `lychee --offline --no-progress <文件>` 检查本地链接；若团队决定强制全仓库规则，可再补充配置与 CI 步骤。

### 10.4 隐藏目录与记忆检索

`.memory/` 与 `.opencode/` 以 `.` 开头，属于隐藏目录，容易在检索时被静默忽略：

- shell 中 `rg pattern` **不会**搜索隐藏目录；要搜记忆请使用 `rg --hidden -n "关键字" .memory`，或把 `.memory` 作为显式路径参数传给 `rg`。
- PowerShell 列出隐藏目录内容需要 `Get-ChildItem -Force .memory`；普通 `dir`/`ls` 可能看不到。
- agent 的内置 `glob`/列表工具若默认不返回隐藏路径，需开启隐藏文件选项；内置 `grep`/`read` 直接传 `.memory/...` 路径即可。
- 不要因为普通搜索或默认列目录没有结果，就判定记忆文件、决策或命令不存在；先检查是否被隐藏目录过滤规则跳过。

常用检索/预览：

```powershell
rg --hidden -n "关键字" .memory
Get-ChildItem -Force .memory\handoffs
glow .memory\state\current.md
bat .memory\index.md
```

### 10.5 新环境恢复步骤与验收

1. 安装 OpenCode Desktop/CLI，确保 `opencode-cli`（或 `opencode`）在 PATH 中：`opencode-cli --version`。
2. 克隆仓库，确认 `opencode.json`（或 `opencode.jsonc`）、`.opencode/commands/*.md`、`.memory/`、`AGENTS.md`、`doc/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md` 均存在。
3. 安装 Git、ripgrep、Node 及 10.3 节辅助工具；修改 PATH 后重开终端，并重启 OpenCode 服务/应用使其重新继承环境变量。
4. 运行验证命令（按实际安装的命令名替换）：

   ```text
   opencode-cli --version   或  opencode --version
   git --version
   rg --version
   markdownlint-cli2 --help
   lychee --version
   ```

5. 打开 OpenCode，检查项目配置已加载（自动 compaction 关闭），`/` 列表包含 `recap`、`resume`、`remember`、`checkpoint`、`memory-audit`、`commit`；必要时在 TUI 执行 `/reload`。
6. 把根目录 [`ENVIRONMENT_CHECKLIST.md`](../ENVIRONMENT_CHECKLIST.md) 交给 agent 做只读验收；全部必需项 `PASS` 后再试运行 `/memory-audit` 或 `/checkpoint 环境恢复验证`，确认能够读写 `.memory/` 且未把秘密写入仓库。

## 11. 相关文件

- [`AGENTS.md`](../AGENTS.md)：agent 项目指南、命令入口与项目不变量
- [`.memory/README.md`](../.memory/README.md)：记忆目录约定、命令说明、禁用自动压缩的原因
- [`.memory/index.md`](../.memory/index.md)：决策 / devlog / handoff 索引
- [`.memory/state/current.md`](../.memory/state/current.md) 与 [`.memory/state/verify.md`](../.memory/state/verify.md)：当前状态与修改前检查清单
- [`ENVIRONMENT_CHECKLIST.md`](../ENVIRONMENT_CHECKLIST.md)：只读环境检查清单
