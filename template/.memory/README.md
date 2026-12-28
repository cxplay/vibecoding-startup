# `.memory` — Agent 记忆（手动优先，可配置写入权限）

本目录记录项目开发过程中的**决策、坑、状态与事故记录**，供人阅读，也供 OpenCode 等 agent 在会话开始时读取。设计目标是**可审查、可版本管理、由用户选择写入权限边界**的记忆管理，替代不可控的会话自动压缩。操作指南见 [`doc/ai-development-workflow.md`](../doc/ai-development-workflow.md)。

> **设计要点（本记忆系统自包含，无需额外阅读）**：默认不写，写入前过写入决策门并标注来源标签且不得洗白；同一结论只保留一个权威落点；历史不静默删除，失效/取代用状态记录并保留追溯；冷热分层按有效性与引用关系而非日期；冲突按证据优先序（现行代码/测试/权威规格 > `[observed]` > `[stated]` > `[inferred]` > `[suggested]`/pending）裁决并必要时询问；合规/安全需要的受控脱敏或擦除须审核并记录。完整设计哲学可参考上游记忆系统设计仓库（仅供维护者了解背景，不构成运行依赖）。

## 规则权威落点

| 规则主题 | 权威落点 | 其他位置 |
|---|---|---|
| 写入权限 L0–L3、写入决策门、来源标签、预算、归档约定 | 本文件（`.memory/README.md`） | `AGENTS.md` 保留当前等级与摘要并指向本文件；工作流文档只做摘要引用 |
| 提交规范、原子拆分、提交信息格式 | `AGENTS.md`「提交规范（`/commit`）」（已按需拆分时按根索引/同名存根读取对应切片，切片与根同权威） | `.opencode/commands/commit.md` 只保留触发句；工作流文档示例引用 |
| 会话启动/收尾检查默认触发与结果处理 | `AGENTS.md`「会话启动/收尾检查」（已按需拆分时按根索引/同名存根读取对应切片） | 工作流 5.4 节说明脚本契约与适配建议 |
| 当前离线环境工具链/命令名 | `AGENTS.md` / `ENVIRONMENT_CHECKLIST.md` | 工作流文档按需说明，不重复维护完整规则 |
| 操作流程与命令示例 | `doc/ai-development-workflow.md` | 不复制完整规则，引用上述权威文件 |

> 适配提示：标有项目占位注释（HTML 注释）的内容需在项目适配时由 agent 分析仓库后补全（见 `AGENTS.md` 与 `doc/ai-development-workflow.md`）。本项目在 `opencode.json`（或 `opencode.jsonc` / `.opencode/opencode.json(c)`，后者优先级更高）中设置了 `"compaction": {"auto": false}` 禁用 OpenCode 自动压缩，并由 `permissions` 拒绝 `git push`。上下文接近上限时应固化记忆后新开会话；手动 compaction 仅作应急，不推荐作为常态。

## 写入权限等级（L0–L3）

当前项目的等级写在 `AGENTS.md`「记忆写入权限」中（**默认 L2**，请在适配/初始化时由用户亲自选择并修改）。等级完整定义以本表为准，`AGENTS.md` 记录当前等级与速查；所有命令与 agent 行为按所选等级执行。

| 等级 | AI 主动性 | AI 可写范围 / 动作 |
|---|---|---|
| **L0 严格手动** | 只提醒/建议，不写 | 无；只有用户显式执行 `/remember`、`/checkpoint`、`/recap` 才写 |
| **L1 确认后写入** | 在触发点提议「目标文件 + 拟写摘要」，用户以自然语言确认（如「写入」「保存」）后写入，无需 slash 命令；未确认不写 | 确认后的全部记忆类型均按写入路由执行 |
| **L2 低风险自动（默认）** | 在触发点自动写入常规、可验证记忆，并把未确认高价值候选写入待确认草稿队列并汇报 | `state/current.md`、`state/open-issues.md`、`state/pending.md`（草稿）、有已验证结论的 `devlog/`、`handoffs/`（等效 `/recap`）；`decisions/`、`incidents/`、`rules.md` 的正式条目仍需用户确认或显式命令 |
| **L3 全面主动** | 在触发点自动按写入路由写入全部记忆类型并汇报 | 全部：`devlog/`、`decisions/`、`handoffs/`、`incidents/`、`rules.md`、`state/open-issues.md`、`state/current.md`、`state/pending.md` |

