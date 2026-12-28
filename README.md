# vibecoding-startup

面向 OpenCode（V2）的通用 agent 工作流启动模板：把**仓库内可配置写入权限等级（默认 L2）的 agent 记忆**（`.memory/`）、项目命令（`.opencode/commands/`）、提交规范与环境检查清单做成可复制到任意项目的模板。核心目标是**由用户控制权限边界、可审查、可版本管理**的上下文管理，替代不可控的会话自动压缩。

> 这是**模板仓库**：`template/` 下的内容按目标项目根目录布局组织，供手动复制/合并；同时本仓库自身也作为自包含的“目标项目”接入同一套记忆系统（根目录 dogfooding 配置见下），用于真实维护与验证模板。模板不绑定语言、框架或项目架构，项目特定内容以 `TODO(project)` 项目占位注释标注，由目标项目的 agent 或人分析仓库后补全。

## 包含什么

```text
vibecoding-startup/
├── README.md                          本文件：使用说明与复制清单
├── CHANGELOG.md                       模板仓库发布记录（当前 1.4.0）
├── AGENTS.md                          本仓库自举 agent 指南（模板维护者使用；非 template 产物）
├── opencode.json                      本仓库自举 OpenCode 配置
├── .markdownlint-cli2.jsonc           本仓库自举 Markdown lint 配置
├── .betterleaksignore                 本仓库自举 Betterleaks 精确值忽略列表（仅注释基线）
├── scripts/session-check.ps1          本仓库自举会话启动/收尾一键检查脚本（只读，PowerShell 7+）
├── ENVIRONMENT_CHECKLIST.md           本仓库自举只读环境检查清单
├── docs/                              本仓库维护者文档（根目录不建 doc/，避免与 template/doc/ 混淆）
│   ├── adapt-to-project.md            目标项目适配提示词（交给 agent 填写占位）
│   ├── ai-development-workflow.md     本仓库自举操作指南
│   ├── memory-audit-snippets.md       可选只读机械审计片段（不替代 /memory-audit 语义审查）
│   ├── upgrading-memory-system.md     记忆系统版本与升级指南（含 0.x → 1.0.0 迁移）
│   └── memory-system-design-philosophy.md 模板设计哲学源文档（仅模板仓库维护者参考，不随 template 分发）
├── .opencode/commands/                本仓库自举的 6 个命令（与 template 对应文件同步）
├── .memory/                           本仓库自身记忆（维护者记忆；与 template/.memory 骨架隔离）
└── template/                          复制到目标项目根目录的内容
    ├── opencode.json                  OpenCode 项目配置（禁用自动 compaction、拒绝 git push）
    ├── AGENTS.md                      agent 指南模板（含记忆写入权限等级，默认 L2；通用工作流 + 项目占位章节）
    ├── .markdownlint-cli2.jsonc       Markdown lint 配置（覆盖 .memory 与命令模板）
    ├── .betterleaksignore             Betterleaks 精确值忽略列表（仅注释基线；可选安全工具）
    ├── ENVIRONMENT_CHECKLIST.md       只读环境检查清单模板（核心/质量/安全/可选工具分级）
    ├── doc/
    │   ├── ai-development-workflow.md 人类开发者操作指南（手动记忆工作流）
    │   └── memory-audit-snippets.md   可选只读机械审计片段（不要求额外运行时）
    ├── scripts/
    │   └── session-check.ps1         默认建议参考的会话启动/收尾一键检查脚本（PowerShell 7+，可本地化/改写）
    ├── .opencode/
    │   └── commands/
    │       ├── recap.md              /recap：固化会话为交接文档
    │       ├── resume.md             /resume：读取交接与状态，核对后只汇报（确认再执行）
    │       ├── remember.md           /remember：随手固化结论或事故记录
    │       ├── checkpoint.md         /checkpoint：只覆写 current.md 当前焦点的轻量快照
    │       ├── memory-audit.md       /memory-audit：审计记忆库
    │       └── commit.md             /commit：按 AGENTS.md 提交规范原子拆分提交
    └── .memory/
        ├── README.md                 写入权限等级（默认 L2）、写入决策门、读取预算、信任层级、任务模型、日期分片
        ├── VERSION                   记忆格式版本（memory_schema）与模板来源版本（template_release）
        ├── index.md                  导航：当前状态入口 + 决策表 + 活动交接表
        ├── rules.md                  经验规则与死路（顶部索引冷启动读取，失效保留不删除）
        ├── decisions/
        │   ├── TEMPLATE.md           决策模板
        │   └── YYYY/MM/YYYYMMDD-<slug>.md
        ├── devlog/
        │   ├── TEMPLATE.md           开发日志与排障证据模板（单主题元数据）
        │   └── YYYY/MM/YYYYMMDD-<slug>.md
        ├── incidents/
        │   ├── README.md             事故边界（debug ≠ incident）与维护约定
        │   ├── TEMPLATE.md           事故模板
        │   └── YYYY/MM/YYYYMMDD-<slug>.md
        ├── handoffs/
        │   ├── README.md             交接文档规范与任务模型
        │   ├── TEMPLATE.md           交接文档模板
        │   └── YYYY/MM/YYYYMMDD-<slug>.md
        ├── archive/
        │   ├── README.md             Cold 归档条件与操作约定
        │   └── INDEX.md              归档索引（冷启动不读）
        └── state/
            ├── current.md            项目现状 + 当前焦点指针（项目现状为占位）
            ├── verify.md             工作流检查清单 + AGENTS.md 不变量链接与检查命令
            ├── open-issues.md        未决问题与已知漂移
            └── pending.md            待确认记忆草稿（L2 自动捕获的候选）
```

