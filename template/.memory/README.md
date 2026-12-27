# `.memory` — Agent 记忆（手动优先，可配置写入权限）

本目录记录项目开发过程中的**决策、坑、状态与事故记录**，供人阅读，也供 OpenCode 等 agent 在会话开始时读取。设计目标是**可审查、可版本管理、由用户选择写入权限边界**的记忆管理，替代不可控的会话自动压缩。面向人类开发者的完整操作指南见 [`doc/ai-development-workflow.md`](../doc/ai-development-workflow.md)。

> 适配提示：标有项目占位注释（HTML 注释）的内容需在项目适配时由 agent 分析仓库后补全（见 `AGENTS.md` 与 `doc/ai-development-workflow.md`）。
>
> 本项目在 `opencode.json`（或 `opencode.jsonc` / `.opencode/opencode.json(c)`，后者优先级更高）中设置了 `"compaction": {"auto": false}` 禁用 OpenCode 自动压缩，并由 `permissions` 拒绝 `git push`。上下文接近上限时应固化记忆后新开会话；手动 compaction 仅作应急，不推荐作为常态。

## 写入权限等级（L0–L3）

当前项目的等级写在 `AGENTS.md`「记忆写入权限」中（**默认 L2**，请在适配/初始化时由用户亲自选择并修改）。等级完整定义以本表为准，`AGENTS.md` 记录当前等级与速查；所有命令与 agent 行为按所选等级执行。

| 等级 | AI 主动性 | AI 可写范围 / 动作 |
|---|---|---|
| **L0 严格手动** | 只提醒/建议，不写 | 无；只有用户显式执行 `/remember`、`/checkpoint`、`/recap` 才写 |
| **L1 确认后写入** | 在触发点提议「目标文件 + 拟写摘要」，用户以自然语言确认（如「写入」「保存」）后写入，无需 slash 命令；未确认不写 | 确认后的全部记忆类型均按写入路由执行 |
| **L2 低风险自动（默认）** | 在触发点自动写入常规、可验证记忆并汇报 | `state/current.md`、`state/open-issues.md`、有已验证结论的 `devlog/`、`handoffs/`（等效 `/recap`）；`decisions/`、`incidents/` 仍需用户确认或显式命令 |
| **L3 全面主动** | 在触发点自动按写入路由写入全部记忆类型并汇报 | 全部：`devlog/`、`decisions/`、`handoffs/`、`incidents/`、`state/open-issues.md`、`state/current.md` |

**优先级**：用户当前会话中的明确指令/禁止 > 本项目写入等级 > AI 默认行为。用户显式执行 `/remember`、`/checkpoint`、`/recap` 在任何等级下始终有效；用户说「本次不要写」等即临时降级。

**所有等级的硬边界**：

- 不自动 `git commit`/`git push`（提交仍需用户 `/commit`）；不删除或改写历史记忆；不新建未达到标准的事故。
- 不写密钥、token、私钥、真实凭据、带查询参数的敏感 URL、大段日志或完整代码。
- 只记录有长期价值的结论、决策、验证证据、可复用踩坑或事故案件；**默认不写**推测、过程性防御分析、每步流水账、无关细节；不确定标「待验证」或先询问；无实质新增不写。
- 子代理不直接写 `.memory/`；由主代理在授权范围内汇总写入。
- 长输出先重定向到临时文件（如被 `.gitignore` 忽略的 `tmp/` 或系统临时目录）；写入时只保留脱敏的最小证据切片与原始日志路径。
- 每次 AI 自动写入后，用一两句话汇报写入文件与结论；用户可要求纠正（通过新条目/状态标记，不抹历史）。

## 目录结构

日期类记忆统一使用 `YYYY/MM/YYYYMMDD-<slug>.md` 分片（本地日期，`slug` 为简短小写英文 kebab-case），避免单目录无限膨胀；各分类的 `TEMPLATE.md` 留在分类根目录。