**优先级**：用户当前会话中的明确指令/禁止 > 本项目写入等级 > AI 默认行为。用户显式执行 `/remember`、`/checkpoint`、`/recap` 在任何等级下始终有效；用户说「本次不要写」等即临时降级。`/agents-md-slice`、`/template-localization` 的方案确认写入须逐项列明拟改 `.memory/` 文件并获用户明确确认（任何等级修改非自动白名单 `.memory/` 文件须确认；L0/L1 下所有 `.memory/` 文件逐项确认）；不改变用户所选等级。

**所有等级的硬边界**：

- 不自动 `git commit`/`git push`（提交仍需用户 `/commit`）；不删除或改写历史记忆（合规/安全需要的受控脱敏或擦除须经明确审核并记录原因）；不新建未达到标准的事故；归档/移动文件须经用户确认。
- 不写密钥、token、私钥、真实凭据、带查询参数的敏感 URL、大段日志或完整代码；不记录与项目无关的个人特质、人格或价值观评价；仓库内记忆默认视为与仓库同等可见（公开仓库即公开），敏感信息应使用私有仓库/访问控制或分离存储，写入前先做隐私审阅。
- 只记录有长期价值的结论、决策、验证证据、可复用规则/踩坑或事故案件；**默认不写**推测、过程性防御分析、每步流水账、无关细节；不确定标「待验证」或先询问；无实质新增不写。
- **来源标签不得洗白**：由 `[inferred]`/`[suggested]` 推导的新记录不得写成 `[observed]`/`[stated]`；待确认草稿不得直接提升为权威；子代理不直接写 `.memory/`，由主代理在授权范围内汇总写入。
- 长输出先重定向到临时文件（如被 `.gitignore` 忽略的 `tmp/` 或系统临时目录）；写入时只保留脱敏、自包含的最小证据切片与原始日志路径（临时路径仅作辅助）；每次 AI 自动写入后，用一两句话汇报写入/草稿文件与结论，用户可要求纠正（通过新条目/状态标记，不抹历史）。

## 目录结构

日期类记忆统一使用 `YYYY/MM/YYYYMMDD-<slug>.md` 分片（本地日期，`slug` 为简短小写英文 kebab-case），避免单目录无限膨胀；各分类的 `TEMPLATE.md` 留在分类根目录。

```text
.memory/
├── README.md          本文件：写入权限、写入决策门、读取预算、目录约定、禁用自动压缩的原因
├── VERSION            记忆格式版本（memory_schema）与模板来源版本（template_release）
├── index.md           导航：当前状态入口 + 决策表 + 活动交接表（不是事实源）
├── rules.md           经验规则与死路（顶部索引冷启动读取，详情按需；失效条目不删除）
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
├── handoffs/          会话交接文档（由 `/recap` 或 L2/L3 等效流程生成；同一 (task, branch, worktree) 现场最新 active 交接即现场任务状态）
│   ├── README.md      交接文档规范与任务模型
│   ├── TEMPLATE.md    交接文档模板
│   └── YYYY/MM/YYYYMMDD-<slug>.md
├── archive/           Cold 归档：保存历史原文（不删除），经 archive/INDEX.md 发现
│   ├── README.md      归档条件与操作约定
│   └── INDEX.md       归档索引（冷启动不读）
└── state/             当前状态快照（会被覆写，始终反映最新现实）
    ├── current.md     项目现状 + 当前焦点指针（不复制任务细节）
    ├── verify.md      工作流检查清单 + AGENTS.md 不变量链接与检查命令
    ├── open-issues.md 未决问题与文档/脚本漂移
    └── pending.md     待确认记忆草稿（L2 自动捕获的候选；不等于事实）
```

> **版本标记**：`VERSION` 记录 `memory_schema`（记忆格式/兼容版本）与 `template_release`（模板来源版本）。`/memory-audit` 检查其存在与格式；升级记忆系统前先核对版本标记与上游发布说明，不自动迁移或重写历史记忆。

## OpenCode 手动命令

命令定义在 `.opencode/commands/*.md`（与 `opencode.json` 的 `commands` 同一注册表，项目级生效）。用户显式触发始终有效；在 L2/L3 下，agent 也可按 `AGENTS.md` 等级授权在触发点主动执行对应流程（无需用户输入 slash 命令）。`/resume` 始终只读汇报（不写记忆）。