## 版本与升级

- 当前模板发布版本：**1.4.0**；记忆系统格式版本（`memory_schema`）：**1.0.0**。
- 发布记录见 [`CHANGELOG.md`](CHANGELOG.md)；版本标记位于 `template/.memory/VERSION` 与根 `.memory/VERSION`。
- 升级/迁移（含 `0.x` 原型 → `1.0.0`、`1.0.0 → 1.0.1/1.0.2/1.0.3/1.0.4/1.0.5/1.1.0/1.1.1/1.2.0/1.2.1/1.3.0/1.4.0`）见 [`docs/upgrading-memory-system.md`](docs/upgrading-memory-system.md)；目标项目升级前先核对 `.memory/VERSION`，手动合并，不自动重写历史记忆。

## 目标项目的适配步骤（手动复制）

1. **合并 `opencode.json`**：若目标项目没有该文件，直接复制；若已有 `opencode.json`/`opencode.jsonc`/`.opencode/opencode.json(c)`，**不要覆盖**，只合并两个字段：

   ```json
   "compaction": { "auto": false },
   "permissions": [
     { "action": "shell", "resource": "git push *", "effect": "deny" }
   ]
   ```

   前者禁用 OpenCode 自动压缩，后者在工具层拒绝 `git push`。注意 `.opencode/opencode.json(c)` 优先级高于根目录配置；若存在多个配置文件，请把字段合并到实际生效的那个。