```text
.memory/
├── README.md          本文件：写入权限等级、目录约定、流程、禁用自动压缩的原因
├── index.md           导航：当前状态入口 + 决策表 + 活动交接表（不是事实源）
├── decisions/         决策记录（ADR 风格，一决策一文件；被推翻时标 superseded）
│   ├── TEMPLATE.md    决策模板
│   └── YYYY/MM/YYYYMMDD-<slug>.md
├── devlog/            开发日志（单主题单文件，结论型记录，带摘要元数据；不逐条登记到 index）
│   ├── TEMPLATE.md    开发日志与排障证据模板
│   └── YYYY/MM/YYYYMMDD-<slug>.md
├── incidents/         事故/故障案件记录（独立证据链，仅达到标准时创建）
│   ├── README.md      事故边界、状态与维护约定
│   ├── TEMPLATE.md    事故模板
│   └── YYYY/MM/YYYYMMDD-<slug>.md
├── handoffs/          会话交接文档（由 `/recap` 或 L2/L3 等效流程生成；同一 task 最新 active 交接即任务状态）
│   ├── README.md      交接文档规范与任务模型
│   ├── TEMPLATE.md    交接文档模板
│   └── YYYY/MM/YYYYMMDD-<slug>.md
└── state/             当前状态快照（会被覆写，始终反映最新现实）
    ├── current.md     项目现状 + 当前焦点指针（不复制任务细节）
    ├── verify.md      工作流检查清单 + AGENTS.md 不变量链接与检查命令
    └── open-issues.md 未决问题与文档/脚本漂移
```

## OpenCode 手动命令

命令定义在 `.opencode/commands/*.md`（与 `opencode.json` 的 `commands` 同一注册表，项目级生效）。用户显式触发始终有效；在 L2/L3 下，agent 也可按 `AGENTS.md` 等级授权在触发点主动执行对应流程（无需用户输入 slash 命令）。`/resume` 始终只读汇报（不写记忆）。

| 命令 | 用途 |
|---|---|
| `/recap [主题或 task]` | 固化当前会话为 `handoffs/` 交接文档，同步任务状态、devlog/decisions/open-issues/current 与 index |
| `/resume [交接路径、task 或主题]` | 新会话开始：读取交接与状态、核对 git（及排障运行态）后**只汇报**；用户确认后再执行下一步 |
| `/remember [内容]` | 固化一条结论（决策/进度/坑/未决问题/事故记录）；无参数则提取本轮未记录要点 |
| `/checkpoint [备注]` | 轻量快照，只覆写 `state/current.md` 的「当前焦点」；不写 devlog/交接 |
| `/memory-audit` | 审计 `.memory/`：断链、索引漏项、过期状态、重复、任务/生命周期、泄密 |
| `/commit [范围或备注]` | 先探测仓库提交约定（新仓库默认中文约定），按主题拆分为原子提交，不 push（项目 `permissions` 也拒绝） |

> **隐藏目录提醒**：`.memory/` 与 `.opencode/` 以点开头，shell 里 `rg pattern` 默认跳过它们。推荐检索命令：`rg --hidden --no-ignore -n "关键字" .memory`（`--no-ignore` 同时绕过 `.gitignore`/`.git/info/exclude` 等忽略规则）。PowerShell 列目录用 `Get-ChildItem -Force`。不要因为普通搜索没结果就认为记忆不存在。详见 [`doc/ai-development-workflow.md`](../doc/ai-development-workflow.md) 第 10.4 节。

## 任务模型（单一方案）