| 命令 | 用途 |
|---|---|
| `/recap [主题或 task]` | 固化当前会话为 `handoffs/` 交接文档（收尾前默认运行项目本地化会话检查脚本并记录结果，见 `AGENTS.md`「会话启动/收尾检查」），同步任务状态、devlog/decisions/rules/open-issues/current/pending 与 index |
| `/resume [交接路径、task 或主题]` | 新会话开始：按冷启动顺序读取交接与状态、核对 git 并默认运行项目本地化会话检查脚本（若存在；`PASS`/`FAIL`/`SKIP` 按 `AGENTS.md`「会话启动/收尾检查」处理），排障运行态确认后**只汇报**；用户确认后再执行下一步 |
| `/remember [内容]` | 固化一条结论（决策/规则/进度/坑/未决问题/事故记录），或确认提升 `pending.md` 草稿 |
| `/checkpoint [备注]` | 轻量快照，只覆写 `state/current.md` 的「当前焦点」；不写 devlog/交接 |
| `/memory-audit` | 审计 `.memory/`：断链、索引漏项、过期/失效、重复、任务/生命周期、预算、泄密；支持可选的继任演练（Project Succession Drill） |
| `/commit [范围或备注]` | 按 `AGENTS.md` 已声明提交规范将当前相关改动拆分为原子提交（不 push；项目 `permissions` 也拒绝） |
| `/agents-md-slice` / `/template-localization`（可选，均先方案确认） | 前者将大型 `AGENTS.md` 低频详情无损切片到目标目录 `doc/agents/`（根自举 `docs/agents/`），保留常驻核心/逐字摘录存根与按需索引、重跑默认 no-op；后者在模板安装/升级对齐后按项目事实具体化路径/命令/工具并维护 `state/verify.md` 可选本地化基线（≤12 非空行，默认只具体化、删除/折叠逐项确认）。均不改历史/业务代码/安全红线/权限等级 |

> **隐藏目录提醒**：`.memory/` 与 `.opencode/` 以点开头，shell 里 `rg pattern` 默认跳过它们。推荐检索命令：`rg --hidden --no-ignore -n "关键字" .memory`（`--no-ignore` 同时绕过 `.gitignore`/`.git/info/exclude` 等忽略规则）。PowerShell 列目录用 `Get-ChildItem -Force`。不要因为普通搜索没结果就认为记忆不存在。详见 [`doc/ai-development-workflow.md`](../doc/ai-development-workflow.md) 第 10.5 节。

## 任务模型（单一方案）

- 所有任务使用唯一 `task: <slug>` 标识（简短小写英文 kebab-case，跨会话保持一致）；handoff、devlog、incident 的 frontmatter 都引用同一个 `task`。
- **每个 `(task, branch, worktree)` 现场最多只有一份 `status: active` 的 handoff，它就是该现场任务的当前状态**。同一现场再次 `/recap` 时，新 handoff 标 `active`，旧 handoff 改为 `status: superseded` + `superseded-by`（不删除）；不同 branch/worktree 可各有 active handoff，同一 task 多现场合并冲突由用户确认裁决。
- handoff 状态：`active`（当前）/ `superseded`（被新交接取代）/ `done`（任务完成）/ `abandoned`（放弃）；并行分支/worktree 用 `branch`/`worktree` 区分。
- 轻任务：一份简短 handoff 即可；重任务：同一 `task` 跨多次会话产生多份 handoff，只有同一现场最新一份 active，历史可追溯；并行任务：不同现场各自持有 active handoff。
- `/resume <task>` 直接选择该任务的 active handoff（多现场 active 时列出候选）；`index.md` 的活动交接表列出全部 active 任务/现场；`done`/`abandoned` 后从活动表移除（归档候选）。
- `state/current.md` 只保留「项目现状」和「当前焦点」指针（task、active handoff 路径、一句话摘要），不复制任务细节。

## 写入决策门（Writeback Gate）

写任何持久记忆前（无论用户触发、L2/L3 自动，还是人工编辑），先通过这道门槛：

1. **未来 agent 会因此改变什么行为？** 不能改变未来判断的内容不写。
2. **适用条件与范围是什么？** 写清何时适用、何时不适用；范围变化时保留仍有效的部分。
3. **证据 / 来源是什么？** 用来源标签标注：`[stated]`（用户明确说的）、`[observed]`（工具/代码/日志/测试观察到的）、`[inferred]`（自己的推断）、`[suggested]`（未确认的建议）。**不要把推断写成事实**：`[inferred]` 内容必须显式标注；`[suggested]` 不作为既成结论；不得把来源标签洗白升级。
4. **已有权威记录在哪里？** 先检索已有 files，优先更新或 `supersede` 旧条目；同一结论只保留一个权威落点，不制造重复文件。

