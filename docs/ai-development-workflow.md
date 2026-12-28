# AI 开发工作流：OpenCode + 手动记忆管理

本文面向在项目仓库里使用 AI 编码代理（当前配置为 OpenCode V2）的人类开发者，说明怎样把「AI 协作开发」和「手动记忆管理」配合起来，让长任务可以跨会话稳定继续，同时不触碰项目的关键约束。

> 约定：本文是**人类操作指南**；agent 必须遵守的硬性约束在仓库根目录 [`AGENTS.md`](../AGENTS.md)；项目权威顺序见本文「文档与事实来源」。

## 1. 设计思路

本项目使用两层上下文管理，而不是依赖 OpenCode 的自动 compaction：

| 层 | 载体 | 生命周期 |
|---|---|---|
| 仓库内长期记忆 | `.memory/`（决策、开发日志、事故记录、交接文档、状态快照） | 跨会话、跨分支、可审查、随 git 提交 |
| 会话内上下文 | OpenCode 当前会话消息 | 只存在于当前会话，结束或新开会话后清空 |

项目配置 `opencode.json`（或 `opencode.jsonc`；若存在 `.opencode/opencode.json(c)` 则后者优先级更高）中已设置：

```json
{
  "$schema": "https://opencode.ai/config.json",
  "compaction": { "auto": false },
  "permissions": [
    { "action": "shell", "resource": "git push *", "effect": "deny" }
  ]
}
```

这意味着：

- OpenCode 不会在上下文接近上限时自动把会话改写成有损摘要，也不会在 provider 报「请求过长」后自动压缩重试一次；
- 接近上限时按写入权限等级固化：用户显式 `/recap`，或在 L2/L3 下由 agent 在触发点自动生成交接文档，把关键结论写入 `.memory/handoffs/`，再新开会话用 `/resume` 或 `@` 交接文档恢复；
- 手动 compaction（`opencode api post /api/session/<session_id>/compact --data '{}'`；本机命令名可能是 `opencode-cli`）仍然可用，作为应急手段，但**不会**写入 `.memory/`，不能替代 `/recap`；
- 项目级 `permissions` 拒绝 `git push`（OpenCode V2 配置），由工具层兜底，而不只依赖提示词约束。

**可配置写入权限（默认 L2）**：完全依赖用户自觉执行命令会让记忆管理被人遗忘；完全交给 AI 又可能让防御性模型写入噪音。因此输出由用户在适配/初始化时选择**单一写入权限等级**（`L0`–`L3`，写在 `AGENTS.md`「记忆写入权限」，完整定义见 `.memory/README.md`）：用户显式 `/remember`、`/checkpoint`、`/recap` 在任何等级下始终有效，用户当前会话的明确禁止/降级优先于项目等级。默认 `L2 低风险自动`：AI 可在触发点自动写入 `state/current.md`、`state/open-issues.md`、`state/pending.md`（待确认草稿）、有已验证结论的 `devlog/` 与 `handoffs/`；`decisions/`、`incidents/`、`rules.md` 的正式条目仍需用户确认或显式命令。所有等级共同硬边界：不自动 commit/push、不删除改写历史、不写密钥、不写推测或无关细节、不记录与项目无关的个人特质/人格/价值观评价（仓库内记忆默认与仓库同等可见）、无实质新增不写、来源标签不得洗白、自动写入后汇报。

**禁用自动压缩的代价与兜底**：需要在上下文将满前固化记忆，否则新会话会从旧状态起步；长任务/排障中可能来不及 `/recap`。在 L2/L3 下 agent 可在上下文临近/会话结束/任务切换等触发点自动 `recap` 固化交接；L0/L1 仍依赖用户触发或确认；任何等级都可用 `/checkpoint` 保存当前焦点，或新会话从 `git status`/`git diff` + `state/current.md` 重建现场后再补记。

核心原则：把「值得留下的事实」显式写入仓库，损失可控；不把项目知识托付给不可见、不可审查的会话摘要。为什么这样做的完整理由见 [`.memory/README.md`](../.memory/README.md)。

### 1.1 适用边界与局限

记忆系统是提高 AI 会话连续性与可交接性的**可选工程层**，不是项目治理、代码质量或安全合规的替代品：

- **最佳引入时机**：第一个可运行 demo/原型产出后、开始积累决策与交接成本时；成熟项目中途引入只整理现有且可验证的文档/提交/讨论，并按来源标签保留证据，**不补造不存在的历史**（缺失信息保持未知或未决问题）。
- **需要 AI agent 参与**：无稳定 AI agent 协作的纯人类团队通常更适合 README/ADR/issue tracker 等传统文档驱动方式。
- **不能替代协作与质量**：不解决团队权责、共识或信任问题，不提供第三方事实核查，也不提升代码质量或架构优越性；仍需评审、测试与工程判断。
- **规模与可卸载性**：`.memory/` 长期可能超过业务代码规模（尤其 monorepo），应将其视为**可拆分、分离或卸载的可选知识层**，明确归属边界；软预算与归档只能治理，不能消除总量增长。
- **隐私与安全**：凭据扫描只能降低密钥/token 等硬凭据风险，**无法防止个人癖好、价值观等被记录后暴露**；仓库内记忆默认与仓库同等可见（公开仓库即公开），只写项目事实、决策依据与可验证证据，不记录与项目无关的个人特质/人格/价值观评价；敏感项目使用私有仓库、访问控制或分离存储高敏记忆，写入前先做隐私审阅；受控擦除无法收回已有克隆/fork/缓存。
- **流程成本边界**：若团队或 agent 注意力/上下文余量不足，或把记忆系统用成强制全量阅读、每步必写的仪式，会拖慢进度；应缩小范围或退回传统文档流程，不要保留半套制度。

## 2. 快速开始

仓库已包含全部配置，克隆后无需额外设置：

```text
opencode.json（或 opencode.jsonc / .opencode/opencode.json(c)） 项目级 OpenCode 配置（禁用自动 compaction、拒绝 git push）
.opencode/commands/*.md            项目命令（核心：/recap、/resume、/remember、/checkpoint、/memory-audit、/commit；可选：/agents-md-slice、/template-localization）
.memory/                           agent 记忆（随仓库提交）
AGENTS.md                          agent 的项目指南与项目不变量
docs/ai-development-workflow.md     本文件
ENVIRONMENT_CHECKLIST.md           环境只读检查清单
```

- OpenCode 会自动加载项目命令，保存 `.opencode/commands/*.md` 后热更新；如未生效可在 TUI 执行 `/reload`。
- OpenCode 会自动发现并加载根目录 `AGENTS.md`；不要把它再列进 `opencode.json` 的 `instructions`（会重复上下文），也不要复制到 agent 的 `system`（会替换基础提示词）。
- **项目配置位置与优先级**：项目配置可放在根目录 `opencode.json(c)` 或 `.opencode/opencode.json(c)`；`.opencode/` 下的配置覆盖根目录同名配置。目标项目已有配置时只合并 `compaction` 与 `permissions` 字段，不要覆盖其他设置；若 `.opencode/opencode.json(c)` 存在，应优先在那里合并。
- **命令名因安装方式而异**：可能是 `opencode` 或 `opencode-cli`。请按实际在 PATH 中的命令名替换本文示例。
- `.memory/` **应当随代码一起提交**，不要加入 `.gitignore`；它记录决策依据、事故证据与交接状态，和项目文档同属项目资产。
- 切换环境后把根目录 [`ENVIRONMENT_CHECKLIST.md`](../ENVIRONMENT_CHECKLIST.md) 交给 agent 做只读检查（按操作系统章节 + 通用检查，只报告 `PASS/FAIL/INFO`，不自动修复）。
- **检查写入权限等级**：`AGENTS.md`「记忆写入权限」当前默认 `L2`；该等级应由用户亲自选择/修改，不要默认接受更高 AI 主动权（例如 `L3`）。
- **隐藏目录提醒**：`.memory/` 与 `.opencode/` 以点开头，是隐藏目录。shell 中 `rg pattern` 默认不会搜索它们，且 `rg --hidden` 仍受 `.gitignore`/`.git/info/exclude` 影响；推荐 `rg --hidden --no-ignore -n "关键字" .memory` 或显式指定路径。PowerShell 列目录需要 `Get-ChildItem -Force`；部分工具/内置 glob 默认也忽略隐藏路径。不要因为普通搜索或列目录没看到就认为记忆/命令不存在。详见第 10.5 节。
- `.memory/` 与 `opencode.json` 不参与项目构建和发布脚本。

## 3. 目录与记忆职责

日期类记忆统一采用 `YYYY/MM/YYYYMMDD-<slug>.md` 分片（本地日期，`slug` 为简短小写英文 kebab-case），避免超大型项目长期积累后单目录过大；各分类的 `TEMPLATE.md` 留在分类根目录。

```text
.memory/
├── README.md         写入权限等级、写入决策门、读取预算、信任层级、任务模型、禁用自动压缩的原因
├── VERSION           记忆格式版本（memory_schema）与模板来源版本（template_release）
├── index.md          导航：当前状态入口 + 决策表 + 活动交接表（非事实源）
├── rules.md          经验规则与死路（顶部索引冷启动读取，详情按需；失效条目不删除）
├── decisions/        决策记录（ADR 风格，YYYY/MM/YYYYMMDD-<slug>.md；被推翻时标 superseded）
│   └── TEMPLATE.md   决策模板
├── devlog/           开发日志（单主题单文件，带 title 摘要元数据；不在 index 逐条登记）
│   └── TEMPLATE.md   开发日志与排障证据模板
├── incidents/        事故/故障案件记录（独立证据链，达到标准才创建）
│   ├── README.md     事故边界、状态与维护约定
│   └── TEMPLATE.md   事故模板
├── handoffs/         会话交接文档（由 /recap 生成；同一 (task, branch, worktree) 现场最新 active 交接 = 该现场任务状态）
│   ├── README.md     交接文档规范与任务模型
│   └── TEMPLATE.md   交接文档模板
├── archive/          Cold 归档（保留历史原文，不删除；经 archive/INDEX.md 发现）
│   ├── README.md     归档条件与操作约定
│   └── INDEX.md      归档索引（冷启动不读）
└── state/
    ├── current.md    项目现状 + 当前焦点指针（会被覆写，不复制任务细节）
    ├── verify.md     工作流检查清单 + AGENTS.md 不变量链接与检查命令
    ├── open-issues.md 未决问题与已知文档/脚本漂移
    └── pending.md    待确认记忆草稿（L2 自动捕获的候选；不等于事实）
```

各文件写什么：