2. **复制 `.opencode/commands/`**：6 个命令模板。若目标项目已有同名命令（例如已有 `/recap`），说明其已有自己的模式，请按需保留或手工合并，不要盲目覆盖。
3. **复制 `.memory/`** 到项目根目录。`.memory/` **必须随代码提交**，不要加入 `.gitignore`；包含 `rules.md`、`state/pending.md`、`decisions/TEMPLATE.md`、`devlog/TEMPLATE.md`、`handoffs/{README,TEMPLATE}.md`、`incidents/{README,TEMPLATE}.md`、`archive/{README,INDEX}.md`。日期类文件使用 `YYYY/MM/YYYYMMDD-<slug>.md` 分片。
4. **复制 `.markdownlint-cli2.jsonc`**：若目标项目已有配置，合并 globs（确保包含 `.memory/**/*.md` 与 `.opencode/commands/*.md`）与规则，并按项目裁剪 `ignores`（模板预置 `node_modules/**`、`dist/**`、`build/**`、`.venv/**`、`coverage/**`）。
5. **复制 `.betterleaksignore`**：Betterleaks 精确值指纹忽略列表（基线仅含注释，配合可选安全增强工具 `betterleaks` 使用）；若目标项目已有同名文件，合并保留条目，不要覆盖。可接受字串的处理见 `doc/ai-development-workflow.md` 第 10.4 节。
6. **复制 `scripts/session-check.ps1`（默认建议参考）**：默认以 PowerShell 7+ 提供的会话启动/收尾一键检查脚本范本；目标项目按自己的路径、工具链（测试/构建/lint 等；发布/部署不纳入只读检查，有副作用命令需确认后单独运行）与可用工具裁剪，或按实际环境改写为其他 shell / 拆分为启动与收尾脚本（可为耗时测试/构建分轻量启动与全量提交模式）。参考脚本内置 `-StagedOnly`（分批原子提交仅补跑暂存区 Betterleaks 门禁）与 `-SummaryOnly`（完整输出写临时日志、仅打印汇总与失败末尾）；默认建议在会话启动读取后、收尾/切换任务/`/recap` 前与提交前（暂存后）运行（见 `AGENTS.md`「会话启动/收尾检查」与 `doc/ai-development-workflow.md` 第 5.4 节）；不强制安装 Betterleaks 等可选工具，若项目把质量工具设为必需需同步本地化 SKIP 示例与脚本 `-Optional`；项目选择不采用脚本时以 `state/verify.md` 最小命令兜底并说明原因。
7. **复制 `doc/ai-development-workflow.md`、`doc/memory-audit-snippets.md` 与 `ENVIRONMENT_CHECKLIST.md`**：通用指南、可选只读审计片段与检查清单，其中的项目特定部分以 `TODO(project)` 占位注释标注。
8. **复制 `AGENTS.md`**：
   - 目标项目没有 `AGENTS.md`：直接复制；
   - 已有 `AGENTS.md`：**不要覆盖**，把模板中的「记忆写入权限」「会话启动/收尾检查」「Agent 记忆（`.memory/`）」与「提交规范（`/commit`）」四节合并进去，并保留项目原有内容。
9. **让 agent 分析仓库并填写占位**：把 [`docs/adapt-to-project.md`](docs/adapt-to-project.md) 中的提示词交给目标项目的 agent。**适配前先亲自选择记忆写入权限等级（`L0`–`L3`，默认 `L2`）**，让 agent 写入 `AGENTS.md`「记忆写入权限」；不要默认接受更高 AI 主动权，agent 也不得擅自提高等级。随后完成 `AGENTS.md` 项目章节、`.memory/state/current.md`「项目现状」、`.memory/state/verify.md` 检查命令、`.memory/index.md` 相关文档、`doc/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md` 项目工具、`.markdownlint-cli2.jsonc` `ignores` 与项目本地化会话脚本中的 `TODO(project)` 内容。
10. **验证**：
    - 在 OpenCode TUI 执行 `/reload`，确认 `/` 列表包含 `recap`、`resume`、`remember`、`checkpoint`、`memory-audit`、`commit`；
    - 运行 `/memory-audit`（可选 `/memory-audit succession` 做继任演练）；
    - **默认先运行本地化会话脚本** `pwsh -NoProfile -File scripts/session-check.ps1`（或等价项目命令；提交前须在 `git add` 暂存后运行并确认暂存区 Betterleaks `PASS`；可选工具缺失 `SKIP` 并说明原因，检查失败 `FAIL` 并退出码 1，处理或明确报告未处理 FAIL）；脚本不存在/不适用时改用 `state/verify.md` 最小命令并说明原因；
    - 仅当脚本缺失、跳过或未覆盖对应项时再单独补跑：Betterleaks（第 10.4 节，0 通过/1 停止并只报告位置/2 工具错误，可接受字串由用户确认后最小范围放行）、`markdownlint-cli2`、`lychee --offline --no-progress doc/ai-development-workflow.md .memory/README.md`、占位检索 `rg --hidden --no-ignore -n --glob '!.memory/archive/**' 'TODO\(project\)' AGENTS.md .memory doc ENVIRONMENT_CHECKLIST.md`（工具缺失说明并跳过；占位无命中或说明保留原因）；
    - 可按 `ENVIRONMENT_CHECKLIST.md` 做一次只读环境检查（核心项须通过，质量/安全增强/可选工具缺失为 `INFO`）。

> **隐藏目录提醒**：`.memory/` 与 `.opencode/` 以点开头，`template/` 下的这两个目录在文件管理器中可能默认隐藏。复制时请显示隐藏文件；PowerShell 用 `Get-ChildItem -Force`，检索记忆推荐 `rg --hidden --no-ignore -n "关键字" .memory`（`rg` 默认跳过隐藏目录，且 `.gitignore` 仍可能过滤结果）。