- 所有任务使用唯一 `task: <slug>` 标识（简短小写英文 kebab-case，跨会话保持一致）；handoff、devlog、incident 的 frontmatter 都引用同一个 `task`。
- **每个 `task` 最多只有一份 `status: active` 的 handoff，它就是该任务的当前状态**。同一 `task` 再次 `/recap` 时，新 handoff 标 `active`，旧 handoff 改为 `status: superseded` + `superseded-by`（不删除）。
- 轻任务：一份简短 handoff 即可；重任务：同一 `task` 跨多次会话产生多份 handoff，只有最新一份 active，历史可追溯；并行任务：不同 `task` 各自持有 active handoff。
- `/resume <task>` 直接选择该任务的 active handoff；`index.md` 的活动交接表按 `task` 列出全部当前任务。
- `state/current.md` 只保留「项目现状」和「当前焦点」指针（task、active handoff 路径、一句话摘要），不复制任务细节。

## 何时写记忆（按权限等级与触发点）

用户显式触发上述命令始终可写；AI 按等级（L0 只提醒 / L1 确认后写 / L2 低风险自动 / L3 全面主动）在触发点执行下表动作。

| 时机 | 写到哪里 | L2 下 AI 可自动？ |
|---|---|---|
| 用户可感知的功能/修复已完成，或有可复用踩坑/验证结论 | 新建单主题文件 `devlog/YYYY/MM/YYYYMMDD-<slug>.md`（frontmatter 含 `date`/`title`/`task`/`refs`，结构见 `devlog/TEMPLATE.md`）；不覆写同名文件 | 是（有已验证结论时；无实质新增不写） |
| 做出难以逆转的技术选择（算法、格式、边界、取舍） | 按 `decisions/TEMPLATE.md` 新建 `decisions/YYYY/MM/YYYYMMDD-<slug>.md`，并更新 `index.md` 决策表 | 否，需用户确认或显式命令（L3 可自动） |
| 满足 `incidents/README.md` 事故标准（线上/用户可感知/数据安全/跨会话无根因/需复盘） | 按 `incidents/TEMPLATE.md` 新建或更新 `incidents/YYYY/MM/YYYYMMDD-<slug>.md` | 否，需用户确认或显式命令（L3 可自动） |
| 发现且暂未修复的问题/漂移 | 追加到 `state/open-issues.md`（先查重） | 是 |
| 当前方向/焦点变化 | 覆写 `state/current.md` 的「当前焦点」（仅 task、交接指针、一句话摘要） | 是 |
| 改动了协议/格式/安全/兼容性/公开 API 等不变量 | 同步 `AGENTS.md`「不可破坏的不变量」；`state/verify.md` 只保留检查命令与链接，不重复全文 | 否，需用户确认或显式命令（涉及权威文件） |
| 会话结束/上下文将满/切换任务 | 生成/更新 `handoffs/YYYY/MM/YYYYMMDD-<slug>.md`（等效 `/recap`）并更新索引与状态 | 是 |
| 长任务中途/破坏性或长耗时操作前 | 轻量快照 `state/current.md`「当前焦点」（等效 `/checkpoint`） | 是 |

**写什么**：结论与理由（why）、被否决的方案、关键 commit、受影响文件/模块、验证方式；排障时允许最小证据切片（复现命令、退出码、关键报错首行/栈帧，≤20 行且已脱敏）和原始日志路径。

**不写什么**：密钥、token、私钥、真实凭据、带查询参数的敏感 URL、大段日志/代码粘贴、与仓库现有文档重复的细节（用链接引用）、推测或过程性防御分析。

**粒度与元数据**：

- `devlog/` **单主题单文件**，路径 `YYYY/MM/YYYYMMDD-<slug>.md`，frontmatter 至少 `date`、`title`（一句话摘要）、可选 `task`、`refs`。目录列表可见日期与主题；用 `rg --hidden --no-ignore -n '^title:' .memory/devlog` 可列出全部摘要。不覆写已有文件，冲突时追加 `-2`、`-3` 后缀。
- `decisions/`、`handoffs/`、`incidents/` 同样使用 `YYYY/MM/YYYYMMDD-<slug>.md` 分片，不覆写已有历史文件（冲突加后缀）；`handoffs/` 的旧 active 在取代时只改 `status`/`superseded-by`。
- 维护性工作如无「为什么/坑/结论」，不必每次记录；连续维护可在自然边界（周/月/发布/阶段结束）写一条维护批次摘要 `devlog/YYYY/MM/YYYYMMDD-maintenance-<scope>.md`，用 `refs` 指向 commit 范围，不逐条抄提交。
- 事后不重写历史条目，纠正放在新条目；历史提交追溯直接看 `git log`。