- **rules.md**：精选的可复用规则、踩坑与死路，不是流水账。顶部索引表（`ID | 触发条件/症状 | 摘要 | 范围 | 状态 | 最后验证 | 高风险`，冷启动只读本节）与详情条目（`R-YYYYMMDD-<slug>`，含状态（`active`/`needs_review`/`invalidated`/`superseded`）、范围、触发症状、规则事实、证据标签、最后验证、必填 `reopen_when`、`cues`，可选 `error_signature`/`env_snapshot`/失效说明）；失效或被取代时保留历史、不删除（可经用户确认归档原文并留追溯指针）；写入需过写入决策门与复发门槛。
- **decisions/**：难以逆转的技术选择，按 `decisions/TEMPLATE.md` 新建 `YYYY/MM/YYYYMMDD-<slug>.md`，写清背景、决策、被否决方案、适用范围与例外、影响范围与证据（文件/commit/文档章节，含 `scope`/`last_verified`/`reopen_when`/`cues`/`refs` 与来源标签；`status` 支持 `accepted`/`needs_review`/`superseded`）。短小精悍，不复制大段设计文档，用链接引用。被推翻时更新旧文件 `status: superseded` + `superseded-by`，不删除旧决策。
- **devlog/**：**单主题单文件**，路径 `devlog/YYYY/MM/YYYYMMDD-<slug>.md`。frontmatter 至少包含 `date`、`title`（一句话摘要）、`status`（`active`/`superseded`）、`last_verified`，可选 `task`、`cues`、`refs`（至少含涉及文件路径）；目录列表可见日期与 slug，`rg --hidden --no-ignore -n '^title:' .memory/devlog` 可列出全部摘要。不按 commit 抄写 `git log`，不覆写已有文件（冲突加 `-2` 等后缀）。
- **incidents/**：需要独立证据链的故障案件，路径 `incidents/YYYY/MM/YYYYMMDD-<slug>.md`；frontmatter 含 `status`/`severity`/`opened`/`closed`/`scope`/`task`/`last_verified`/`cues`/`refs` 与可选 `error_signature`/`reopen_when`；正文区分临时止血（workaround）与根治修复，证据切片自包含且脱敏；边界与结构见下文「事故记录」与 `incidents/README.md`。
- **handoffs/**：由 `/recap` 生成的会话交接，路径 `handoffs/YYYY/MM/YYYYMMDD-<slug>.md`；**同一 `(task, branch, worktree)` 现场最新一份 `status: active` 的交接就是该现场任务的当前状态**；状态支持 `active`/`superseded`/`done`/`abandoned`。命名、frontmatter、生命周期与格式见第 6 节与 `handoffs/TEMPLATE.md`。
- **state/current.md**：项目级状态入口，包含顶部最近更新日期、「项目现状」和「当前焦点」指针（task、活动交接路径、一句话摘要）；不复制任务细节、不重复 devlog/open-issues。
- **state/verify.md**：工作流检查清单、`AGENTS.md` 不变量链接与最小检查命令；不重复维护不变量全文。冲突时以 `AGENTS.md` 和项目权威文档/测试为准。
- **state/open-issues.md**：只保留未解决条目（预算 ≤60 行）；尚未解决的问题、已知文档/脚本漂移；解决后标注 `已解决（commit/日期）`，可由 `/memory-audit` 列为归档候选，经用户确认移入 `.memory/archive/open-issues/` 并登记归档索引（原文不删除）。
- **index.md**：仅导航活动决策与活动交接；`state/` 为当前快照，`devlog/` 与 `incidents/` 按约定命名/检索，不逐条登记；Cold 归档见 `archive/INDEX.md`（冷启动不读）。
- **state/pending.md**：L2/L3 自动捕获但未确认的候选决策/规则/事故/未决项，`proposal_status: pending` 与独立 `evidence_source` 分开，条目含 `<type>`、创建日期、范围/条件、证据、建议落点；不等于事实、不得直接作为权威引用；用户确认后经 `/remember` 或 `/recap` 提升（保留原 evidence_source，标 `[x] 已提升 → <路径>（确认人/日期）` 留痕）；预算 ≤60 行，超限/积压提醒用户批量处理或归档到 `archive/pending/`，不得静默删除；L0/L1 不自动写 pending。
- **archive/**：Cold 层历史原文（被取代/失效规则与决策、完成/被取代 handoff、关闭事故、低频历史 devlog 等）；归档必须经用户明确确认，移动后登记 `archive/INDEX.md` 并更新活动索引与 `superseded` 链；**不删除原文**，仍可被 `rg --hidden --no-ignore` 检索。

### 记忆写入权限等级（L0–L3）

当前项目等级写在 `AGENTS.md`「记忆写入权限」，默认 **L2**，可在适配/初始化时由用户亲自调整。优先级：**用户当前会话中的明确指令/禁止 > 本项目等级 > AI 默认行为**；用户显式 `/remember`、`/checkpoint`、`/recap` 在任何等级下始终有效。

| 等级 | AI 主动性 | AI 可写范围 / 动作 |
|---|---|---|
| `L0 严格手动` | 只提醒/建议，不写 | 无；只有用户显式命令才写 |
| `L1 确认后写入` | 在触发点提议「目标文件 + 拟写摘要」，用户自然语言确认（如「写入」「保存」）后写入，无需 slash 命令；未确认不写 | 确认后的全部类型按写入路由执行 |
| `L2 低风险自动（默认）` | 在触发点自动写入常规、可验证记忆与待确认草稿并汇报 | `state/current.md`、`state/open-issues.md`、`state/pending.md`（草稿）、有已验证结论的 `devlog/`、`handoffs/`（等效 `/recap`）；`decisions/`、`incidents/`、`rules.md` 的正式条目仍需用户确认或显式命令（未确认候选写 `state/pending.md`） |
| `L3 全面主动` | 在触发点自动按路由写入全部类型并汇报 | 全部：`devlog/`、`decisions/`、`handoffs/`、`incidents/`、`rules.md`、`state/open-issues.md`、`state/current.md`、`state/pending.md` |

所有等级共同硬边界：不自动 `git commit`/`git push`（提交仍需 `/commit`）；不删除/改写历史记忆；不新建未达到标准的事故；不写密钥/凭据/大段日志；不记录与项目无关的个人特质、人格或价值观评价，仓库内记忆默认视为与仓库同等可见（公开仓库即公开）；只写有长期价值的结论、决策、验证证据、可复用踩坑或事故案件，不写推测、过程性防御分析、流水账或无关细节；无实质新增不写；自动写入后简短汇报。触发点：上下文约 70%–80%/会话结束、任务完成或切换、排除高概率假设、破坏性/长耗时命令前、连续 3–5 条命令无新进展、发现值得留存的决策或异常提示。

### 写入决策门、来源标签与复发门槛

写任何持久记忆前（无论用户触发、L2/L3 自动，还是人工编辑）都先过「写入决策门」（完整表见 `.memory/README.md`）：①未来 agent 会因此改变什么行为？②适用条件与范围是什么（何时不适用）？③证据/来源是什么？④已有权威记录在哪里（先查重，优先更新或 `supersede`，同一结论只保留一个权威落点）？没有长期价值、重复、或可由 Git/代码直接推导的内容不写。

- **来源标签**：证据/结论标注 `[stated]`（用户明确说）、`[observed]`（工具/代码/日志/测试观察）、`[inferred]`（推断）、`[suggested]`（未确认建议）；不要把推断写成事实；**不得把 `[inferred]`/`[suggested]` 洗白为 `[observed]`/`[stated]`，pending 草稿不得直接作为权威引用**。
- **复发门槛**：`[inferred]` 经验要成为长期规则/决策，需 3+ 独立信号且跨 2+ 会话，或用户明确确认；不足时留在 devlog/未决问题或临时备注。
- **失败教训**写成可复核的事实数据（“当 X 发生时，Y 曾失败 / Z 曾修复过，条件为 …”），不要写成无条件命令。
- **冲突处理**：不按“谁更新”决定；先比较范围、证据和例外。未验证矛盾保留已接受规则、报告并询问后再改权威记录；永久替换用 `supersedes`/`superseded-by` 双向链接并保留历史。
- **未确认候选**：决策/规则/事故等未确认内容写入 `state/pending.md`（`<type>` decision/rule/incident/open-issue + `proposal_status: pending` + 独立 `evidence_source` + 创建日期/范围/证据/建议落点）；确认后由 `/remember`/`/recap` 提升并保留原来源标签、标 `[x] 已提升 → <路径>（确认人/日期）` 留痕；L0/L1 不自动写 pending。

### 经验规则与死路（rules.md）

`rules.md` 是精选防坑表而非流水账：顶部索引表冷启动只读（`ID | 触发条件/症状 | 摘要 | 范围 | 状态 | 最后验证 | 高风险`，≤50 行），详情条目为 `### R-YYYYMMDD-<slug>：<标题>`，必须包含 `状态`（`active`/`needs_review`/`invalidated`/`superseded`）、`范围`、`触发/症状`、`规则/事实`、`证据`（含来源标签）、`最后验证`、必填 `reopen_when`，可选 `cues`、`error_signature`、`env_snapshot`、`失效/取代说明`。失效/取代条目保留历史不删除（可经用户确认归档原文并留追溯指针）；`[inferred]` 条目需复发门槛；L2 下正式新增/修改需用户确认或显式 `/remember`（自动候选写 `state/pending.md`）；修改文件前先按路径/症状检索相关条目。

### 渐进式读取、信任层级与预算

**冷启动读取顺序**：只读 `state/current.md`、`state/verify.md`、`state/open-issues.md`、`state/pending.md` 未处理摘要（不得当作事实，相关任务才展开）、`index.md` 与 `rules.md` 顶部索引表；有交接时用 `/resume` 或 `@` 读取；**不要默认加载整个 `.memory/` 或 `.memory/archive/`**。需要背景时用 `index.md`、`cues` frontmatter 或 `rg --hidden --no-ignore` 定位，每次最多加载 1–3 条相关详情（复杂调查可按 scope 适度放宽）并注明来源文件；Cold 归档只按需查 `archive/INDEX.md` 或 `rg .memory/archive`，命中 `archive/` 或 `invalidated`/`superseded` 条目只作历史参考。修改文件/目录前，先检索记忆中引用该路径的规则/决策/事故（`rg --hidden --no-ignore -n "<路径>" .memory`），`refs` 应包含涉及的项目内文件路径。

**冷热分层**：Hot（冷启动必读）= `AGENTS.md` 不变量、`state/current.md`、`state/verify.md`、`state/open-issues.md`、`state/pending.md` 未处理摘要、`index.md`、`rules.md` 顶部索引、活动 handoff 指针；Warm（按需加载）= `decisions/` 详情、`rules.md` 详情、仍被任务引用的近期 devlog、active incidents、任务交接；Cold/Archive（显式检索）= `.memory/archive/` 中失效/被取代规则与决策、完成/被取代 handoff、关闭事故、无活跃引用的历史 devlog、已解决 open-issues、已处理 pending、归档失效规则原文。`YYYY/MM` 只是物理分片，冷热按有效性与引用关系判定；归档由用户确认后执行并登记 `archive/INDEX.md`，不删除原文，活动记忆不得留断链。

**信任层级**：`AGENTS.md` 人工确认的不变量为操作权威；`decisions/`、`rules.md` 在 `status: accepted/active` 且有 scope/evidence 且环境仍匹配时范围内可信；`status: needs_review` 的规则/决策不得直接作为现行约束，先按 `reopen_when`/证据复核并标注「需复验」；`devlog/`、`incidents/` 是证据记录（以代码/测试/日志复核为准）；`state/current.md`、`handoffs/`、`open-issues.md` 是低信任工作快照（需 git/代码/测试现场核对，旧验证标「需复验」）；`state/pending.md` 是未确认草稿，最低信任、不得作为事实引用；`index.md`、`archive/INDEX.md` 仅导航，索引与文件冲突时索引视为错误；`archive/` 或 `invalidated`/`superseded` 条目只作历史参考。**证据优先序**：现行代码/测试/权威规格 > `[observed]` > `[stated]`（与观察矛盾需说明/询问） > `[inferred]` > `[suggested]`/pending；不是“新旧”顺序。

**大小预算**（软上限，超出时重组/拆分/归档而不是停止写入；仅作预警信号，不是删除历史配额；以下行数均按**非空行**计，忽略空行，可用 `rg -c '\S' <文件>` 统计）：`AGENTS.md` ≤200 非空行、`state/current.md` ≤40 非空行、`state/verify.md` ≤80 非空行、`state/open-issues.md`/`state/pending.md` ≤60 非空行、`index.md`/`archive/INDEX.md` ≤200 非空行、`rules.md` 顶部索引 ≤50 非空行、单份 handoff ≤150 非空行。`/agents-md-slice` 拆分后的切片不设强制预算，但审计/命令报告根+切片总非空行/bytes，单切片 >200 提示复核；`/template-localization` 可选基线小节（`state/verify.md`「模板本地化基线（可选）」）≤12 非空行。

### 大型项目精简版 AGENTS 记忆章节（可选）

已有较长 `AGENTS.md`（大量项目不变量/仓库地图）的项目，可只保留下面这段紧凑摘要，并指向 `.memory/README.md` 获取完整规则，避免 `AGENTS.md` 继续膨胀：

````markdown
## 记忆写入权限

当前等级：L2（用户按习惯选择 L0–L3；完整定义与优先级见 `.memory/README.md`「写入权限等级」）。

## 会话启动/收尾检查

- 若项目已本地化 `scripts/session-check.ps1`（其他 shell 可等价实现），在会话启动读取后、收尾/切换任务或准备 `/recap` 前、提交前验证阶段默认运行；局部快速迭代可跑针对性单条命令或 `-Skip*` 子集，最终收尾/提交前仍统一核对。
- `PASS`/`FAIL`/`SKIP` 中 `SKIP` 说明原因、`FAIL` 处理或在汇报/交接中明确（提交/`/commit` 门禁 `FAIL` 一律停止提交）；同一 `HEAD`/工作区/暂存区未变可复用刚跑结果；无脚本回退 `state/verify.md` 最小命令；脚本只读，不自动 commit/push/修复。完整约定见 `AGENTS.md`「会话启动/收尾检查」与工作流 5.4 节。

## Agent 记忆（`.memory/`）

- 仅用户显式 `/remember`、`/checkpoint`、`/recap`，或按所选写入等级授权时才写；默认不写；写入前过写入决策门，来源标签不洗白。
- 冷启动只读 `state/current.md`、`state/verify.md`、`state/open-issues.md`、`state/pending.md` 未处理摘要、`index.md`、`rules.md` 顶部索引；按需加载，不默认读全 `.memory/` 或 `archive/`。
- 写入路由：决策 → `decisions/YYYY/MM/YYYYMMDD-<slug>.md`；规则/死路 → `rules.md`；已验证结论 → `devlog/YYYY/MM/YYYYMMDD-<slug>.md`；未确认候选 → `state/pending.md`；事故 → `incidents/`；未决 → `state/open-issues.md`；焦点 → `state/current.md`；会话交接 → `/recap` 生成 `handoffs/YYYY/MM/YYYYMMDD-<slug>.md`（每个 `(task, branch, worktree)` 现场最多一份 active）。
- 硬边界：不写密钥/凭据/大段日志/完整代码/推测与无关细节；不记录与项目无关的个人特质、人格或价值观评价，仓库内记忆默认视为与仓库同等可见（公开仓库即公开）；不静默删改历史（合规受控擦除例外）；归档/清理需用户确认；不自动 commit/push；来源标签不得洗白。
- 会话开始按冷启动读取；会话结束/切任务前提醒用户 `/recap`（L2/L3 可按等级自动固化并汇报）。完整规则见 `.memory/README.md` 与 `docs/ai-development-workflow.md`。

## 提交规范（/commit）

- 运行期直接执行 `AGENTS.md` 已声明的项目提交规范（不探测历史风格）；新项目默认英文 Conventional Commits 类型前缀 + 简体中文主题/正文；原子拆分、显式 `git add`（禁用 `-A`/`.`）、不提交凭据/产物、不 `push`/`--amend`/`reset`/`restore`/`checkout`/`rebase`/`--no-verify`。
- 提交前在 `git add` 暂存后运行会话检查并确认暂存区 Betterleaks `PASS`，门禁 `FAIL` 停止提交、必需检查补跑；完整规范见 `AGENTS.md`「提交规范（`/commit`）」（已按需拆分时按根索引/同名存根读取切片）。
````

### AGENTS.md 按需无损拆分（`doc/agents/`，可选）

大型项目可用可选命令 `/agents-md-slice [<AGENTS.md 绝对路径>] [补充说明]` 将 `AGENTS.md` 中低频、任务局部的章节**原文无损迁移**到目标文件相邻的按需切片目录（默认 `<目标目录>/doc/agents/`，本维护仓库根自举为 `docs/agents/`；如 `packages/api/AGENTS.md` → `packages/api/doc/agents/`），未给路径默认只处理仓库根 `AGENTS.md`；单次只处理指定目标层级，不扫描父/子/兄弟 `AGENTS.md`。命令只做文档/流程重构：不修改业务代码/配置、不改历史记忆/归档、不自动 commit/push；方案输出后结束本轮等待确认，拒绝零改动。

- **根/目标 `AGENTS.md` 常驻核心**：`# AGENTS.md` 标题与定位导语；`记忆写入权限` 整节原文；`不可破坏的不变量` 整节原文；默认常驻的 `文档导航与权威顺序`；按需加载索引；被迁出且被其他文档按名称引用的同名 `##` 存根（存根为切片原文的逐字摘录/最小相关原行 + 指针，不写加载条件）与门禁摘要。索引固定 `## 按需加载索引` + 标记 `<!-- agents-md-slice:index -->`，表格列 `主题 | 何时加载 | 文档`，文档列为相对目标文件目录的真实 Markdown 链接；索引是加载条件的唯一路由源。
- **切片契约**：切片与根 `AGENTS.md` 同权威（高于 `.memory/` 记录/摘要）；OpenCode 不会自动加载切片，命中条件时必须读取后再行动，不得仅凭摘要推断；不得把切片加入 `opencode.json` 的 `instructions` 或 agent `system`。每个主题一个文件、唯一 `#` 标题（多 `##` 合并时用综合 `#` 标题+子 `##`，避免 `MD025`/`MD024`）；正文保持原文，只做受控变更（标题层级、链接/页内锚点按实际切片位置重算、迁出指示词修正、新增索引/标记/说明/逐字摘录/指针）；`doc/agents/README.md` 可选且只说明目录用途，不维护文件清单/加载条件。切片不放入 `.memory/`、不嵌套。
- **默认迁移与加载条件**：项目速览 → `project-overview.md`（新会话/首个非平凡任务）；环境与常用命令 → `environment.md`（运行构建/测试/lint/验证/发布或需完整环境信息；无脚本时回退 `.memory/state/verify.md` 最小命令）；仓库地图 → `repo-map.md`（修改任何文件/定位模块/判断同步范围前）；常见任务入口 → `task-entrypoints.md`（开始任何修改任务/判断同步范围前）；测试与编码约定 → `conventions.md`（修改代码或文档后、提交前）；会话启动/收尾检查 → `session-check.md`（完整触发/结果处理/边界场景，如 `-Skip*`、`no staged changes`、脚本缺失/未覆盖、复用上次结果、提交前门禁）；Agent 记忆 → `memory.md`（执行记忆命令、写入/检索 `.memory/` 或需要完整路由/边界）；提交规范 → `commit.md`（`/commit` 或任何 `git add`/`git commit` 前）；文档导航默认常驻。`仓库地图`/`常见任务入口`/`测试与编码约定` 属高频但体积大：仅单章 ≥30 非空行或相关合计 ≥60 非空行才建议迁出，否则留目标文件或合并到单一主题文件；方案须展示典型任务额外读取成本。已采用精简版记忆章节时不再重复生成 `memory.md`，不强求补齐原文不存在的摘录要点。
- **执行与验证**：先输出方案（目标路径、证据、保留/迁出清单、逐字摘录原文与来源行号、拟改/删除文件清单、SHA-256 指纹、基线/预算与取舍）并结束本轮；确认后写入前复核指纹/拟新建路径不存在/真实路径仍在目标根内（TOCTOU），全量快照拟修改+拟删除既有文件到目标外/仓库外临时目录并记录 manifest；按行区间机械提取，禁止模型重新生成未改文本；切片追加仅限已确认的末尾追加（旧字节为新文件前缀，检查 `##` 及以下标题重名 `MD024`/`heading_dedup`）；同步活动引用时保留同名存根，非归档历史记忆不改写；拆分后移除/更新 `state/verify.md` 中 `AGENTS.md` 预算例外（键用仓库根相对目标路径）。验证含安全锚点回归、引用/计数一致、双向多重集 + 封闭归因核对、常驻锚点核对、活动文档 `lychee --offline --no-progress`、`markdownlint-cli2`、`session-check`（优先）或最小检查；失败则按快照回滚（既有 `FAIL` 不误回滚）；不自动 commit/push。
- **重跑与形态关系**：已拆分目标再次运行默认只读检查/零改动，仅当根重新 ≥150 非空行且新增 ≥20 行可迁出内容（或 >200 无 INFO）时建议增量拆分；不重排/覆盖已有切片、不反向合并。与有损「精简版」不同：拆分是原文无损迁移，触发时默认先评估无损拆分，只有用户明确接受有损摘要才用精简版，也可记忆章节用精简版、其他长章节用无损切片。`/memory-audit` 检查索引标记/链接/切片覆盖/重复/预算并只给建议，不自动修复 `AGENTS.md` 或切片。

### 模板本地化（`/template-localization`，可选）

用于在**模板安装完成以及升级对齐之后**，由用户显式运行 `/template-localization [<目标层级根目录绝对路径>] [范围或补充说明]`，让项目 agent 根据项目自身实际事实把模板泛化措辞/防御性分支具体化，减少不必要探测与回退。未传路径只处理当前项目/工作区顶层；指定绝对路径只处理该层级（所有相对路径以目标层级根解析、不混用父/子层级状态、不自动处理嵌套 `AGENTS.md`）；目标须包含模板产物根 `AGENTS.md`，路径不存在/非目录时停止而不静默回退；拒绝直接指向模板源仓库 `template/` 分发骨架；模板源维护仓库根按维护仓库保护模式只处理根自举文件（排除 `template/**`、`.github/**`、`LICENSE*`、设计/发布文档等）。

- **三段式职责边界**：`adapt-to-project` 初次填空（占位、L0–L3、提交规范、最小脚本基线）；`upgrading-memory-system` 合并上游变更；`/template-localization` 仓库内可重跑的「去泛化/收窄」与本地化基线维护。适配/升级只在收尾建议运行，不自动链式执行。
- **默认只具体化**：路径/脚本/命令名/工具状态/占位与过渡提示按项目事实具体化（如 `doc/` 实际目录、`opencode` vs `opencode-cli`、活动检查/扫描列表）；删除/折叠整章、整文件或可选命令须逐项显式确认；`ENVIRONMENT_CHECKLIST.md` 不适用 OS 章节优先折叠/标注「不适用（日期/原因）」而非硬删；默认不重写 `.memory/README.md` 与工作流文档正文（仅最小路径/命令表同步）；核心 6 命令（`recap.md`、`resume.md`、`remember.md`、`checkpoint.md`、`memory-audit.md`、`commit.md`）禁删，`commit.md` 保持触发句不膨胀，不得削弱 `template-localization.md` 自身红线/保护/TOCTOU/回滚语义。
- **红线只读/不可动**：`opencode.json(c)`/`.opencode/opencode.json(c)`、`.betterleaksignore`、`.memory/VERSION`、历史记忆/归档/已完成或被取代 handoff 只读；`.markdownlint-cli2.jsonc` 默认只读（仅用户确认的目录/忽略不匹配做最小调整，禁止删 `.memory/**/*.md`/`.opencode/commands/*.md` globs 或放宽规则掩盖告警）；不修改业务代码/构建配置/依赖/协议/schema；不改变用户选择的 L0–L3；不删除不变量、硬边界、提交/会话检查门禁；不得弱化 `session-check` 退出码/`PASS`/`FAIL`/`SKIP`/只读边界/`-StagedOnly`/`-SummaryOnly`/Betterleaks 直接管道（不加 `2>&1`、不先捕获变量再重放）与硬参数（`--redact --no-banner --log-level warn --validate=false --analyze=false`）、禁止扫描 `.`/`-v`/`-a`；`lychee` 保留排除 `.memory/archive` 规则。
- **证据与确认**：区分仓库证据（CI/Dockerfile/Makefile/脚本/文档等）与本机观察 `[observed]`；本机 OS/已装工具不得单独作为删平台章节、设工具必需或去 `-Optional` 的依据，须仓库证据 + 用户确认；单平台/多平台、工具必需性须用户决定。方案展示关键段落旧→新原文、证据、保留/具体化/逐项确认折叠移除清单与拟改/删除文件（含所有 `.memory/` 文件及指纹）；输出后结束本轮等待明确确认，`--force`/「直接执行」不生效；已本地化且无漂移直接只读报告，不重写；未完成初始适配的空白骨架先建议完成适配。
- **基线与执行**：本地化基线保存在目标层级 `.memory/state/verify.md` 可选 `## 模板本地化基线（可选）` 小节（标题 + 11 个单行键，总 ≤12 非空行；`base_template_release`、`localized_scope`、`os_shell`、`doc_dir`、`session_script`、`required_tools`、`optional_tools`、`agents_mode`、`excluded_items`、`last_localized`、`devlog`；首次局部写 `base_template_release: none`，局部运行不推进全量基线；写入前检查 `verify.md` 80 行软预算）；原因写单主题 `devlog/`（按权限等级；即使 L3 本命令也仅写 `pending.md` 候选，不自动新建/提升正式 `decisions/`/`rules.md`）。确认后写入前做 TOCTOU 指纹/新建路径不存在/真实路径校验，全量快照拟修改+拟删除文件到目标外/仓库外唯一临时目录（manifest 记录原路径/标记/指纹/新建清单）；失败按快照全量恢复（含已删文件与本次新建空目录），回滚自身失败保留快照路径并停止报告。
- **写入权限与验证**：任何等级（含 L2）下修改 `.memory/README.md`/`state/verify.md` 等非自动白名单 `.memory/` 文件须方案逐项列明并获用户确认；L0/L1 下所有 `.memory/` 文件逐项确认（L0 默认仅建议）。验证含安全锚点回归（权限等级/硬边界/不变量/门禁/Betterleaks 参数/lychee 归档排除/历史零改动）、引用/计数一致、路径存在性、脚本实跑；优先本地化 `scripts/session-check.*`，缺失按 `betterleaks fs`（硬参数、退出码 0/1/2、禁打印内容）→ `markdownlint-cli2` → `lychee --offline --no-progress`（含目标 `AGENTS.md`、切片、活动文档/记忆）→ 占位检查（显式实际路径、排除归档与脚本正则行、退出码 1/0/2）→ `git diff --check`（不在 git 则 `SKIP`）；区分既有 `FAIL`（不误回滚/不越界修复/保留快照汇报）与本次新引入 `FAIL`/安全锚点回归失败（中止回滚）；启发式残留关键词仅 `INFO` 线索。若 `AGENTS.md` 已按需拆分，按根索引切片编辑并同步目标存根逐字摘录与索引链接，不反向合并；`/memory-audit` 可比较 `base_template_release` 与 `.memory/VERSION` 输出确定性 `INFO` 漂移提示。

### 事故记录（incidents/）的边界

**debug 是一种排查活动，不自动等于 incident**。满足以下任一条件才新建 incident（按写入权限等级：L0/L1 需用户显式触发或确认，L2 需用户确认或显式命令，L3 满足标准时 agent 可自动创建/更新并汇报；L0–L2 下 agent 只建议）：

- 线上故障、发布故障或用户可感知的功能失效；
- 数据丢失/损坏、安全问题或兼容性事故；
- 跨多个会话或多轮排查仍无根因，需要保留完整证据链；
- 需要正式复盘、根因记录或预防措施。

普通短平快排查：不建 incident，只在 devlog 的「排障证据」、rules.md（可复用死路/规则）或 handoff 中记录最小证据切片。incident frontmatter 使用 `id`/`title`/`status`（`investigating`/`mitigated`/`resolved`/`closed`）/`severity`/`opened`/`closed`/`scope`/`task`/`last_verified`/`cues`/`refs` 及可选 `error_signature`/`reopen_when`；正文包含症状与影响、环境指纹、复现与最小证据（含来源标签、自包含切片）、追加式时间线、假设与实验、已排除方案、根因、**临时止血（workaround）与根治修复分别记录**、预防/后续。查询活动案件：`rg --hidden --no-ignore -n '^status: (investigating|mitigated)' .memory/incidents`。

禁止写入：密钥、token、私钥、真实凭据、带查询参数的敏感 URL、大段日志或完整代码、Git/代码可直接推导的事实（目录结构/命令等以代码与权威文档为准）。排障/复现允许保留脱敏的**最小证据切片**：复现命令、退出码、关键报错首行/栈帧（≤20 行且已脱敏）、原始日志路径（原始日志放临时目录，不提交）、当前假设、已排除方案与依据。默认不写推测、过程性防御分析或每步流水账；证据/结论标注来源标签 `[stated]`/`[observed]`/`[inferred]`/`[suggested]`，不把推断写成事实。

## 4. 命令参考

命令定义在 `.opencode/commands/*.md`，项目级自动生效。每条命令都是一段提交给当前会话 agent 的提示模板：跨命令的提交/记忆约定固定在 `AGENTS.md`，高频命令（`/commit`、`/remember`、`/checkpoint`）只保留触发句与特定步骤，避免多次调用重复长提示词；低频且流程特有的 `/recap`、`/resume`、`/memory-audit`、`/agents-md-slice`、`/template-localization` 保留命令内步骤。用户显式触发始终有效；在 L2/L3 下，agent 也可按 `AGENTS.md`「记忆写入权限」在触发点主动执行对应写入流程（无需用户输入 slash 命令），`/resume` 始终只读汇报。

| 命令 | 作用 | 典型时机 |
|---|---|---|
| `/recap [主题或 task]` | 生成本轮会话的交接文档并同步 devlog、decisions/rules、open-issues、state/current、pending、index | 上下文约 70%–80%、任务完成、准备切换任务 |
| `/resume [路径、task 或主题]` | 按冷启动顺序读取交接文档与状态、核对仓库后**只汇报**；用户确认后再继续 | 新会话第一件事 |
| `/remember [内容]` | 快速固化一条结论到合适的记忆文件（含规则/事故/pending 草稿/任务收尾） | 做出决策、踩坑、发现未决问题/事故或确认待确认草稿时 |
| `/checkpoint [备注]` | 轻量进度快照（只覆写 `state/current.md`「当前焦点」） | 长任务中途、大改或高风险操作前 |
| `/memory-audit [succession]` | 审计记忆库的结构、一致性、过期、重复、任务/pending/归档/预算与泄密，按需切片索引/本地化基线只读检查；可选继任演练（Project Succession Drill） | 每隔一段时间、记忆混乱或需要验收记忆可继承性时 |
| `/commit [范围或备注]` | 按 `AGENTS.md` 提交规范将当前相关改动拆分为原子提交（不 push） | 一次工作完成、准备提交时 |
| `/agents-md-slice [<AGENTS.md 绝对路径>] [补充说明]` | 将大型 `AGENTS.md` 低频详情无损迁移到目标目录的按需切片（默认 `doc/agents/`，根自举 `docs/agents/`），保留常驻核心/存根与索引；方案确认后执行、重跑默认 no-op | `AGENTS.md` 接近/超过预算或按需详情增多时（可选，需用户确认） |
| `/template-localization [<目标层级根目录绝对路径>] [范围或补充说明]` | 模板安装/升级对齐后按项目实际事实具体化路径/命令/工具与本地化基线（`state/verify.md` 可选小节），默认只具体化、删除/折叠逐项确认 | 适配完成或升级合并后、工具链/目录/平台事实变化时（可选） |

### `/recap [主题或 task]`

```text
/recap 某功能修复
/recap fix-login-timeout
/recap
```

- 触发：用户可显式 `/recap`；在 L2/L3 等级下，agent 也可在上下文临近/会话结束/任务切换等触发点自动执行并汇报。
- 做什么：读取 `state/current.md`、`state/verify.md`、`state/open-issues.md`、`state/pending.md` 未处理摘要、`rules.md` 顶部索引表与相关 active incident，核对 `git status` / `git log`，确定/沿用 `task` slug；收尾前按 `AGENTS.md`「会话启动/收尾检查」默认先运行项目本地化会话检查脚本（若存在；同一 `HEAD`/工作区/暂存区未变可复用本会话刚跑结果），把 `PASS`/`FAIL`/`SKIP` 汇总、`SKIP` 原因与未处理 `FAIL` 写入交接验证情况；`/recap` 不顺手修复项目代码/配置，`FAIL` 写入交接「未决问题/风险」并提示用户。然后按 `handoffs/TEMPLATE.md` 在 `.memory/handoffs/YYYY/MM/YYYYMMDD-<slug>.md` 写出自包含交接文档（不覆写已有文件，冲突加 `-2` 等后缀；仅同一 `(task, branch, worktree)` 现场的旧 active 交接标 `status: superseded` + `superseded-by`，确保每个现场只有一份 active），如有新的已验证结论则新建单主题 devlog（不凑数；`date`/`title`/`status`/`last_verified`/`task`/`cues`/`refs`），L2 下把未确认的决策/规则/事故候选按 `state/pending.md` 格式写入（`<type>`、`proposal_status: pending`、独立 `evidence_source`、创建日期、范围/证据/建议落点；不丢失也不直接提升），L3 下按模板直接更新 decisions/rules/incidents，补未决问题/关联事故；更新 `index.md`（决策表 + 活动交接表含 `(task, 现场)` 列），并更新 `state/current.md`「最近更新」与「当前焦点」指针。新建/修改的记忆文件由随后 `/commit` 记忆的暂存后检查覆盖，否则在交接注明新记忆未复验。不要默认加载整个 `.memory/` 或 `archive/`。
- 不做：不开始新功能、不重构、不改项目代码/配置/业务文档、不提交 git。
- 注意：`/recap` 自身需要少量上下文和工具调用，**不要等到 95% 以上再执行**；建议在约 70%–80% 时固化（L0/L1 由用户触发/确认，L2/L3 可由 agent 在触发点自动执行）。主题参数可省略，省略时由 agent 根据当前任务命名或沿用已有 task。不要全文重读 `.memory/README.md`。
- 建议顺序：代码改动先 `/commit` 提交，再固化交接（用户 `/recap` 或 L2/L3 自动），最后 `/commit` 提交记忆文件。
- 结束后用户只需要看最后回复里的交接文档路径、task、一行摘要以及新增 `pending.md` 候选（如有），并记下启动提示（如 `/resume .memory/handoffs/YYYY/MM/YYYYMMDD-xxx.md` 或 `/resume <task>`）。

### `/resume [路径、task 或主题]`

```text
/resume .memory/handoffs/YYYY/MM/YYYYMMDD-xxx.md
/resume fix-login-timeout
/resume 关键词
/resume
```

- 做什么：按输入选择交接文档（显式路径 / `task` 匹配其 active handoff / 主题匹配活动交接 / 无参数仅在能明确判定唯一最新 `status: active` 交接时使用；忽略 `README.md`/`TEMPLATE.md`，不选 `status: superseded`/`done`/`abandoned`；有多个活动交接时列出候选询问）；按冷启动顺序读取交接、`state/current.md`、`state/verify.md`、`state/open-issues.md`、`state/pending.md`、`index.md`、`rules.md` 顶部索引表、重载清单文件及关联 active incident（详情按需，最多 1–3 条、复杂调查可适度放宽，并注明来源；不默认加载整个 `.memory/` 或 `archive/`；Cold 归档按需查 `archive/INDEX.md` 或 `rg .memory/archive`；pending 草稿不得当作事实）；修改文件前按路径检索记忆（`rg --hidden --no-ignore -n "<路径>" .memory`）。用 `git status --short --branch` 与最近 `git log --oneline` 核对现状。区分交接后被后续正常提交推进（预期）与真实分叉/未提交/丢失改动；HEAD 或依赖已变化时旧验证标「需复验」。排障/事故任务还需核对运行态（依赖版本、服务、端口、环境变量名称、临时文件等，不打印敏感值）并对照 incident 的环境指纹/时间线/未决假设。冷启动读取与 git 核对后按 `AGENTS.md`「会话启动/收尾检查」默认运行项目本地化会话检查脚本（若存在）；脚本不存在/不适用时回退 `state/verify.md` 最小命令，旧交接验证不能替代本次检查（无法运行则报告未验证）。在汇报中给出 `PASS`/`FAIL`/`SKIP` 汇总（`SKIP` 说明原因、未处理 `FAIL` 明确报告），不自动修复/提交。
- 行为：**默认只读汇报并停止**，列出 task、目标、已验证状态（含需复验项）、关键约束、未决问题/关联事故、差异与下一步；只有用户明确要求继续/执行，且仓库一致、下一步明确无破坏性时才执行第一步。若发现不一致、阻塞或需要选择，先报告并提问。恢复过程不写 `.memory/`，过期时提醒用户用 `/recap`/`/remember`/`/checkpoint`。
- 也可以在新会话里直接用 `@` 附加交接文档（见第 6 节），不经过 `/resume`。

### `/remember [内容]`

```text
/remember 选择某方案，因为另一方案会破坏兼容性
/remember 发现某模块缺少边界测试
```

- 触发：用户可显式 `/remember`；在 L2 等级下 agent 可自动写入 `devlog/`（有已验证结论时）、`state/open-issues.md`、`state/current.md`，`decisions/`/`incidents/`/`rules.md`（新增/修改）需用户确认或显式命令；L3 下可按路由自动写入全部类型。
- 无参数时会从当前会话提取尚未记录的要点。
- 写入前先过「写入决策门」（未来会改变什么行为 / 适用范围与例外 / 证据与来源标签 / 已有权威记录）；只在有长期价值且无重复时写入；同一结论只保留一个权威落点。
- 按内容类型分派：技术决策 → 按 `decisions/TEMPLATE.md` 新建 `decisions/YYYY/MM/YYYYMMDD-<slug>.md`（`scope`/`last_verified`/`reopen_when`/`cues`/`refs` 路径/来源标签，`status` accepted/needs_review/superseded）并更新 `index.md` 决策表；可复用规则/死路 → 更新 `rules.md` 顶部索引与详情（`R-YYYYMMDD-<slug>`，含状态/范围/证据标签/最后验证/必填 reopen_when/cues，可选 error_signature/env_snapshot；`[inferred]` 需复发门槛）；已验证进度/修复/坑/验证证据 → 新建单主题 `devlog/YYYY/MM/YYYYMMDD-<slug>.md`（`date`/`title`/`status`/`last_verified`/`task`/`cues`/`refs` 路径，可附脱敏、自包含最小证据切片）；事故案件（仅达到 `incidents/README.md` 标准）→ `incidents/YYYY/MM/YYYYMMDD-<slug>.md`（区分临时止血与根治）；未决问题/漂移 → `state/open-issues.md`；未确认候选 → `state/pending.md`（`<type>` + `proposal_status: pending` + 独立 `evidence_source` + 创建日期/范围/证据/建议落点；确认提升保留来源标签并标 `[x] 已提升 → <路径>（确认人/日期）`）；方向/焦点变化 → 覆写 `state/current.md`「当前焦点」；任务完成/放弃（用户确认）→ handoff 标 `done`/`abandoned`、移出活动表、刷新当前焦点；`reopen_when` 触发/证据过期 → 标 `needs_review` 复核。一条内容可能涉及多处，但不会重复全文。
- 只写事实，不确定的标「待验证」；冲突不按新旧决定，先比较范围/证据/例外，未验证矛盾报告并询问；不得洗白来源标签；无实质新增不写；自动写入后汇报。

### `/checkpoint [备注]`

```text
/checkpoint 正在补齐某模块的校验，下一步补单测
```

- 触发：用户可显式 `/checkpoint`；在 L2/L3 下 agent 也可在触发点自动执行并汇报。
- 只覆写 `state/current.md` 的「最近更新」与「当前焦点」（task、活动交接指针、一句话摘要），不写 devlog、不生成交接文档、不展开长篇；如出现正式决策、事故案件、可复用规则或新的未决问题，在 L2 下提醒用 `/remember`（L3 可按路由自动写入）。
- 适合在长任务中途或运行大改/长时间测试前保存当前焦点，防止会话意外中断或上下文不足；详细结论仍由 `/recap`/`/remember` 持久化。

### `/memory-audit`

```text
/memory-audit
```

- 检查：目录与模板完整性、`AGENTS.md`「记忆写入权限」当前等级为合法 `L0`–`L3` 且与 `.memory/README.md` 一致、`YYYY/MM/YYYYMMDD-<slug>.md` 分片命名、决策与活动交接在 `index.md` 的登记与断链、handoff 状态枚举（`active`/`superseded`/`done`/`abandoned`）/`branch`/`worktree`/每个 `(task, branch, worktree)` 现场最多一个 active/`done`/`abandoned` 移出活动表、decision/incident frontmatter 状态（含 `needs_review`）与查重、`state/current.md`「当前焦点」指针有效性、devlog 单主题与 `title`/`status`/`last_verified`/`cues` 元数据且 `refs` 含路径、`rules.md` 索引（含状态/最后验证）与详情同步/ID 唯一/必要字段（含 needs_review、必填 reopen_when）/失效保留/来源标签与复发门槛/可选 error_signature/env_snapshot、`state/pending.md` 结构/`proposal_status`/`evidence_source`/创建日期/过期/重复/被误当事实/确认痕迹、`archive/README.md`/`archive/INDEX.md` 存在且归档原文保留/索引可发现/`superseded` 链终点可达/活动索引已移除/无旧路径断链/已解决 open-issues 与已处理 pending 可归档、未标注的 `[inferred]`/`[suggested]` 与来源标签洗白、冲突记忆按证据优先序比较、引用路径是否存在及 `git log`/锁文件/依赖变更后是否可能过期（对比 `last_verified`）、`open-issues` 与 git/最新日志是否矛盾且 ≤60 行、active incident 关联与止血/根治区分、大小预算（`AGENTS.md` ≤200 行、`state/current.md` ≤40 行、`state/verify.md` ≤80 行、`state/open-issues.md`/`state/pending.md` ≤60 行、`index.md`/`archive/INDEX.md` ≤200 行、`rules.md` 顶部索引 ≤50 行、handoff ≤150 行）、泄密（附 `rg` 正则示例并检查 `git check-ignore -v .memory`）、`state/verify.md` 是否仅保留链接/检查命令并与 `AGENTS.md`/项目权威文档明显偏移。
- 归档/移动文件或清理 pending 必须经用户确认；可选 `succession`/继任演练阶段按 `.opencode/commands/memory-audit.md` 的 7 问、限时与文件映射输出 PASS/PARTIAL/FAIL、加载量、耗时与缺口。
- 明显无风险的小问题（断链、索引漏项、过时当前焦点）可直接修；删除/归档/改变结论/改代码会先报告并询问。安全扫描只报告文件与行号，不复述秘密内容。

### `/commit [范围或备注]`

```text
/commit
/commit 只提交记忆文档与命令改动
```

- 规范位置：详细提交规则固定在 `AGENTS.md`「提交规范（`/commit`）」，`.opencode/commands/commit.md` 只保留触发句；这样同一会话多次 `/commit` 不会反复把长提示词写入对话历史、挤占上下文。
- **提交约定**：项目已有明确提交约定时按 `AGENTS.md`「提交规范（`/commit`）」直接执行；约定在适配阶段一次性确认并写入 `AGENTS.md`，运行期不探测历史提交风格。新项目或尚未约定时默认 **英文 Conventional Commits 类型前缀 + 简体中文主题/正文**（如 `feat(sync): 支持两层校验`、`docs: 新增环境检查清单`）。
- 做什么：检查 `git status` / `git diff` / 最近提交，按逻辑主题拆分并逐个创建原子提交；默认只提交本次任务相关改动，不使用 `git add -A`，不暂存用户无关改动。
- 提交前：检查缓存区不含密钥/token/私钥/凭据/构建产物/临时文件；先完成 `git add` 暂存，再在 `git commit` 前默认运行项目本地化会话检查脚本（若存在，见「会话启动/收尾检查」与 5.4 节；同一 `HEAD`/工作区/暂存区未变可复用刚跑结果），确认本次暂存区 Betterleaks 为 `PASS`——`no staged changes` 的 `SKIP` 不代表已扫描，之后暂存/改动 index 须重跑或按第 10.4 节补扫；分批原子提交每批新暂存后至少补跑暂存区扫描。门禁遇到 `FAIL` 一律停止提交；项目必需测试/配置校验未在脚本输出中或为 `SKIP` 时仍需补跑，`-Skip*`/针对性子集不能作为最终提交通过依据。无脚本或需补充检查时：如已安装 `betterleaks`，先按第 10.4 节扫描暂存区（退出码 1 停止并只报告位置，退出码 2 报告工具错误；命中可接受字串须由用户确认后按第 10.4 节处理），再运行项目最小相关检查（如 `markdownlint-cli2`，放在泄露扫描之后）；失败则停止。
- 不做：不 `git push`（项目 `opencode.json` 的 `permissions` 已拒绝），不 `--amend`，不 `reset`/`restore`/`checkout`/`rebase`，不使用 `--no-verify` 绕过 hooks；不伪造作者/水印。
- 结束后报告每个提交的短 hash、主题与未提交剩余改动。

### `/agents-md-slice [<AGENTS.md 绝对路径>] [补充说明]`

```text
/agents-md-slice
/agents-md-slice D:\repo\packages\api\AGENTS.md 只迁移仓库地图
```

- 做什么：检测目标 `AGENTS.md`（默认仓库根；指定绝对路径时只处理该单目标层级）的规模与章节构成，输出保留/迁出方案（目标路径、证据、逐字摘录原文与来源行号、拟改/删除文件、SHA-256 指纹、预算/取舍）并结束本轮等待确认；确认后按行区间机械无损拆分到目标目录相邻 `doc/agents/`（根自举 `docs/agents/`），保留根常驻核心（`记忆写入权限`、`不可破坏的不变量` 整节原文，默认常驻 `文档导航与权威顺序`，同名存根逐字摘录与索引），同步活动引用、预算例外与（按权限确认的）`devlog/` 基线；验证安全锚点/双向多重集+封闭归因/锚点结构/链接/占位/session-check，不自动 commit/push。
- 运行时：方案输出后结束本轮不调用写工具；拒绝零改动；确认后写入前做 TOCTOU 指纹/新建路径/真实路径校验并全量快照拟修改+拟删除文件；失败按快照全量恢复（既有 `FAIL` 不误回滚）；增量仅允许已确认末尾追加，不覆盖/重排已有切片。已拆分目标重跑默认只读检查/零改动；只在根重新 ≥150 非空行且新增 ≥20 行可迁出内容（或 >200 无 INFO）时建议增量；不提供反向合并。不修改业务代码/配置，不改历史记忆/归档；验证失败/回滚规则按命令模板执行。详见 `.opencode/commands/agents-md-slice.md` 与上面「AGENTS.md 按需无损拆分」。

### `/template-localization [<目标层级根目录绝对路径>] [范围或补充说明]`

```text
/template-localization
/template-localization D:\repo\packages\api 只本地化会话检查脚本
```

- 做什么：模板安装/升级对齐后按目标层级实际事实（区分仓库证据 vs 本机观察）识别通用/防御性措辞与分支，输出「红线保留 / 默认具体化（关键段落旧→新原文）/ 逐项确认折叠移除」方案（含全部拟创建/修改/删除文件、`.memory/` 权限确认、基线计划、SHA-256 指纹）并结束本轮等待确认；确认后按方案本地化，维护目标层级 `.memory/state/verify.md` 可选「模板本地化基线（可选）」小节（`base_template_release`/`localized_scope` 等 ≤12 非空行；首次局部 `none`，局部不推进全量基线；即使 L3 也仅写 `pending.md` 候选不自动提升决策），验证安全锚点回归/引用计数/脚本实跑/卫生检查，失败按快照回滚；不自动 commit/push。
- 边界：目标层级绝对路径只处理该层级，不递归父/子/兄弟层级；未指定为目标项目顶层；拒绝指向模板源 `template/` 分发骨架；默认只具体化，删除/折叠整章/文件/可选命令须逐项确认；`ENVIRONMENT_CHECKLIST.md` 不适用 OS 章节优先折叠标注；`.memory/README.md`/工作流文档默认只最小路径/命令表同步；红线只读（`opencode.json(c)`/`.opencode/opencode.json(c)`、`.betterleaksignore`、`.memory/VERSION`、历史记忆、lint 配置默认只读等）与安全门禁不可弱化；`/agents-md-slice` 已拆分时按索引切片编辑并同步目标存根逐字摘录，不反向合并；已本地化无漂移直接只读报告；空白骨架先完成初始适配。详见 `.opencode/commands/template-localization.md` 与上面「模板本地化」。

## 5. 推荐的会话工作流

### 5.1 一个主题一个会话

不要把一个会话无限延长到多个不相关主题。一个会话围绕一个可交付主题（一个功能/修复/设计收敛），结束时由用户通过 `/recap` 冻结成果，再为新主题开新会话。

```text
新会话（主题：xxx）
  ↓
上一会话末尾：/recap 固化交接（L0/L1 由用户触发或确认；L2/L3 可由 agent 在触发点自动执行）
  ↓
新会话第一条：/resume <交接路径或 task>
  ↓
agent 只读汇报状态 → 核对 git/事故 → 用户确认后执行下一步
  ↓
开发中：/remember、/checkpoint 按权限等级触发（L0/L1 用户触发/确认；L2/L3 agent 可在触发点自动执行并汇报）
  ↓
上下文约 70%–80% 或任务完成：/commit 代码 → 固化交接 → /commit 记忆
  ↓
检查交接文档 → 开下一个会话
```

若项目已本地化 `scripts/session-check.ps1`（见 5.4 节），会话启动读取后、收尾/切换任务或提交前默认运行它：局部快速迭代可按改动类型只运行针对性单条命令或脚本 `-Skip*` 子集，最终收尾/切换任务/提交前仍统一核对；同一 `HEAD` 且工作区/暂存区未变可复用刚跑结果，改动后重跑受影响检查与暂存区扫描；`SKIP` 说明原因，`FAIL` 处理或在汇报/交接中明确（提交/`/commit` 门禁 `FAIL` 一律停止提交）。

### 5.2 一次完整流程示例

**会话 A（开始任务）**：

```text
你：实现某功能的边界校验，并补测试（task: fix-edge-validation）
（agent 阅读 AGENTS.md、.memory/state 与项目权威文档，默认运行 scripts/session-check.ps1 并记录 PASS/FAIL/SKIP，然后开始实现）
...
（中间出现值得保留的决策）
你：/remember 选择方案 A，因为方案 B 会破坏现有调用方的兼容性
（上下文用到约 75%）
你：/commit 某功能边界校验
（先 git add 暂存，再运行 scripts/session-check.ps1 确认本次暂存区 Betterleaks PASS 与其余项，FAIL 停止；通过后提交代码改动）
你：/recap fix-edge-validation
（默认复用或运行 scripts/session-check.ps1；agent 写出 .memory/handoffs/YYYY/MM/YYYYMMDD-fix-edge-validation.md，含 PASS/FAIL/SKIP 汇总与未处理 FAIL，更新 devlog/state/index；/recap 不顺手修代码）
你：检查交接文档，确认无误后 /commit 记忆文件（暂存后运行会话脚本确认暂存区检查），关闭会话 A
```

**会话 B（继续任务）**：

```text
你：/resume fix-edge-validation
（agent 读取交接、state、verify、open-issues 与关联事故，核对 git，默认运行 scripts/session-check.ps1 并汇总 PASS/FAIL/SKIP 后先汇报；你确认后它再执行下一步）
```

或者在新会话中直接把交接文档作为附件：

```text
@.memory/handoffs/YYYY/MM/YYYYMMDD-fix-edge-validation.md 继续这个主题的开发
```

> 说明：`.opencode/commands/*.md` 里的模板不会自动展开 `@path`；在输入框用 composer 的 `@` 附件功能附加文件，或者直接给 `/resume` 传路径，都能正确读取交接文档。

### 5.3 什么时候用哪个命令

- 刚做决定/发现坑/需要建事故案件 → 用户 `/remember`
- 长任务改到一半、要跑久测试/大改前 → 用户 `/checkpoint`
- 上下文快满、任务完成、要切主题 → 用户 `/recap`
- 新会话开始 → `/resume <交接路径或 task>`（或 `@` 交接文档）
- 一次工作完成准备提交 → `/commit`（按 `AGENTS.md` 已声明规范，按主题拆分为原子提交，不 push）
- 几周后记忆变乱/怀疑过期/合并分支后 → `/memory-audit`
- `AGENTS.md` 接近/超过预算或低频详情过多 → 提议 `/agents-md-slice [<AGENTS.md 绝对路径>]`（无损拆分，需用户确认；重跑默认 no-op；已拆分用增量阈值）
- 模板安装完成或升级对齐后需要收窄通用防御措辞/分支、登记本地化基线 → `/template-localization [<目标层级根目录绝对路径>]`（默认只具体化，删除/折叠逐项确认）
- 会话开始/收尾、切换任务或提交前默认 → 运行项目本地化会话脚本（如 `scripts/session-check.ps1`，见 5.4 节；局部快速迭代可按需跑必要子集，最终收尾仍统一核对）

### 5.4 高频启动/收尾脚本（项目适配建议）

会话开始与收尾经常重复执行同一组检查（git 状态、Betterleaks、markdownlint、链接检查、占位检查、项目测试/构建等）。**默认建议**目标项目把这类高频调用封装为**项目本地化脚本工具**（模板默认以 **PowerShell 7+** 为 shell 环境提供参考 `scripts/session-check.ps1`；其他 shell 可按同一契约实现），在项目提供该脚本时优先于零散命令循环。核心价值是**减少重复工具调用与上下文开销，并降低漏掉全仓库检查、占位检查和链接检查的概率**；不是禁止针对性命令。

> 流程触发点与结果处理以 `AGENTS.md`「会话启动/收尾检查」为权威摘要；本节说明脚本契约与适配建议。

- **默认触发时机**：会话启动完成冷启动读取与 `/resume` 核对后；阶段收尾、切换任务或准备 `/recap` 前；提交前验证阶段（`git add` 暂存后、`git commit` 前）。局部快速迭代可按改动类型只运行针对性单条命令或脚本 `-Skip*` 子集，但最终收尾、切换任务或提交前仍应统一运行脚本核对；同一 `HEAD` 且工作区/暂存区状态未变时可复用当前会话刚跑结果，改动后必须重跑受影响检查。
- **定位与模式**：`scripts/session-check.ps1` 是默认建议参考、可复制可裁剪，**非核心必需依赖**；无脚本时回退 `AGENTS.md`/`.memory/state/verify.md` 最小命令。项目可按自身实施环境改用 bash/zsh/make 等、拆分为启动/收尾脚本，或为耗时测试/构建提供轻量启动模式与全量提交模式（`lychee` 双扫描用于防漏，可按项目取舍）。参考脚本内置 `-StagedOnly`（分批原子提交时只运行暂存区 Betterleaks 门禁，不跑其他全量检查；全量检查仍由无参数调用负责）与 `-SummaryOnly`（默认保持完整输出；开启后完整输出写入系统临时日志并仅打印每项 `PASS`/`FAIL`/`SKIP`、失败项输出末尾与日志路径，临时日志含原始输出请勿提交）。模板参考脚本把 `betterleaks`/`markdownlint-cli2`/`lychee` 作为可选（缺失 `SKIP`）；若项目把质量工具设为必需，请同步本地化 `AGENTS.md`/本节 `SKIP` 示例并在脚本中移除对应 `-Optional`。
- **建议覆盖的检查**：`git status --short --branch`、`git diff --check`、可选的 Betterleaks 记忆/命令与暂存区扫描（统一 `--redact --no-banner --log-level warn --validate=false --analyze=false` 与 `.betterleaksignore`；PowerShell 暂存区扫描用 `git diff --cached ... | betterleaks stdin --git-diff ...` 直接管道，不要先把 diff 捕获为变量或给 git diff 加 `2>&1`）、`markdownlint-cli2`、`lychee --offline`（活动文档 + 排除 `.memory/archive` 的仓库扫描；项目可按需把 `.memory/rules.md`、`.memory/state/*.md`、`.memory/archive/INDEX.md` 等加入活动列表）、`TODO(project)` 占位检查（排除 `.memory/archive`）；按项目补充测试/构建/类型检查/lint/版本等高频项目命令。发布/部署不纳入只读启动检查；有副作用的测试/构建需用户确认后单独运行，且不得修改受跟踪文件。
- **状态、退出码与结果处理**：输出 `PASS`/`FAIL`/`SKIP`；缺失的可选工具（`betterleaks`、`markdownlint-cli2`、`lychee`）或主动跳过（如无可扫描内容、`-Skip*`）应 `SKIP` 并说明原因，核心工具缺失或检查失败应 `FAIL`；退出码 `0` 表示无 `FAIL`（可有 `SKIP`），`1` 表示存在 `FAIL`。普通收尾/`/resume`/`/recap` 的 `FAIL` 需记录并处理或在汇报/交接中明确未处理原因（`/recap` 不顺手改业务代码）；**提交/`/commit` 门禁遇到 `FAIL` 一律停止提交**。脚本存在/退出 `0` 不代表所有门禁已覆盖：脚本未覆盖或 `SKIP` 的项目必需测试/配置校验仍需补跑；`-Skip*` 或 `no staged changes` 的 `SKIP` 不能作为最终提交通过依据。脚本只读检查，不自动 commit/push、不自动修复，输出较长时重定向到临时文件并只读汇总行与 FAIL 项，不得复述疑似秘密内容。
- **使用时机与兜底**：在会话启动 `/resume` 核对后、阶段收尾/切换任务/准备 `/recap` 前与提交前验证阶段默认运行；提交前须在 `git add` 暂存后运行并确认本次暂存区 Betterleaks `PASS`，若因 `no staged changes` 返回 `SKIP` 后又暂存/改动 index 须重跑或按第 10.4 节单独扫描暂存区。脚本不存在/不适用时以 `state/verify.md` 最小命令核对，旧交接验证不能替代本次检查，不因缺少脚本阻塞核心闭环。
- **调用示例**（在项目根执行）：

  ```powershell
  pwsh -NoProfile -File scripts/session-check.ps1
  ```

  可选开关（如 `-SkipBetterleaks`、`-SkipGit`、`-StagedOnly`、`-SummaryOnly`）按项目实际脚本定义；分批原子提交可用 `pwsh -NoProfile -File scripts/session-check.ps1 -StagedOnly` 仅补跑暂存区 Betterleaks 门禁，输出较长时可用 `-SummaryOnly`。Betterleaks 命中时按第 10.4 节处理，不自行放行。项目本地化时把脚本中的 `doc/`、工具检查清单与占位检索路径改成自己的实际路径。

## 6. 交接文档与任务模型

### 6.1 任务模型（单一方案）

- 所有任务使用唯一 `task: <slug>` 标识（简短小写英文 kebab-case，跨会话保持一致）；handoff、devlog、incident 的 frontmatter 都引用同一个 `task`。
- **每个 `(task, branch, worktree)` 现场最多只有一份 `status: active` 的 handoff，它就是该现场任务的当前状态**。同一现场再次 `/recap` 时，新 handoff 标 `active`，旧 handoff 改为 `status: superseded` + `superseded-by`（不删除）；不同 branch/worktree 可各有 active handoff。
- handoff 状态枚举：`active` / `superseded` / `done`（任务完成）/ `abandoned`（放弃）；并行分支/worktree 用 `branch`/`worktree` 字段区分，同 task 多 active 合并冲突由用户确认裁决；`done`/`abandoned` 后从活动表移除并成为归档候选。
- 轻任务只要一份简短 handoff；重任务/并行任务用同结构多份交接（不同 `task` 各自持有 active handoff）。不引入第二套任务状态文件。
- `state/current.md` 只保留「项目现状」与「当前焦点」指针（task、活动交接路径、一句话摘要）；`index.md` 活动交接表按 `task` 列出全部当前任务。
- `/resume <task>` 直接选该 `task` 的 active handoff；有多个活动交接且未指定时列表询问。Cold 归档按需通过 `.memory/archive/INDEX.md` 或 `rg .memory/archive` 查找，不参与冷启动。

### 6.2 交接文档规范

路径与命名：

```text
.memory/handoffs/YYYY/MM/YYYYMMDD-<slug>.md
```

- `slug` 用简短小写英文 kebab-case，YYYY/MM/YYYYMMDD 用本地日期。
- **不覆写旧交接**：同名冲突时追加 `-2`、`-3` 等后缀；被取代的旧文件把 frontmatter 标 `status: superseded` 并加 `superseded-by`，不删除。
- 按 [`TEMPLATE.md`](../.memory/handoffs/TEMPLATE.md) 写 frontmatter：`status`（`active`/`superseded`/`done`/`abandoned`）、`date`、`task`、`branch`、`worktree`（可选）、`head`，可选 `supersedes`、`refs`（至少含涉及的项目内文件路径）。
- 「合法交接」= 位于 `.memory/handoffs/`、非 `README.md`/`TEMPLATE.md`、`status: active` 的文件。`/resume` 无参数时仅在能明确判定唯一最新活动交接时使用；有多个活动交接或无法判断时列出候选并询问用户。
- 由 `/recap` 生成，登记到 `.memory/index.md` 的「会话交接（handoffs/）」活动表（被取代/`done`/`abandoned` 的行从活动表移除，文件保留；归档按 `archive/README.md` 用户确认后移入 `archive/handoffs/` 并登记 `archive/INDEX.md`），并更新 `state/current.md` 的「当前焦点」。

内容要求：**自包含、可被下一次会话直接 `@` 阅读，建议不超过 150 行**，包含：

1. 标题、日期、分支/HEAD、未提交状态
2. 目标：用户要什么、范围与非目标
3. 当前状态：已完成/进行中/未开始，附证据（文件、commit、测试结果）
4. 已做决策与影响：链接到 `.memory/decisions/` 与相关项目文档
5. 改动文件与未提交内容
6. 验证情况：运行过的命令和结果（含会话检查的 `PASS`/`FAIL`/`SKIP` 汇总、`SKIP` 原因与未处理 `FAIL`，未处理 `FAIL` 同步列入未决问题/风险）；未运行的注明原因；HEAD 变化后标「需复验」
7. 关联事故/未决问题（如有）：链接到 `.memory/incidents/` 与 `state/open-issues.md`
8. 未决问题/风险/需要用户确认的点
9. 下一步：按优先级排序的具体动作
10. 重载清单：新会话最少要读的文件/文档
11. 踩坑与不要再尝试的方案（如果有）
12. 排障证据（如涉及排障/复现）：复现命令、退出码、关键报错切片（≤20 行脱敏）或原始日志路径、当前假设、已排除方案与依据

质量底线：只写事实，不确定的标「待验证」；不写密钥、token、私钥、凭据、大段日志或完整代码；可保留脱敏的最小证据切片与原始日志路径。

## 7. 文档与事实来源（防止 agent 跑偏）

agent 在修改代码前应按项目约定的权威顺序确认事实。通用建议顺序（**项目适配时请在 `AGENTS.md`「文档导航与权威顺序」中补全本项目的具体文档**）：

1. 项目权威规格、接口文档或 schema：结构、行为规则、安全与兼容性边界
2. `AGENTS.md`：操作约束、硬性边界、项目地图、唯一维护的项目不变量清单；若已按需拆分，根 `AGENTS.md` 的按需加载索引指向的切片与根同权威（命中条件时须读取切片，不得仅凭摘要推断）
3. `.memory/state/verify.md`：检查提示与链接（不重复维护不变量全文）
4. 设计依据与历史背景文档

优先级分两类：

- **行为事实**（代码实际怎么工作、接口/格式规则）：以现行代码、测试与项目权威规格为准；历史设计文档冲突时以当前规格和代码/测试为准；`.memory/` 是开发过程记忆，不能覆盖项目规格。
- **操作约束**（agent 能/不能做什么）：以 `AGENTS.md`（及按需索引指向的切片/同名存根）与项目明确约定为准；`.memory/state/verify.md` 只是速查与检查命令，冲突时以 `AGENTS.md` 与权威文档/测试为准。
- **记忆信任层级**：按 `.memory/README.md`「信任层级」处理——`AGENTS.md` 人工确认的不变量为操作权威（索引指向的切片同权威、按需加载）；`decisions/`、`rules.md` 在 scope/evidence 仍匹配时范围内可信；`devlog/`、`incidents/` 是证据记录；`state/current.md`、`handoffs/`、`open-issues.md` 是低信任工作快照（用 git/代码/测试核对）；`index.md` 仅导航。记忆冲突不按新旧决定，先比较范围/证据/例外，未验证矛盾报告并询问。

## 8. 人类开发者的配合与审查要点

AI 负责执行与整理，人类负责目标、取舍、验收、**选择记忆写入权限等级**并显式触发/审查记忆。建议：

- **任务下达**：给清目标、范围/非目标、验收标准、相关文件/文档；安全、兼容性敏感改动要求 agent 先给计划或先读权威文档，再动手；需要跨会话时给任务一个简短 `task` slug（如 `fix-edge-validation`）。
- **权限等级**：适配时先查看 `AGENTS.md`「记忆写入权限」，按自己能否持续亲手维护选择 L0–L3（默认 L2）；在 L2/L3 下 agent 会在触发点自动写允许范围内的记忆并汇报，你仍可随时在会话中要求暂停/纠正；`decisions/`、`incidents/` 与 `rules.md` 的正式条目在 L2 下仍会请求确认或等待显式命令，未确认候选写入 `state/pending.md`，请定期查看并确认/丢弃。
- **开发中**：看到 agent 做出难以逆转的选择、发现文档漂移、遇到值得记住的坑/可复用规则/死路，可运行 `/remember`；长任务中途、破坏性/长耗时命令前、连续几条命令无进展时可运行 `/checkpoint`。修改文件前让 agent 先查相关规则/决策/事故（按路径检索）；发现过时规则用 `invalidated`/`superseded` 标记并保留历史，不要直接删除。
- **上下文管理**：关注 TUI 的上下文用量；L0/L1 下在约 70%–80% 时主动触发 `/recap`，L2/L3 下 agent 也会在触发点自动固化交接，仍在 `/recap` 后花一分钟检查交接文档是否准确、是否有「待验证」或「需复验」项未处理。默认先 `/commit` 代码，再固化交接，最后 `/commit` 记忆。
- **恢复确认**：`/resume` 只读汇报后，确认交接与当前 git/事故/环境一致再让 agent 执行下一步；发现分叉或旧验证过期时先处理差异。
- **审查重点**：
  - 是否触碰 `AGENTS.md` 中记录的不变量（`.memory/state/verify.md` 是检查提示与命令，不是权威源）；
  - 是否同步更新权威文档、测试与相关入口；
  - 是否验证通过（以项目约定的测试/lint/构建命令为准）；
  - 会话启动/收尾/切换任务/提交前是否按 `AGENTS.md`「会话启动/收尾检查」默认运行项目本地化 `session-check` 脚本；提交前是否在 `git add` 暂存后运行并确认暂存区 Betterleaks `PASS`、门禁 `FAIL` 停止、脚本未覆盖或 `SKIP` 的必需检查已补跑；`SKIP` 是否说明原因、`FAIL` 是否处理或在汇报中明确，且脚本保持只读（不提交/不推送/不自动修复）；
  - 提交前若已安装 `betterleaks`，是否按第 10.4 节先做泄露扫描并正确处理命中（真实凭据停止处理；可接受字串由用户确认后最小范围放行，不自行忽略）；
  - `.memory/` 是否误写秘密、把猜测写成结论、写入无关紧要的细节或未标注的 `[inferred]`/`[suggested]`；
  - `rules.md`/`decisions/` 的范围、证据、最后验证时间是否仍匹配，失效条目是否保留历史；
  - 提交时把代码、文档与本次记忆变更一起提交，并遵循 `AGENTS.md` 中已声明的提交规范（运行期不重新探测历史）。
- **应急**：如果上下文已经非常高而来不及 `/recap`，先触发 `/checkpoint` 保存当前焦点（L2/L3 下 agent 也可自动执行）；或新建会话让 agent 直接读当前 `git status`、`git diff`、`state/current.md` 和最近改动重建现场后再补记；也可用手动 compaction（`opencode api post /api/session/<session_id>/compact --data '{}'`）腾出空间，但压缩后仍应尽快固化到仓库。

## 9. 常见问题与维护

- **`/` 列表里看不到命令**：确认文件在 `.opencode/commands/*.md` 且 frontmatter 合法；执行 `/reload`；项目命令优先级高于全局同名命令。
- **搜不到 `.memory/` 或 `.opencode/`**：它们是隐藏目录，`rg` 默认跳过，且 `.gitignore`/`.git/info/exclude` 仍可能过滤结果；使用 `rg --hidden --no-ignore -n "关键字" .memory`、显式路径或 `Get-ChildItem -Force`，详见第 10.5 节。
- **泄露扫描命中可接受字串怎么办**：按第 10.4 节处理；先由用户确认，再用最小范围放行（单行 `betterleaks:allow`，多处或无法改行时写 `.betterleaksignore` 精确值指纹并显式传 `--ignore-file`），不要打印秘密值或自行添加忽略。
- **为什么/何时运行会话检查脚本**：项目已本地化 `scripts/session-check.ps1` 时，在会话启动读取后、收尾/切换任务/`/recap` 前与提交前默认运行（见 `AGENTS.md`「会话启动/收尾检查」与 5.4 节）；局部快速迭代可跑针对性单条命令或 `-Skip*` 子集，最终收尾统一核对；同一 `HEAD`/工作区/暂存区未变可复用刚跑结果，改动后重跑；`SKIP` 说明原因，`FAIL` 处理或明确报告（提交门禁 `FAIL` 停止）。
- **`/resume` 找不到或不确定交接文档**：确认路径相对于仓库根，或直接给 `task` slug；无参数时仅在能明确判定唯一最新 `status: active` 交接时使用，否则它会列出候选询问你；`README.md`/`TEMPLATE.md` 与 `status: superseded` 会被忽略。
- **交接文档过期**：`/resume` 会核对 git 现状并指出差异（区分后续正常提交与真实分叉/未提交改动）；HEAD 或依赖变化时把旧验证标「需复验」。若下一步已变化，先由用户触发更新记忆再继续。
- **记忆库变乱/重复/链接失效**：运行 `/memory-audit`；也可用 `markdownlint-cli2`、`lychee` 做本地检查（见第 10 节）；涉及删除或归档由人确认。
- **`AGENTS.md` 过长/按需拆分**：运行 `/agents-md-slice [<AGENTS.md 绝对路径>]`（先方案确认，默认无损拆分到目标相邻 `doc/agents/`；重跑默认 no-op，不自动覆盖/合并切片；详见前面「AGENTS.md 按需无损拆分」）。`/memory-audit` 只对预算/索引/断链给出提示，不自动改 `AGENTS.md` 或切片。
- **模板安装/升级后通用防御措辞过多**：运行 `/template-localization [<目标层级根目录绝对路径>]`（默认只具体化、删除/折叠逐项确认；维护 `.memory/state/verify.md` 可选本地化基线；红线与安全门禁不可动；详见前面「模板本地化」）。`/memory-audit` 只对比基线给出 `INFO` 漂移提示。
- **想调整工作流**：直接编辑 `.opencode/commands/*.md`（Markdown body 即提示模板，支持 `$ARGUMENTS`）与 `.memory/README.md`；OpenCode 自动热加载，无需重启。修改命令模板或记忆约定后同步更新本文与 `.memory/index.md`。
- **项目有两个 OpenCode 配置**：`.opencode/opencode.json(c)` 优先级高于根目录 `opencode.json(c)`；如果自己的 `compaction.auto`/`permissions` 没生效，检查是否存在更高优先级的配置文件。
- **写入权限等级如何调整**：直接编辑 `AGENTS.md`「记忆写入权限」的当前等级（`L0`–`L3`，默认 `L2`），并确认与 `.memory/README.md`「写入权限等级」定义一致；建议由用户亲自修改，不要默认提高 AI 主动权。
- **如何记录/查询可复用规则与死路**：用 `/remember` 更新 `.memory/rules.md`（先过写入决策门与复发门槛；顶部索引 ≤50 行含状态/最后验证，详情含范围/证据标签/最后验证/cues，可选 error_signature/reopen_when/env_snapshot）；冷启动只读顶部索引，按症状/路径用 `rg --hidden --no-ignore -n "<症状或路径/error_signature>" .memory/rules.md` 查详情；失效条目保留历史，不删除。
- **待确认草稿（pending）如何使用**：L2/L3 自动捕获的未确认候选在 `state/pending.md`（`<type>` + `proposal_status: pending` + 独立 `evidence_source`；不是事实）；用 `/remember` 或 `/recap` 确认后提升到正式文件，保留原 `evidence_source` 并标 `[x] 已提升 → <路径>（确认人/日期）` 留痕（不直接抹掉）；`/memory-audit` 检查过期/重复/积压与归档到 `archive/pending/`，预算 ≤60 行。
- **归档（Cold）如何操作**：`/memory-audit` 提出归档候选，用户明确确认后按 `.memory/archive/README.md` 将冷记录移入 `.memory/archive/`（保留分类/路径结构）并登记 `archive/INDEX.md`、更新活动索引与 `superseded` 链；原文不删除，仍可用 `rg --hidden --no-ignore -n "关键字" .memory/archive` 检索；冷启动不读 archive。
- **如何做继任演练**：执行 `/memory-audit succession`（或 `继任演练`），按 7 问、限时、文件映射输出 PASS/PARTIAL/FAIL、加载量、耗时与缺口，不直接修改文件。
- **如何判断/升级记忆系统版本**：读取 `.memory/VERSION` 的 `memory_schema`（当前支持 1.x）与 `template_release`；升级前对照 `docs/upgrading-memory-system.md` 与上游发布说明手动合并并保留历史记忆，`/memory-audit` 会检查版本标记与关键结构；不自动迁移或重写历史。
- **记忆之间或与代码冲突怎么办**：不要按新旧直接采信；按 `.memory/README.md`「冲突处理」比较范围/证据/例外，未验证矛盾报告并询问，确认后更新权威文件并保留 `supersedes`/`superseded-by`。
- **手动 compaction 与 `.memory/` 的区别**：手动 compaction 只改变当前会话消息，不生成仓库文件；`/recap` 才是跨会话、可审查的持久化。

## 10. 工具链与环境恢复

换机器、重装系统或切换到其他开发环境时，按本节恢复 AI 开发工作流。**最小闭环（核心）**只需要 OpenCode（`opencode` 或 `opencode-cli`）、Git、ripgrep，以及仓库内的 `opencode.json(c)`（或 `.opencode/opencode.json(c)`）、`.opencode/commands/`、`.memory/`、`AGENTS.md`；其余工具分为质量检查（Node/npm、`markdownlint-cli2`、`lychee`）、安全增强（可选推荐：`betterleaks`）与可选推荐（`yq`、`glow`、`delta`、`fzf`），缺失不影响核心闭环。项目额外构建工具以 `AGENTS.md` 与 `ENVIRONMENT_CHECKLIST.md` 中的项目占位填写内容为准。

### 10.1 仓库内必须携带的配置

- `opencode.json`（或 `opencode.jsonc` / `.opencode/opencode.json(c)`）：项目级 OpenCode 配置，设置 `compaction.auto = false`（禁用自动压缩）与 `permissions` 拒绝 `git push *`；`.opencode/` 下配置优先级更高。
- `.opencode/commands/*.md`：核心 6 个命令（5 个手动记忆命令 + `/commit`）加可选 `/agents-md-slice`、`/template-localization`（新模板默认含 8 个模板命令；老项目/裁剪项目可保留核心 6 个并将可选命令视为可选）；项目级自动发现、热加载。
- `.memory/`：记忆全部内容（必须随代码提交，不能 `.gitignore`），含 `VERSION`（`memory_schema`/`template_release`）、`rules.md`、`state/pending.md`、`decisions/TEMPLATE.md`、`devlog/TEMPLATE.md`、`handoffs/{README,TEMPLATE}.md`、`incidents/{README,TEMPLATE}.md`、`archive/{README,INDEX}.md`。
- `AGENTS.md`：agent 约定、记忆写入权限等级（默认 L2）、隐藏目录提醒与项目不变量（唯一维护点）。
- `docs/ai-development-workflow.md`：本指南。
- `ENVIRONMENT_CHECKLIST.md`：环境只读检查清单。
- `.betterleaksignore`：Betterleaks 精确值指纹忽略列表（模板基线仅含注释）；只登记经用户确认的可接受字串，扫描时显式传 `--ignore-file .betterleaksignore`，处理流程见 10.4 节。
- `scripts/session-check.ps1`：默认建议使用的项目本地化会话启动/收尾参考脚本（默认 PowerShell 7+，非核心必需依赖；无脚本时以 `state/verify.md` 最小命令兜底；可按项目环境改写/拆分或换成其他 shell，见 5.4 节）。

### 10.2 核心运行时与通用工具

| 工具 | 分级 | 用途 / 恢复要点 |
|---|---|---|
| OpenCode Desktop / CLI | 核心必需（二选一） | 需要 V2；确认 `opencode --version` 或 `opencode-cli --version` 可运行；如需统一命令名可自行创建 shim；确保项目命令出现在 TUI 的 `/` 列表 |
| Git | 核心必需 | 版本历史、`/recap` 核对分支/HEAD、提交 `.memory` |
| 终端 | 核心必需 | Windows 推荐 PowerShell 7+；Unix 用 bash/zsh 等；示例命令按当前 shell 调整 |
| ripgrep (`rg`) | 核心必需 | 检索代码与记忆；`.memory` 是隐藏目录，推荐 `rg --hidden --no-ignore -n "关键字" .memory` 或显式路径 |
| Node.js / 包管理器 | 质量工具（缺失 INFO） | 安装/运行 `markdownlint-cli2` 等 npm 工具；确保非交互 shell 也能看到全局工具 |
| 项目开发工具 | 由项目适配时补充 | 在 `AGENTS.md`「环境与常用命令」与 `ENVIRONMENT_CHECKLIST.md` 中填写项目占位注释 |

说明：质量工具、安全增强与可选推荐工具的分级见 [`ENVIRONMENT_CHECKLIST.md`](../ENVIRONMENT_CHECKLIST.md)「工具链版本参考」。若使用 Node 版本管理器，请确保非交互 shell（如 OpenCode 执行命令的环境）能解析 `node`/`npm`/`markdownlint-cli2`；修改 PATH 后需重启终端或 OpenCode 服务。`~/.config/opencode/opencode.json`（全局 provider、模型、agent、MCP、插件等）是机器/个人专属配置，不随仓库走，需要在新环境单独重建；项目级工作流只依赖仓库内文件与全局 OpenCode 安装。

### 10.3 记忆工作流辅助工具

| 工具 | 用途与示例 |
|---|---|
| `markdownlint-cli2` | 校验 Markdown 结构与格式；安装后先对改动文件运行 `markdownlint-cli2 docs/ai-development-workflow.md` 确认退出码 |
| `lychee` | 检查文档/记忆中的链接；本地离线检查示例：`lychee --offline --no-progress docs/ai-development-workflow.md` |
| `betterleaks` | 可选安全增强：扫描记忆/命令/暂存区中的泄露并配合处理可接受字串；用法、退出码与误报处理见 10.4 节 |
| `yq` | 处理 YAML；可提取 `.opencode/commands/*.md` 的 `---` frontmatter 后用 `yq eval` 校验（JSON 用 `jq`） |
| `glow` | 人类阅读 Markdown：`glow .memory/state/current.md`、`glow .memory/README.md` |
| `delta` | 更清晰的 `git diff`：`git config --global core.pager delta`（可选 `git config --global interactive.diffFilter "delta --color-only"`） |
| `fzf` | 人工模糊选择 handoff：`Get-ChildItem -Recurse -Force .memory/handoffs/*.md \| Select-Object -ExpandProperty FullName \| fzf` |
| `prettier` | 可选：格式化 Markdown/JSON |

说明：

- 上表中 `markdownlint-cli2`、`lychee` 为质量工具（缺失记 INFO），`betterleaks` 为安全增强（可选推荐；缺失记 INFO，已安装但扫描失败或命中按 10.4 节处理），`yq`/`glow`/`delta`/`fzf`/`prettier` 为可选推荐；均可按需安装，不阻塞核心闭环。
- 仓库应提交 `.markdownlint-cli2.jsonc`（markdownlint-cli2 自动发现 `.jsonc`/`.yaml`；不自动发现 `.markdownlint-cli2.json`，后者需 `--config` 才能加载）。配置包含 `**/*.md`、`.memory/**/*.md`、`.opencode/commands/*.md` 等 globs，`ignores` 预置 `node_modules/**`、`dist/**`、`build/**`、`.venv/**`、`coverage/**` 等待裁剪项。
- `lychee` 尚无仓库配置文件，按需用 `lychee --offline --no-progress <文件>` 检查本地链接；**链接检查主命令应显式包含活动记忆文件**（`.memory/` 是隐藏目录，不能假设 `lychee .` 会遍历到它，示例：`lychee --offline --no-progress docs/ai-development-workflow.md .memory/README.md .memory/index.md AGENTS.md`）。归档原文保留原样，移动到 `archive/` 后其中的相对链接可能失效：**不要为修链接改写归档原文**，全仓库附加扫描可排除 `archive/`（`--exclude-path '.memory/archive' .`，按 lychee 版本确认参数）作为预期例外，检索使用 `archive/INDEX.md` 与 `rg`。
- `betterleaks`：仓库应提交 `.betterleaksignore`（精确值指纹忽略列表；基线仅含注释，扫描时必须显式传 `--ignore-file .betterleaksignore`，若项目尚未创建该文件则省略该参数）。模板不预置 `.betterleaks.toml`；项目确需路径/模式级过滤时按 10.4 节自维护并显式传 `--config`。

### 10.4 泄露扫描与可接受字串处理（Betterleaks）

泄露扫描是 AI 开发工作流的**可选安全增强**，不是核心闭环依赖：未安装 `betterleaks` 时跳过并在环境检查记 `INFO`，`/memory-audit` 仍可用 `rg` 正则兜底。模板以 **Betterleaks v2+** 为工具基线；默认扫描只做本地检测，发现结果默认打印明文，`-v`/`--validate` 与 `-a`/`--analyze` 会联系 provider（可能发送检测到的凭据），**禁止在常规扫描中使用**；版本查询用 `-V`（输出为裸 SemVer，如 `2.0.3`，没有命令名前缀，自动化按裸 SemVer 解析主版本 ≥ 2）。所有扫描命令必须带 `--redact --no-banner --validate=false --analyze=false`，强制脱敏并防止环境变量意外开启校验/分析；自动化或希望静默输出时再加 `--log-level warn`（仅抑制 `INF` 级别的 `starting scan`/`scanned` 日志，保留 `WRN`/`ERROR`，退出码语义不变；需要查看扫描日志时去掉该参数）。

**时机与顺序**：在验证/提交门禁中放在 `markdownlint-cli2` 等质量检查**之前**，先暴露安全问题并 fail-fast；环境检查清单则作为独立检查项报告，不因该项失败跳过其他检查。记忆写入的硬边界仍是 `AGENTS.md` 的首道防线，泄露扫描用于写入后、提交前兜底。

- 记忆/命令目录（写入记忆后、验证或环境检查）：

  ```powershell
  betterleaks fs .memory .opencode/commands --redact --no-banner --log-level warn --validate=false --analyze=false --ignore-file .betterleaksignore
  ```

  - 若项目尚未创建 `.betterleaksignore`，省略 `--ignore-file`；若项目需路径/模式级过滤，使用项目自维护的 `.betterleaks.toml` 并显式加 `--config .betterleaks.toml`（模板不预置该配置）；需要查看 `INF` 扫描日志时去掉 `--log-level warn`。
  - **不要直接扫描当前目录 `fs .`**：Betterleaks `fs` 默认会把 `.git` 也扫入；全仓库扫描需在项目配置的 `prefilter` 中排除 `.git` 后显式传入 `--config`。
- 暂存区（`/commit` 前可选门禁，PowerShell 可直接运行）：

  ```powershell
  git diff --cached --no-ext-diff --no-textconv --no-color --src-prefix=a/ --dst-prefix=b/ |
    betterleaks stdin --git-diff --redact --no-banner --log-level warn --validate=false --analyze=false --ignore-file .betterleaksignore
  ```

  - Bash hook 需 `set -o pipefail`；PowerShell 用直接管道并避免给 git diff 加 `2>&1` 或先保存/捕获再重放，同时先确认 `git diff --cached --quiet` 等前置成功，避免上游失败被当成空 diff 通过。
  - 该命令只扫描当前暂存改动；`betterleaks git` 历史扫描仅在用户明确要求时使用，不纳入常规记忆流程。
- 退出码：`0` 无发现；`1` 有发现（停止后续校验/提交）；`2` 参数、配置、忽略文件或扫描错误/不完整（按工具错误报告，不能当作通过）。

**发现命中时（AI 行为）**：先停止，再只报告文件路径、行号、规则 ID（如 `github-pat`）与退出码；**绝不打印、复述或写入完整匹配行/疑似秘密值**。然后提示用户按以下两类处理：

1. **疑似真实凭据**：不要继续提交或写入 `.memory/`；建议用户立即轮换/撤销并在工作区清除。若已进入 git 历史，由用户确认走受控清理流程，不自动改写历史。
2. **可接受字串（误报：测试夹具、文档示例、占位符等）**：由用户确认是否属于可接受内容。**AI 不得自行判定可接受，也不得自动添加忽略标记、写入 `.betterleaksignore` 或修改扫描配置。** 用户确认后按最小范围原则处理：
   - **单行/单处**：在该命中行追加 `betterleaks:allow` 标记（写在对应语言的注释里；Betterleaks 仅做区分大小写的行内字面量匹配，不解析注释语法），只抑制该行。
   - **同一可接受值多处出现或无法加行内标记**：生成精确值指纹并写入 `.betterleaksignore`（每行一个 SHA-256，可加 `#` 原因注释，禁止写入原值）：优先运行 `betterleaks fingerprint` 交互输入（不回显；不要把秘密放在命令行参数里），或从带 `--redact` 的 JSON 报告复制 `match.fingerprint`；随后扫描命令必须显式带 `--ignore-file .betterleaksignore`（v2 不自动加载配置或忽略文件，文件缺失/不可读会报错）。该指纹会忽略此精确值在所有位置的出现，属于受审核的放行例外（变更应像白名单一样审查；弱值可能被离线猜测，必要时启用 HMAC 指纹模式）。PowerShell 管道可能附加换行或改变字节，拿不准时不要用管道生成，改用交互式 `fingerprint` 或从脱敏 JSON 报告复制。
   - **路径/模式级批量可接受（最后手段）**：仅在无法用行内标记或精确值指纹解决时，在项目自维护的 `.betterleaks.toml` 中用 `[extend] useDefault = true` 加尽量窄的 `prefilter`/`filter`，扫描时显式 `--config .betterleaks.toml`；禁止宽泛排除 `.memory/` 或整个目录。

**记录与复核**：不要在任何文件或记忆中保存被放行的秘密原值；必要时只记录脱敏原因、抑制位置与确认人（如 `.betterleaksignore` 注释或项目决策/devlog）。`.memory/` 中确因用户确认而存在的可接受字串示例，优先改成明显占位符或加行内标记。放行后重新运行扫描，确认退出码 `0`。

### 10.5 隐藏目录与记忆检索

`.memory/` 与 `.opencode/` 以 `.` 开头，属于隐藏目录，容易在检索时被静默忽略：

- shell 中 `rg pattern` **不会**搜索隐藏目录；要搜记忆推荐使用 `rg --hidden --no-ignore -n "关键字" .memory`（`--hidden` 包含隐藏文件，`--no-ignore` 绕过 `.gitignore`/`.git/info/exclude` 等忽略规则），或把 `.memory` 作为显式路径参数传给 `rg`。
- PowerShell 列出隐藏目录内容需要 `Get-ChildItem -Force .memory`；普通 `dir`/`ls` 可能看不到；日期分片后列出全部交接用 `Get-ChildItem -Recurse -Force .memory\handoffs`。
- agent 的内置 `glob`/列表工具若默认不返回隐藏路径，需开启隐藏文件选项；内置 `grep`/`read` 直接传 `.memory/...` 路径即可。
- 不要因为普通搜索或默认列目录没有结果，就判定记忆文件、决策或命令不存在；先检查是否被隐藏目录或 `.gitignore` 过滤规则跳过。

常用检索/预览：

```powershell
rg --hidden --no-ignore -n "关键字" .memory
rg --hidden --no-ignore -n '^title:' .memory\devlog
rg --hidden --no-ignore -n '^status: (investigating|mitigated)' .memory\incidents
rg --hidden --no-ignore -n '^### R-|\*\*状态\*\*|\*\*最后验证\*\*' .memory\rules.md
rg --hidden --no-ignore -n "<文件或目录路径>" .memory
rg --hidden --no-ignore -n '^cues:' .memory
rg --hidden --no-ignore -n "关键字" .memory\archive
Get-ChildItem -Recurse -Force .memory\handoffs
glow .memory\state\current.md
Get-Content -Raw -Encoding UTF8 .memory\index.md
```

### 10.6 新环境恢复步骤与验收

1. 安装 OpenCode Desktop/CLI，确保 `opencode-cli`（或 `opencode`）在 PATH 中：`opencode-cli --version`。
2. 克隆仓库，确认 `opencode.json(c)`（或 `.opencode/opencode.json(c)`）、`.opencode/commands/*.md`、`.memory/`、`AGENTS.md`、`docs/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md`、`.betterleaksignore`、`scripts/session-check.ps1`（默认建议参考脚本，按项目本地化）均存在。
3. 安装核心工具 Git、ripgrep；按需安装质量工具（Node/npm、`markdownlint-cli2`、`lychee`）、安全增强（可选推荐：`betterleaks`）与 10.3 节可选工具；修改 PATH 后重开终端，并重启 OpenCode 服务/应用使其重新继承环境变量。
4. 运行验证命令（按实际安装的命令名替换；核心项失败需修复，质量/安全/可选工具缺失可跳过）：

   ```text
   opencode-cli --version   或  opencode --version
   git --version
   rg --version
   markdownlint-cli2 --help   （若已安装）
   lychee --version           （若已安装）
   betterleaks -V             （若已安装；输出裸 SemVer 如 2.0.3，主版本 ≥ 2）
   ```

5. 打开 OpenCode，检查项目配置已加载（自动 compaction 关闭、项目 permissions 拒绝 `git push`），`/` 列表包含核心 `recap`、`resume`、`remember`、`checkpoint`、`memory-audit`、`commit`（新模板另含可选 `agents-md-slice`、`template-localization`）；必要时在 TUI 执行 `/reload`。
6. 把根目录 [`ENVIRONMENT_CHECKLIST.md`](../ENVIRONMENT_CHECKLIST.md) 交给 agent 做只读验收；全部核心必需项 `PASS` 后再试运行 `/memory-audit` 或 `/checkpoint 环境恢复验证`，确认能够读写 `.memory/` 且未把秘密写入仓库（若已安装 `betterleaks`，可按第 10.4 节先扫描 `.memory .opencode/commands`；项目已本地化脚本时默认运行 `pwsh -NoProfile -File scripts/session-check.ps1` 汇总检查，见 5.4 节）；可选运行 `/memory-audit succession` 做一次继任演练检查可继承性。

## 11. 相关文件

- [`AGENTS.md`](../AGENTS.md)：agent 项目指南、命令入口与项目不变量
- [`.memory/README.md`](../.memory/README.md)：记忆目录约定、写入权限等级（默认 L2）、写入决策门、读取预算、信任层级、任务模型、禁用自动压缩的原因
- [`.memory/rules.md`](../.memory/rules.md)：经验规则与死路（顶部索引冷启动读取）
- [`.memory/index.md`](../.memory/index.md)：当前状态入口与决策 / 活动交接导航
- [`.memory/decisions/TEMPLATE.md`](../.memory/decisions/TEMPLATE.md)、[`.memory/devlog/TEMPLATE.md`](../.memory/devlog/TEMPLATE.md)、[`.memory/handoffs/TEMPLATE.md`](../.memory/handoffs/TEMPLATE.md)、[`.memory/incidents/TEMPLATE.md`](../.memory/incidents/TEMPLATE.md)：记忆条目模板
- [`.memory/handoffs/README.md`](../.memory/handoffs/README.md)：交接与任务模型规范
- [`.memory/incidents/README.md`](../.memory/incidents/README.md)：事故记录边界与维护约定
- [`.memory/archive/README.md`](../.memory/archive/README.md) 与 [`.memory/archive/INDEX.md`](../.memory/archive/INDEX.md)：Cold 归档约定与归档索引
- [`.memory/state/current.md`](../.memory/state/current.md)、[`.memory/state/verify.md`](../.memory/state/verify.md) 与 [`.memory/state/pending.md`](../.memory/state/pending.md)：项目级当前焦点、修改前检查清单与待确认草稿
- [`docs/memory-audit-snippets.md`](memory-audit-snippets.md)：可选只读机械审计片段（不替代 `/memory-audit` 语义审查）
- [`ENVIRONMENT_CHECKLIST.md`](../ENVIRONMENT_CHECKLIST.md)：只读环境检查清单
- [`scripts/session-check.ps1`](../scripts/session-check.ps1)：默认建议使用的项目本地化会话启动/收尾参考脚本（PowerShell 7+，非核心必需依赖；见 5.4 节）