结果映射：

| 结果 | 动作 |
|---|---|
| 没有长期价值 / 重复内容 | `skip`（不写） |
| 修改已有结论 | `update_existing` 或 `supersede`（保留历史） |
| 已被接受的技术决策 | `decisions/`（含范围、证据、被否决方案） |
| 未确认的决策/规则/事故候选 | `state/pending.md`（`<type>` + `proposal_status: pending` + 独立 `evidence_source`，不等于事实；确认后按正式路由提升并保留来源标签与确认痕迹） |
| 可复用的规则 / 踩坑 / 死路 | `rules.md`（索引一行 + 详情条目） |
| 需要跨会话跟进的未决项 | `state/open-issues.md` |
| 达到标准的事故 / 故障证据链 | `incidents/` |
| 当前工作焦点 / 会话状态 | `state/current.md` / `handoffs/` |

**复发门槛**：`[inferred]` 的经验只有经过 **3+ 独立信号且跨 2+ 会话**（或用户明确确认）才能晋升为长期规则/决策；不足时留在 devlog/未决问题或临时备注，不写成规则。**失败教训写成可复核的事实数据**（“当 X 发生时，Y 曾失败 / Z 曾修复过，适用条件为 …”），不要写成无条件命令。

**冲突处理**：不要按「谁更新」决定冲突。先比较范围、证据和例外；对未验证的矛盾，保留已接受规则并报告冲突、询问用户确认后再改权威记录；需要永久替换时用 `supersedes` / `superseded-by` 双向链接并保留历史。

### 待确认草稿（state/pending.md）

- L2/L3 自动捕获的高价值但未确认候选（`<type>` 枚举：`decision` / `rule` / `incident` / `open-issue`）统一写入 `state/pending.md`。条目必须带 `<type>`、独立的 `proposal_status: pending` 与 `evidence_source`（`[stated]`/`[observed]`/`[inferred]`/`[suggested]`，不要因草稿状态抹掉真实来源）、创建日期、范围/条件、证据/依据、建议落点；不要写成既成事实。
- 用户通过 `/remember` 或 `/recap` 明确确认后，按正式路由提升到 `decisions/`/`rules.md`/`incidents/`/`open-issues.md`；**提升时保留原 `evidence_source` 标签**（除非补充了新的观察/用户确证证据并注明），条目改为 `[x] 已提升 → <路径>（确认人/日期）` 保留确认痕迹，不直接抹掉；提升后遵守对应模板与写入决策门。
- `pending.md` 是工作队列，不是长期历史（预算 ≤60 行）；`/memory-audit` 检查积压（如条目超过 30 天）、重复、来源标签与已处理条目并提醒用户批量确认/丢弃/归档；**超限或用户长期不处理时不得静默删除候选**：先归档已处理记录、列出待裁决清单，必要时暂缓新的非紧急草稿并提醒用户。不得直接作为权威记录引用。
- 例外：L0/L1 下不自动写 `pending.md`（L0 只提醒，L1 提议后等待确认），重要知识仍由用户显式触发写入，避免与隐私/权限约定冲突。

### 归档（archive/）

- Cold 层保存历史原文并按 `archive/INDEX.md` 登记；归档操作仅由用户明确确认后执行（例如 `/memory-audit` 给出候选与计划），不自动移动、不删除原文。
- 可归档：被取代/失效的决策与规则、完成/被取代的 handoff、已关闭事故、低频/无活跃引用的历史 devlog、**已解决 open-issues 条目**、**已处理的 pending 草稿**、**已移出 `rules.md` 的失效规则原文**。
- 归档后更新活动索引/冷启动列表、相关引用与 `superseded` 链，确保仍可发现四类原文并跳到现行结论；规则细节可留在 `rules.md` 或以归档跳转行保留追溯，不得直接删除。预算超限时优先归档已处理/冷记录，而非丢弃候选。

## 渐进式读取、信任层级与预算

**冷热分层（按有效性与适用性，不按日期）**：