## 通用设计约定

- **记忆写入权限等级（默认 L2）**：在适配/初始化时由**用户亲自选择**并写入 `AGENTS.md`「记忆写入权限」（可选 `L0`–`L3`，不改则默认 `L2`）；不要在设置时默认替用户提高 AI 主动权。
  - `L0 严格手动`：仅用户显式 `/remember`、`/checkpoint`、`/recap` 才写，AI 只提醒/建议。
  - `L1 确认后写入`：AI 可在触发点提议「目标文件 + 拟写摘要」，用户自然语言确认后写入（无需 slash 命令），未确认不写。
  - `L2 低风险自动（默认）`：AI 可在触发点自动写入 `state/current.md`、`state/open-issues.md`、`state/pending.md`（待确认草稿）、有已验证结论的 `devlog/`、`handoffs/`（等效 `/recap`）；`decisions/`、`incidents/`、`rules.md` 的正式条目仍需用户确认或显式命令。
  - `L3 全面主动`：AI 可在触发点自动按路由写入全部记忆类型。
  - **优先级**：用户当前会话中的明确指令/禁止 > 本项目等级 > AI 默认行为；用户显式命令在任何等级下始终有效。所有等级硬边界：不自动 commit/push、不删除/改写历史、不写密钥/凭据/大段日志、只写长期有价值的结论（不写推测、过程性防御分析、流水账或无关细节）、无实质新增不写、自动写入后简短汇报。