## 触发点与自动范围（按等级）

以下时机是记忆动作触发点：上下文接近 70%–80% 或会话将结束；任务完成或切换任务前；每排除一个高概率假设；执行破坏性/长耗时命令前；连续 3–5 条命令无新结论；发现值得留存的决策或异常提示。

- **L2/L3**：按上表允许范围自动执行并汇报；无实质新增不写；决策/事故在 L2 下仍需用户确认或显式命令。
- **L0/L1**：只提醒用户，或（L1）提出具体写入建议并等待用户自然语言确认；未确认不写。
- 用户可在任意时刻明确要求暂停/降级/不要写记忆，该会话指令优先于项目等级。

## 记忆生命周期（替代 compaction）

当上下文接近模型上限（建议约 70%–80%）、准备切换任务、或会话结束前：

1. **固化**：由用户触发 `/recap [主题或 task]`（或 L2/L3 下由 agent 按触发点自动执行等效流程）把本次会话写成 `handoffs/` 下的交接文档，同时更新同任务旧交接状态、`devlog/`（如有新结论）、`decisions/`（按等级/确认）、`state/current.md`、`state/open-issues.md` 与 `index.md`。中途可触发 `/checkpoint`、`/remember` 保存关键信息。
2. **验证**：确认写下的结论与当前代码/测试一致（不把猜测写成事实；不确定的标注 `待验证`）。HEAD 或依赖变化后的旧验证结果标为「需复验」。
3. **切换**：新开会话，第一轮运行 `/resume <交接路径或 task>`（或直接 `@` 该交接文档）→ agent 读取交接、`state/current.md`、`state/verify.md`、`state/open-issues.md`、相关 active incidents 与重载清单文件，并核对 git 后汇报；**用户确认后**再执行下一步。从 `.memory` 重建上下文，而不是依赖上次会话的摘要。

这是**有损但可控的**：损失的是未固化的中间过程（推理、试错），保留的是结论、依据与状态。

## 为什么禁用自动压缩

- OpenCode compaction 是**有损且不可审查的**：接近上下文上限时自动重写整个会话，默认保留约 15k tokens（`compaction.keep.tokens` 默认 15000，可配置）的最近对话；早期细节（为什么否决某个方案、某些关键取舍的理由）可能被摘要丢弃，且用户看不到摘要替换了什么。
- 压缩摘要只存在于会话存储里，不进入仓库、不随 PR/分支走、多会话不一致、无法评审。
- 关键决策与项目不变量需要**可追溯（commit/ADR）**，而不是会话内 ephemeral 摘要。
- 需要「写完整摘要 + 保留最近细节」时，仍可手动 compaction（`opencode api post /api/session/<ses_id>/compact --data '{}'`；`auto:false` 不影响手动 compaction）。
- 背景总结（`compaction.background`）在禁用后台自动压缩后不会产生无用的预摘要开销。

代价：需要在阈值前主动固化记忆，否则新会话从旧状态起步；长任务/排障中可能来不及 `/recap`。缓解：本目录作为强制入口写进 `AGENTS.md`，通过**可配置写入权限等级（默认 L2）**避免完全依赖用户记忆，使用 `state/current.md` 作为项目级状态入口、任务级状态由 active handoff 承载；来不及 `/recap` 时可通过 `/checkpoint` 保存当前焦点，或新会话从 `git status`/`git diff` + `current.md` 重建现场后再补记。