| 层级 | 载体 | 加载策略 |
|---|---|---|
| **Hot** | `AGENTS.md` 不变量与按需加载索引（切片按索引条件加载）、`state/current.md`、`state/verify.md`、`state/open-issues.md`、`state/pending.md` 未处理摘要、`index.md`、`rules.md` 顶部索引、活动 handoff 指针 | 冷启动必读；切片/目标规范按索引按需加载 |
| **Warm** | `decisions/` 详情、`rules.md` 详情、仍被任务引用的近期 devlog、active incidents、任务交接 | 按任务线索/路径/症状按需加载 |
| **Cold / Archive** | `.memory/archive/`：被取代/失效规则与决策、完成/被取代 handoff、关闭事故、无活跃引用的历史 devlog、已解决 open-issues、已处理 pending、归档的失效规则原文 | 仅显式检索（`archive/INDEX.md` 或 `rg .memory/archive`），不参与冷启动 |

`YYYY/MM` 只是物理分片；旧的有效决策仍可在 Warm，昨天失效的交接应立即降级；归档操作见 `.memory/archive/README.md`，由用户明确确认后执行并登记 `archive/INDEX.md`，不删除原文。

**冷启动读取顺序**（会话开始只做这些）：

1. 读 `state/current.md`、`state/verify.md`、`state/open-issues.md`，以及 `state/pending.md` 的**未处理条目摘要/条数**（不得当作事实引用，相关任务才展开详情）；
2. 读 `index.md` 与 `rules.md` 的顶部「索引」表；
3. 有对应交接文档时用 `/resume <路径或 task>` 读取，或 `@` 该交接文档；
4. 需要背景/历史时用 `index.md` 与检索定位，**每次最多加载 1–3 条相关详细记录**（复杂排障/调查可按 scope 适度放宽），不要默认加载整个 `.memory/` 或 `archive/`；索引与检索命中 `.memory/archive/` 或 `invalidated/superseded` 条目时只作历史参考；
5. 冷启动读取完成后，默认按 `AGENTS.md`「会话启动/收尾检查」运行项目本地化 `session-check` 脚本（如 `scripts/session-check.ps1`；见工作流 5.4 节）；不存在/不适用时回退 `state/verify.md` 最小检查命令；`SKIP` 说明原因，`FAIL` 处理或在汇报中明确。

**按需检索**：使用 `rg --hidden --no-ignore` 或 frontmatter 的 `cues`（可选关键词数组）查找相关记录；修改文件/目录前，先检索记忆中引用该路径的规则、决策、事故（例如 `rg --hidden --no-ignore -n "<路径>" .memory`），`refs` 应至少包含涉及的项目内文件路径；没有命中时不加载无关内容；使用记忆时注明来源文件。

**信任层级**：

| 记忆类型 | 信任姿态 |
|---|---|
| `AGENTS.md` 中人工确认的不变量/规范，以及其按需索引指向的切片（按需加载、与根同权威） | 高；操作约束的权威来源；命中加载条件时须读取切片，不得仅凭摘要推断 |
| `decisions/`、`rules.md`（`status: accepted/active` 且有 scope/evidence 且环境仍匹配） | 记录范围内高信任；先核对适用条件与最后验证时间 |
| `decisions/`、`rules.md` 且 `status: needs_review` | **不得直接作为现行约束**；先按 `reopen_when`/证据复核，未确认前标注「需复验」并询问用户 |
| `devlog/`、`incidents/` | 证据记录；以当前代码/测试/日志复核为准 |
| `state/current.md`、`handoffs/`、`state/open-issues.md` | 工作状态快照，低信任；必须用 `git status`/代码/测试现场核对，旧验证标「需复验」 |
| `state/pending.md` | 未确认草稿，**最低信任**；不能作为事实引用，确认后提升；`proposal_status` 与 `evidence_source` 是两个独立字段 |
| `index.md`、`archive/INDEX.md` | 仅导航；索引与文件冲突时索引视为错误 |

**证据优先序**（冲突裁决时，高优先序覆盖低优先序；跨级冲突仍需说明/必要时询问用户）：现行代码/测试/权威规格 > `[observed]`（可复核的工具/代码/日志/测试观察） > `[stated]`（用户明确陈述，若与观察矛盾需说明） > `[inferred]`（推断） > `[suggested]`/pending 草稿。不要把优先级当作“新旧”顺序。

**大小预算**（**软预警，不是硬失败**；超出时优先摘要化/拆分/归档，不删除项目不变量与仓库地图，必要时记录 `INFO`/已知例外；以下行数统一按**非空行**计，忽略空行，可用 `rg -c '\S' <文件>` 统计。可选只读机械检查片段见 `doc/memory-audit-snippets.md`）：