- **禁用自动压缩 + 工具层边界**：`opencode.json` 设置 `"compaction": {"auto": false}`，并由 `permissions` 拒绝 `git push`；上下文接近上限时固化记忆（用户显式 `/recap`，或在 L2/L3 下由 agent 按权限等级触发）后新开会话，手动 compaction 仅作应急。来不及 `/recap` 时触发 `/checkpoint` 或从 `git status`/`git diff` + `current.md` 重建现场。
- **单一任务模型**：所有任务使用唯一 `task: <slug>`；**每个 `(task, branch, worktree)` 现场最多只有一份 `status: active` 的 handoff，它就是该现场任务的当前状态**；同一现场再次 `/recap` 时新 handoff 标 `active`，旧 handoff 标 `status: superseded` + `superseded-by`；handoff 状态还支持 `done`（完成）/`abandoned`（放弃），并行用 `branch`/`worktree` 区分，同 task 多现场冲突由用户确认裁决；轻/重/并行任务只是交接长短与数量不同；`state/current.md` 只保留项目现状和当前焦点指针。
- **日期类记忆统一分片**：`decisions/`、`devlog/`、`handoffs/`、`incidents/` 使用 `YYYY/MM/YYYYMMDD-<slug>.md`（本地日期，slug 小写英文 kebab-case）；不覆写已有历史文件，冲突加 `-2`/`-3` 后缀。`TEMPLATE.md`/`README.md` 留在分类根目录。
- **devlog 元数据**：单主题单文件，frontmatter 含 `date`、`title`（一句话摘要）、`status`、`last_verified`，可选 `task`、`cues`、`refs`（至少含涉及文件路径）；目录列表和 `rg '^title:' .memory/devlog` 可浏览摘要；不逐条登记到 `index.md`。
- **incidents 边界**：`debug` 是排查活动，不自动等于 incident；只有满足线上/用户可感知故障、数据/安全/兼容性事故、跨会话无根因需证据链或需要正式复盘时才建案，且按写入权限等级处理（L1 需确认、L2 需用户确认或显式命令、L3 满足标准时可自动创建并汇报）；模板区分临时止血（workaround）与根治修复，并支持 `error_signature`/`reopen_when`。
- **写入决策门与来源标签**：写任何持久记忆前先回答：①未来 agent 会因此改变什么行为？②适用范围与例外是什么？③证据/来源是什么？④已有权威记录在哪里（先查重，优先更新或 `supersede`，同一结论只保留一个权威落点）？证据标注 `[stated]`/`[observed]`/`[inferred]`/`[suggested]`；不得把 `[inferred]`/`[suggested]` 洗白为 `[observed]`/`[stated]`，pending 草稿不得直接作为权威引用；`[inferred]` 经验需 3+ 独立信号跨 2+ 会话或用户确认才晋升为长期规则/决策；失败教训写成可复核事实数据而非无条件命令；冲突不按新旧决定，先比较范围/证据/例外并询问；不写 Git/代码可直接推导的事实。
- **待确认草稿（`state/pending.md`）**：L2/L3 自动捕获但未确认的决策/规则/事故/未决项统一写 pending：`<type>`（decision/rule/incident/open-issue）+ `proposal_status: pending` + 独立 `evidence_source`（不因草稿状态洗白）+ 创建日期/范围/证据/建议落点，不等于事实；确认后经 `/remember`/`/recap` 提升到正式文件，保留原 evidence_source，并标 `[x] 已提升 → <路径>（确认人/日期）` 留痕；预算 ≤60 行，超限/积压（>30 天）提醒用户批量确认/丢弃/归档到 `archive/pending/`，不得静默删除；L0/L1 不自动写 pending。
- **渐进式读取、信任层级与预算**：冷启动只读 `state/current.md`、`state/verify.md`、`state/open-issues.md`、`state/pending.md` 未处理摘要、`index.md` 与 `rules.md` 顶部索引表；需要背景时按 `index.md`、`cues` 或 `rg` 定位，每次最多加载 1–3 条相关详情（复杂调查可按 scope 适度放宽）并注明来源，不默认加载整个 `.memory/` 或 `archive/`；修改文件前按路径检索引用该文件的规则/决策/事故，命中 `archive/` 或 `invalidated`/`superseded` 条目只作历史参考。冷热分层：Hot=冷启动必读；Warm=decisions/rules 详情、仍被任务引用的近期 devlog、active incidents、任务交接；Cold=`.memory/archive/`（失效/被取代规则与决策、完成/被取代 handoff、关闭事故、无活跃引用的历史 devlog、已解决 open-issues、已处理 pending，显式检索且不参与冷启动）。信任层级：`AGENTS.md` 不变量为操作权威；`decisions/`、`rules.md` 在 `status: accepted/active` 且范围/证据仍匹配时范围内可信；`status: needs_review` 的规则/决策不得直接作为现行约束，先按 `reopen_when`/证据复核并标「需复验」；`devlog/`、`incidents/` 是证据记录；`state/current.md`、`handoffs/`、`open-issues.md` 为低信任工作快照需现场核对；`state/pending.md` 最低信任；`index.md`/`archive/INDEX.md` 仅导航。证据优先序：现行代码/测试/权威规格 > `[observed]` > `[stated]`（矛盾需说明） > `[inferred]` > `[suggested]`/pending；命中 `archive/` 或 `invalidated`/`superseded` 只作历史参考。预算：`AGENTS.md` ≤200 行、`state/current.md` ≤40 行、`state/verify.md` ≤80 行、`state/open-issues.md`/`state/pending.md` ≤60 行、`index.md`/`archive/INDEX.md` ≤200 行（`index.md` 决策表 >80 行触发按主题拆分/局部索引）、`rules.md` 顶部索引 ≤50 行、单份 handoff ≤150 行（仅预警，超出重组/拆分/归档而非删除历史）。
- **经验规则与死路（`rules.md`）**：精选防坑表；顶部索引表冷启动只读（ID/触发症状/摘要/范围/状态/最后验证/高风险），详情条目 `R-YYYYMMDD-<slug>` 含状态（active/needs_review/invalidated/superseded）、范围、触发症状、规则事实、证据标签、最后验证、必填 `reopen_when`、`cues`，可选 `error_signature`/`env_snapshot`/失效说明；失效/取代保留历史不删除；`[inferred]` 需复发门槛；L2 下正式新增/修改需用户确认或显式命令（自动候选写 pending）；`reopen_when` 条件出现/证据过期标 `needs_review` 等待复核。
- **归档（`archive/`）**：Cold 层保存历史原文（按原分类/路径结构放置）并通过 `archive/INDEX.md` 登记；归档/移动必须经用户明确确认，登记原路径/原因/现行替代指针，更新活动索引与 `superseded` 链，扫描活动记忆指向已移动路径的旧引用/断链；不删除原文，仍可用 `rg --hidden --no-ignore -n "关键字" .memory/archive` 检索；不参与冷启动；已解决 open-issues、已处理 pending、归档失效规则原文分别进入 `archive/open-issues/`、`archive/pending/`、`archive/rules/`。
- **记忆写入路由**：
  - 技术决策/取舍 → `.memory/decisions/YYYY/MM/YYYYMMDD-<slug>.md`（按模板，含 scope/last_verified/cues/refs 路径/来源标签）+ 更新 `.memory/index.md` 决策表；L2 正式条目需确认，未确认候选写 pending
  - 可复用规则/踩坑/死路 → `.memory/rules.md`（顶部索引 + 详情，先过写入决策门/复发门槛）；L2 正式条目需确认，候选写 pending
  - 已验证进度/修复/踩坑/验证证据 → `.memory/devlog/YYYY/MM/YYYYMMDD-<slug>.md`（按模板，含 date/title/status/last_verified/task/cues/refs）
  - 事故/故障案件 → `.memory/incidents/YYYY/MM/YYYYMMDD-<slug>.md`（仅达到标准时；L2 正式条目需确认，候选写 pending）
  - 未决问题/文档漂移 → `.memory/state/open-issues.md`
  - 未确认候选 → `.memory/state/pending.md`（`proposal_status: pending` + 独立 `evidence_source` + 创建日期/范围/证据/建议落点）
  - 当前焦点变化 → `.memory/state/current.md`「当前焦点」
  - 会话交接 → `/recap` 生成 `.memory/handoffs/YYYY/MM/YYYYMMDD-<slug>.md`；`index.md` 活动交接表按 `(task, branch, worktree)` 现场登记
  - 任务完成/放弃 → 用户确认后 handoff 标 `done`/`abandoned`、移出活动表；归档操作需用户确认
  - 只写事实，不确定标「待验证」；允许脱敏、自包含最小证据切片（复现命令/退出码/错误签名/关键报错 ≤20 行/临时日志路径仅辅助），不写密钥、token、凭据、大段日志或完整代码。