- **已知预算例外登记**：已接受且暂不处理的超限，请在 `state/verify.md`「已知预算例外（INFO）」小节登记文件、当前非空行/上限、原因与复核条件（大范围结构性决定也可同步记入 decision/devlog）；`/memory-audit` 与审计片段先查该节，已登记输出 `INFO`（带原因），未登记超限输出 `WARN`。

| 文件 | 建议上限 |
|---|---|
| `AGENTS.md`（及按需切片 `doc/agents/*.md`，若有） | 根 ≤ 200 行（超阈值优先 `/agents-md-slice` 或登记 INFO 例外）；切片不设强制预算，审计/命令报告根+切片总非空行/bytes，单切片 >200 提示复核，不自动再拆 |
| `state/current.md`、`state/verify.md` | current ≤ 40 行；verify ≤ 80 行（含可选「模板本地化基线（可选）」≤ 12 非空行，由 `/template-localization` 维护 `base_template_release`/`localized_scope` 等） |
| `state/open-issues.md`、`state/pending.md` | ≤ 60 行 |
| `index.md`、`archive/INDEX.md` | ≤ 200 行；其中 `index.md` 决策表 >80 行触发按主题/顶层目录拆分或建 `.memory/topics/<area>.md` 局部索引（全局索引只留指针） |
| `rules.md` 顶部索引 | ≤ 50 行（详情按需读取） |
| 单份 handoff | ≤ 150 行 |

## 何时写记忆（按权限等级与触发点）

用户显式触发上述命令始终可写；AI 按等级（L0 只提醒 / L1 确认后写 / L2 低风险自动 / L3 全面主动）在触发点执行下表动作，并且每次都要先过「写入决策门」。

| 时机 | 写到哪里 | L2 下 AI 可自动？ |
|---|---|---|
| 用户可感知的功能/修复已完成，或有可复用踩坑/验证结论 | 新建单主题文件 `devlog/YYYY/MM/YYYYMMDD-<slug>.md`（frontmatter 含 `date`/`title`/`status`/`last_verified`/`task`/`cues`/`refs`，结构见 `devlog/TEMPLATE.md`）；不覆写同名文件 | 是（有已验证结论时；无实质新增不写） |
| 做出难以逆转的技术选择（算法、格式、边界、取舍） | 按 `decisions/TEMPLATE.md` 新建 `decisions/YYYY/MM/YYYYMMDD-<slug>.md`（含 scope/evidence/`last_verified`/`reopen_when`/`cues`/`refs`；`status` 支持 `accepted`/`needs_review`/`superseded`），并更新 `index.md` 决策表 | 仅可自动写入 `state/pending.md` 草稿；正式条目需用户确认或显式命令（L3 可自动） |
| 可复用的规则、踩坑或死路（经写入决策门/复发门槛） | 更新 `rules.md` 索引表与详情条目（`R-YYYYMMDD-<slug>`，含范围/证据/状态/最后验证/reopen_when/cues；可选 error_signature/env_snapshot） | 仅可自动写入 `state/pending.md` 草稿；正式条目需用户确认或显式命令（L3 可自动） |
| 满足 `incidents/README.md` 事故标准（线上/用户可感知/数据安全/跨会话无根因/需复盘） | 按 `incidents/TEMPLATE.md` 新建或更新 `incidents/YYYY/MM/YYYYMMDD-<slug>.md`（区分临时止血与根治） | 仅可自动写入 `state/pending.md` 草稿；正式条目需用户确认或显式命令（L3 可自动） |
| 发现且暂未修复的问题/漂移 | 追加到 `state/open-issues.md`（先查重） | 是 |
| 当前方向/焦点变化 | 覆写 `state/current.md` 的「当前焦点」（仅 task、交接指针、一句话摘要） | 是 |
| 改动了协议/格式/安全/兼容性/公开 API 等不变量 | 同步 `AGENTS.md`「不可破坏的不变量」；`state/verify.md` 只保留检查命令与链接，不重复全文 | 否，需用户确认或显式命令（涉及权威文件） |
| 会话结束/上下文将满/切换任务 | 先按 `AGENTS.md`「会话启动/收尾检查」运行 `session-check`（若存在，不直接写记忆；`FAIL` 处理或在汇报中明确），再生成/更新 `handoffs/YYYY/MM/YYYYMMDD-<slug>.md`（等效 `/recap`）并更新索引与状态 | 是 |
| 长任务中途/破坏性或长耗时操作前 | 轻量快照 `state/current.md`「当前焦点」（等效 `/checkpoint`） | 是 |
| 任务完成/放弃 | 用户确认后将对应 active handoff 标 `done` / `abandoned`，从活动表移除（归档候选） | 否，需用户确认或显式命令 |

**写什么**：结论与理由（why）、被否决的方案、关键 commit、受影响文件/模块、验证方式、可复用规则/死路；排障时允许最小证据切片（复现命令、退出码、错误签名、关键报错首行/栈帧，≤20 行且自包含、已脱敏）和原始日志路径（仅辅助）。

**不写什么**：密钥、token、私钥、真实凭据、带查询参数的敏感 URL、大段日志/代码粘贴、与项目无关的个人特质/人格/价值观评价、与仓库现有文档重复的细节（用链接引用）、推测或过程性防御分析、**Git/代码可直接推导的事实**（命令、目录结构等以代码/权威文档为准）。

**粒度与元数据**：

- `devlog/` **单主题单文件**，路径 `YYYY/MM/YYYYMMDD-<slug>.md`，frontmatter 至少 `date`、`title`（一句话摘要）、`status`（`active`/`superseded`）、`last_verified`，可选 `task`、`cues`、`refs`。目录列表可见日期与主题；用 `rg --hidden --no-ignore -n '^title:' .memory/devlog` 可列出全部摘要。不覆写已有文件，冲突时追加 `-2`、`-3` 后缀。`status` 表示该日志结论是否仍为现行参考（被新日志/规则/决策纠正时标 `superseded` 并链接新条目），`last_verified` 是证据最近复核日期。
- `decisions/`、`handoffs/`、`incidents/` 同样使用 `YYYY/MM/YYYYMMDD-<slug>.md` 分片，不覆写已有历史文件（冲突加后缀）；`handoffs/` 的旧 active 在取代时只改 `status`/`superseded-by`。
- `refs` 至少包含涉及的项目内文件路径（便于按路径预检）；`scope` 尽量使用目录/glob 列表 + 明确条件，例如 `scope: ["src/api/**", "tests/api/**"]` 或 `scope: src/store.ts；Node.js 20；Windows 重命名场景`。
- 维护性工作如无「为什么/坑/结论」，不必每次记录；连续维护可在自然边界（周/月/发布/阶段结束）写一条维护批次摘要 `devlog/YYYY/MM/YYYYMMDD-maintenance-<scope>.md`，用 `refs` 指向 commit 范围，不逐条抄提交。
- 事后不重写历史条目，纠正放在新条目；历史提交追溯直接看 `git log`。

### 经验规则与死路（rules.md）

`rules.md` 是**人工/agent 按等级确认后维护的精选防坑表**，不是流水账：

- **顶部索引（冷启动只读）**：`ID | 触发条件 / 症状 | 摘要 | 范围 | 状态 | 最后验证 | 高风险`，保持精简（≤ 50 行）。
- **详情条目**：`### R-YYYYMMDD-<slug>：<标题>`，必须包含：
  - `状态`：`active` / `needs_review` / `invalidated` / `superseded`
  - `范围`：文件/目录/环境/版本/条件，以及何时不适用
  - `触发 / 症状`
  - `规则 / 事实`：写成「当 X 发生时，Y 有效 / Z 曾失败」的事实数据，不写成无条件命令
  - `证据`：`[stated]` / `[observed]` / `[inferred]` + 文件/commit/测试/日志来源
  - `最后验证`：YYYY-MM-DD（环境或依赖变化后需复核）
  - `reopen_when`：必填——什么条件变化后标记 `needs_review` 或允许重试（无明确条件写「仅新证据/用户确认」）
  - 可选：`cues`（关键词/同义词）、`error_signature`（报错码/正则/退出码）、`env_snapshot`（OS/runtime/依赖锁版本/特性开关名称，不记敏感值）
  - `失效 / 取代说明`：失效或被取代时保留条目并写明原因、日期与替代项；**不删除历史**（可经用户确认归档原文并保留追溯指针）
- 当 `reopen_when` 条件出现、依赖/环境变化或审计发现引用文件有更新时，将条目标记 `needs_review`（并更新索引状态），复核后再决定 `active` 或 `invalidated`/`superseded`；不得仅按时间自动失效。
- 写入前先查重并过写入决策门；`[inferred]` 条目需满足复发门槛（3+ 信号、跨 2+ 会话）或用户确认；L2 下正式新增/修改需用户确认或显式 `/remember`（自动候选进入 `state/pending.md`）。
- 查询示例：`rg --hidden --no-ignore -n '^### R-|\*\*状态\*\*|\*\*最后验证\*\*' .memory/rules.md` 与 `rg --hidden --no-ignore -n "<路径/症状/error_signature>" .memory/rules.md`。