- **`index.md` 是导航不是事实源**：只登记活动决策与活动交接；`devlog/`、`incidents/`、`archive/` 不逐条混入，检索用 `rg --hidden --no-ignore` 与 `archive/INDEX.md`；决策表 >80 行触发按主题/顶层目录拆分或建 `.memory/topics/<area>.md` 局部索引，全局索引只留指针。
- **不变量只维护一份**：项目不变量写在 `AGENTS.md`「不可破坏的不变量」；`.memory/state/verify.md` 只保留工作流检查清单、链接与最小检查命令。行为事实以现行代码/测试/权威规格为准，操作约束以 `AGENTS.md` 为准。
- **6 个项目命令**（均 `subagent: false`，不使用 shell 块）：`/recap`、`/resume`、`/remember`、`/checkpoint`、`/memory-audit`、`/commit`。用户显式触发始终有效；在 L2/L3 下 agent 也可按 `AGENTS.md` 权限等级在触发点主动执行对应写入流程（无需用户输入命令），`/resume` 始终只读汇报。高频命令（`/remember`、`/checkpoint`、`/commit`）只保留触发句，详细规则在 `AGENTS.md`；低频流程命令保留详细步骤。`/checkpoint` 只覆写 `state/current.md`「当前焦点」；`/memory-audit` 支持可选继任演练（`/memory-audit succession`，须新会话/独立 agent，按加载预算与 7 问、文件映射输出 PASS/PARTIAL/FAIL、加载量与缺口；同会话只能记为文档走查）。
- **设计哲学与产物边界**：完整设计依据仅保存在本仓库 `docs/memory-system-design-philosophy.md`，供模板维护者参考，**不随 `template/` 分发**；目标项目拿到的模板是自包含产物（运行规则与精简设计要点内嵌于模板，仅保留无链接的上游提示），不再复制哲学副本，避免双源漂移。
- **`/commit` 按已声明规范提交**：项目已有明确提交约定时直接执行 `AGENTS.md`「提交规范（`/commit`）」，提交约定在适配阶段一次性确认并写入 `AGENTS.md`，运行期不探测历史提交风格；新仓库或尚未约定时默认使用 Conventional Commits 英文类型前缀 + 简体中文主题/正文。推荐顺序：先 `/commit` 代码，再按等级固化交接（用户 `/recap` 或 L2/L3 自动），最后 `/commit` 记忆。
- **会话启动/收尾脚本（默认检查建议）**：会话开始与收尾高频重复的检查默认封装为项目本地化脚本，减少 agent 逐条调用工具的次数并降低漏检全仓库/占位/链接检查的概率；模板默认以 **PowerShell 7+** 提供参考 `scripts/session-check.ps1`（不绑定 shell，项目可按实际环境改写/拆分；内置 `-StagedOnly` 用于分批原子提交仅重跑暂存区 Betterleaks 门禁，`-SummaryOnly` 将完整输出写入临时日志并仅打印汇总与失败项末尾；若项目把质量工具设为必需，需同步本地化 SKIP 示例与脚本 `-Optional`）。**默认触发**：会话启动读取后、收尾/切换任务/`/recap` 前、提交前验证阶段（`git add` 暂存后、`git commit` 前）；局部快速迭代可按改动类型跑针对性单条命令或 `-Skip*` 子集，最终收尾/提交前仍统一运行核对；同一 `HEAD` 且工作区/暂存区未变可复用刚跑结果，改动后重跑受影响检查/暂存区扫描（详见 `AGENTS.md`「会话启动/收尾检查」与 `doc/ai-development-workflow.md` 第 5.4 节）。脚本只读、不自动 commit/push/修复，不包含发布/部署，有副作用测试/构建需确认后单独运行；输出 `PASS`/`FAIL`/`SKIP`：缺失可选工具（Betterleaks、markdownlint、lychee）或主动跳过应说明原因，普通收尾 `FAIL` 处理或在汇报/交接中明确，**提交/`/commit` 门禁 `FAIL` 一律停止提交**；脚本存在/退出 0 不代表所有门禁覆盖，脚本未包含或 `SKIP` 的必需测试/配置校验仍需补跑，`-Skip*`/`no staged changes` 不能作为最终提交依据；退出码 `0` 无失败/`1` 有失败；Betterleaks 命中按第 10.4 节处理。建议覆盖 git 状态与 `git diff --check`、可选 Betterleaks（记忆/命令与暂存区）、markdownlint、lychee（活动文档 + 排除 `.memory/archive` 全仓库）、占位检查及项目测试/构建/lint；无脚本时回退 `state/verify.md` 最小命令。
- **泄露扫描（可选安全增强）**：模板以 Betterleaks v2+ 为工具基线，验证/提交门禁中放在 `markdownlint` 等质量检查之前；记忆与命令目录扫描放在写入/验证前，暂存区扫描放在 `/commit` 前。命令必须带 `--redact --no-banner --validate=false --analyze=false`（自动化或希望静默输出时可加 `--log-level warn`，只抑制 `INF` 日志且不改变退出码；`betterleaks -V` 输出裸 SemVer 如 `2.0.3`），不要直接扫描 `.`（会包含 `.git`），不要用 `-v`/`-a`（可能向 provider 发送凭据）。命中时只报告路径/行号/规则 ID 并停止；疑似真实凭据建议轮换/撤销并移除；可接受字串（测试夹具、文档示例、占位符等）必须由用户确认后按最小范围放行（单行 `betterleaks:allow`，多处或无法改行时写 `.betterleaksignore` 精确值指纹并显式 `--ignore-file`，最后才考虑项目自维护 `.betterleaks.toml` 路径过滤），AI 不得自行判定或添加忽略；完整流程见 `doc/ai-development-workflow.md` 第 10.4 节。
- **环境检查分级**：核心必需（OpenCode 二选一、Git、ripgrep）缺失为 `FAIL`；质量工具（Node/npm、`markdownlint-cli2`、`lychee`）缺失为 `INFO`、已安装但检查失败为 `FAIL`；安全增强（可选推荐：`betterleaks`）缺失为 `INFO`，已安装但扫描错误或命中疑似泄漏为 `FAIL`（只报告位置并提示处理，不自行修复）；可选工具（`yq`、`glow`、`delta`、`fzf`）为 `INFO`。
- **项目特定内容只给占位**：`AGENTS.md` 的项目速览/不变量/仓库地图/任务入口等、`.memory/state/verify.md` 的检查命令、`.memory/state/current.md` 的项目现状、`.memory/index.md` 的相关文档、指南与检查清单中的项目工具链，均用 `TODO(project)` 注释标注，由适配步骤中的 agent 分析后填写。
- **范围之外**：不做全局命令安装/命名空间（若项目已有同名命令，按项目自身模式处理）、不做插件、不做上下文比例自动提醒；核心是用户可控的写入权限、可审查的仓库记忆与渐进式读取。