## 触发点与自动范围（按等级）

以下时机是记忆动作触发点：上下文接近 70%–80% 或会话将结束；任务完成或切换任务前；每排除一个高概率假设；执行破坏性/长耗时命令前；连续 3–5 条命令无新结论；发现值得留存的决策、规则/死路或异常提示。

- **L2/L3**：按上表允许范围自动执行并汇报；无实质新增不写；正式决策、事故与 `rules.md` 在 L2 下仍需用户确认或显式命令（未确认候选写入 `state/pending.md`）。
- **L0/L1**：只提醒用户，或（L1）提出具体写入建议并等待用户自然语言确认；未确认不写。
- 用户可在任意时刻明确要求暂停/降级/不要写记忆，该会话指令优先于项目等级。

## 记忆生命周期（替代 compaction）

当上下文接近模型上限（建议约 70%–80%）、准备切换任务、或会话结束前：

1. **固化**：先按 `AGENTS.md`「会话启动/收尾检查」运行项目本地化 `session-check` 脚本（若存在）并保留 `PASS`/`FAIL`/`SKIP` 结果摘要；再由用户触发 `/recap [主题或 task]`（或 L2/L3 下由 agent 按触发点自动执行等效流程）把本次会话写成 `handoffs/` 下的交接文档，同时更新同任务旧交接状态、`devlog/`（如有新结论）、`state/pending.md`（未确认候选）、`decisions/`/`rules.md`/`incidents/`（按等级/确认）、`state/current.md`、`state/open-issues.md` 与 `index.md`。中途可触发 `/checkpoint`、`/remember` 保存关键信息。
2. **验证**：确认写下的结论与当前代码/测试一致（不把猜测写成事实；不确定的标注 `待验证`）。HEAD 或依赖变化后的旧验证结果标为「需复验」；会话检查的 `SKIP` 原因与未处理的 `FAIL` 写入交接的验证情况/未决问题。
3. **切换**：新开会话，第一轮按冷启动顺序读取，并用 `/resume <交接路径或 task>`（或直接 `@` 该交接文档）核对交接、`state/current.md`、`state/verify.md`、`state/open-issues.md`、`state/pending.md`、`rules.md` 索引、相关 active incidents 与重载清单文件，默认运行会话检查脚本并核对 git 后汇报（`PASS`/`FAIL`/`SKIP` 按 `AGENTS.md`「会话启动/收尾检查」处理）；**用户确认后**再执行下一步。从 `.memory` 重建上下文，而不是依赖上次会话的摘要。

这是**有损但可控的**：损失的是未固化的中间过程（推理、试错），保留的是结论、依据与状态。

## 为什么禁用自动压缩

- OpenCode compaction 是**有损且不可审查的**：接近上下文上限时自动重写整个会话，默认保留约 15k tokens（`compaction.keep.tokens` 默认 15000，可配置）的最近对话；早期细节（为什么否决某个方案、某些关键取舍的理由）可能被摘要丢弃，且用户看不到摘要替换了什么。
- 压缩摘要只存在于会话存储里，不进入仓库、不随 PR/分支走、多会话不一致、无法评审。
- 关键决策与项目不变量需要**可追溯（commit/ADR）**，而不是会话内 ephemeral 摘要。
- 需要「写完整摘要 + 保留最近细节」时，仍可手动 compaction（`opencode api post /api/session/<ses_id>/compact --data '{}'`；`auto:false` 不影响手动 compaction）。
- 背景总结（`compaction.background`）在禁用后台自动压缩后不会产生无用的预摘要开销。

代价：需要在阈值前主动固化记忆，否则新会话从旧状态起步；长任务/排障中可能来不及 `/recap`。缓解：本目录作为强制入口写进 `AGENTS.md`，通过**可配置写入权限等级（默认 L2）**避免完全依赖用户记忆，使用 `state/current.md` 作为项目级状态入口、任务级状态由 active handoff 承载；来不及 `/recap` 时可通过 `/checkpoint` 保存当前焦点，或新会话从 `git status`/`git diff` + `current.md` 重建现场后再补记。
