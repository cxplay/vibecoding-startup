# AGENTS.md

> 本文件是 `vibecoding-startup` 模板仓库自身的项目级 agent 指南（也是本仓库自举接入记忆系统的实际配置）；`template/` 内的 `AGENTS.md` 则是分发给目标项目的空白模板，二者不要混用。

## 记忆写入权限

> 本项目选择的记忆写入权限等级：**L2 — 低风险自动**（已由用户确认的默认等级；如需调整由用户亲自修改本行，可选 `L0`/`L1`/`L2`/`L3`）；完整定义与边界见 `.memory/README.md`「写入权限等级」。

- **优先级**：用户当前会话中的明确指令/禁止 > 本项目写入等级 > AI 默认行为。用户显式执行 `/remember`、`/checkpoint`、`/recap` 在任何等级下始终有效；用户说「本次不要写」等即临时降级。
- **等级速查**：
  - `L0 严格手动`：仅用户显式命令写入，AI 只提醒/建议。
  - `L1 确认后写入`：AI 可在触发点提议（目标文件 + 拟写摘要），用户以自然语言确认后按路由写入（无需 slash 命令）；未确认不写。
  - `L2 低风险自动（默认）`：AI 可在触发点自动写入 `state/current.md`、`state/open-issues.md`、`state/pending.md`（待确认草稿）、有已验证结论的 `devlog/`、`handoffs/`（等效 `/recap`）；`decisions/`、`incidents/`、`rules.md` 的正式条目仍需用户确认或显式命令（未确认候选写入 `state/pending.md`）。
  - `L3 全面主动`：AI 可在触发点自动按路由写入全部记忆类型（含 `decisions/`、`incidents/`、`rules.md`、`state/pending.md`）。
- **所有等级的硬边界**：不自动 `git commit`/`git push`（提交仍需用户 `/commit`）；不删除/改写历史记忆（合规/安全需要的受控脱敏或擦除须经明确审核并记录原因）；归档/移动/清理待确认草稿等操作须经用户明确确认；不新建未达到标准的事故；不写密钥、token、私钥、真实凭据、带查询参数的敏感 URL、大段日志或完整代码；不记录与项目无关的个人特质、人格或价值观评价，仓库内记忆默认视为与仓库同等可见（公开仓库即公开）；**不洗白来源标签**（`[inferred]`/`[suggested]` 不得写成 `[observed]`/`[stated]`）；只写长期有价值的结论、决策、验证证据、可复用踩坑或事故案件，不写推测、过程性防御分析、流水账或无关细节；不确定标「待验证」或先询问；无实质新增不写；每次自动写入后用一两句话汇报写入文件与结论。

## 会话启动/收尾检查（项目本地化脚本）

项目默认建议把会话启动与收尾的高频检查封装为本地化脚本（模板默认 PowerShell 7+ 参考 `scripts/session-check.ps1`；其他 shell 可按同一契约实现，说明见 `docs/ai-development-workflow.md` 5.4 节）。**默认建议**在以下时机运行它，而不是零散重复执行多个工具命令：

- 会话启动完成冷启动读取后（如 `/resume` 核对现状时）；
- 阶段收尾、切换任务或准备 `/recap` 前；
- 提交前验证阶段（`git add` 暂存后、`git commit` 前，优先统一运行，再按需补充针对性命令）。

运行约定：

- **默认与灵活性**：局部快速迭代可按改动类型只运行针对性单条命令，或使用脚本的 `-Skip*` 开关跑必要子集，但最终收尾、切换任务或提交前仍应统一运行 `session-check` 核对。目标不是禁止针对性命令，而是减少重复工具调用与上下文开销、降低漏掉全仓库/占位/链接/泄露检查的概率。同一 `HEAD` 且工作区/暂存区状态未变、当前会话刚运行过 `session-check` 时，可在连续收尾步骤复用该结果；文件或暂存区发生变化后必须重跑受影响检查/脚本。
- **结果处理**：读取 `PASS`/`FAIL`/`SKIP` 汇总与退出码（`0` 无 FAIL、`1` 有 FAIL）；输出较长时重定向到临时文件，只读汇总行与 FAIL 项（参考脚本 `-SummaryOnly` 自动将完整输出写入临时日志，仅打印汇总与失败项末尾；分批原子提交可用 `-StagedOnly` 只补跑暂存区 Betterleaks 门禁，全量检查仍由无参数调用负责）。`SKIP` 需说明原因（可选工具缺失，如 Betterleaks/`markdownlint-cli2`/`lychee` 未安装；或主动跳过，如无可扫描内容/`-Skip*`）；`FAIL` 必须处理修复，或在最终汇报/交接中明确说明未处理的 FAIL 及原因，不得静默忽略或绕过。**提交/`/commit` 门禁遇到 `FAIL` 一律停止提交**，不能以“仅汇报”继续；`/resume`、`/recap` 或普通收尾不顺手修改越界代码，FAIL 记录并提示用户。
- **覆盖与门禁**：脚本存在或退出 `0` 不代表全部门禁已覆盖；脚本未包含或输出 `SKIP` 的项目必需测试/配置校验仍需补跑；`-Skip*` 或 `no staged changes` 的 `SKIP` 不能作为最终提交通过依据。提交场景须在 `git add` 暂存后、`git commit` 前运行 `session-check`，确认本次暂存区 Betterleaks 为 `PASS`；若脚本因 `no staged changes` 返回 `SKIP` 后又暂存/改动 index，须重跑或按 10.4 节单独扫描暂存区；分批原子提交时每批新暂存后至少补跑暂存区扫描。
- **缺失/不适用兜底**：项目尚无本地化脚本或当前环境不适用时，回退到 `AGENTS.md`/`.memory/state/verify.md` 中的最小检查命令，不因缺少脚本阻塞核心闭环；旧交接验证不能替代本次检查；Betterleaks 命中按 `docs/ai-development-workflow.md` 10.4 节处理。
- **只读边界**：脚本只检查，不自动 commit/push/修复，不包含发布/部署；有副作用的测试/构建需用户确认后单独运行且不得修改受跟踪文件；不得因脚本 FAIL 使用 `--no-verify` 或跳过检查。

## Agent 记忆（`.memory/`）

本项目使用仓库内 agent 记忆，写入权限按上方所选等级执行（默认 L2），并在 `opencode.json`（或 `opencode.jsonc` / `.opencode/opencode.json(c)`，后者优先级更高）中设置 `"compaction": {"auto": false}` 禁用 OpenCode 自动压缩、由 `permissions` 拒绝 `git push`（已有配置时只合并这些字段，不覆盖其他设置）。约定：

- **写入授权**：用户显式 `/remember`、`/checkpoint`、`/recap` 始终允许写入；L2 下 AI 只能自动写入 `state/current.md`、`state/open-issues.md`、`state/pending.md`（草稿）、已验证结论的 `devlog/` 与 `handoffs/`，`decisions/`、`incidents/`、`rules.md` 正式条目需用户确认或显式命令；L3 下可按路由自动写入全部类型。子代理不直接写 `.memory/`，由主代理在授权范围内汇总写入。
- **指令加载**：OpenCode 会自动发现并加载根目录 `AGENTS.md`；不要在 `opencode.json` 的 `instructions` 中重复列出它，也不要复制到 agent 的 `system`（非空 `system` 会替换基础提示词）。若按需拆分至 `docs/agents/`（模板目标项目为 `doc/agents/`），OpenCode 不会自动加载切片：根索引是加载条件的唯一路由源，命中条件时须读取切片；切片与根 `AGENTS.md` 同权威（高于 `.memory/` 记录与摘要），不得把切片加入 `instructions`；「记忆写入权限」与「不可破坏的不变量」始终保留在根文件。
- **版本标记**：`.memory/VERSION` 记录 `memory_schema`（记忆格式/兼容版本）与 `template_release`（模板来源版本，以该文件为准）；`/memory-audit` 检查其存在、格式、支持范围与关键结构。升级记忆系统前先核对版本标记与 `docs/upgrading-memory-system.md`，不自动迁移或重写历史记忆。
- **可用命令**（`.opencode/commands/`）：`/recap`（固化当前会话为 `handoffs/` 交接文档并更新索引/状态）、`/resume`（读取交接/状态/相关事故并核对 git 后**只汇报**，用户确认后再继续）、`/remember`（随手固化一条结论、规则/死路或事故记录）、`/checkpoint`（只覆写 `state/current.md`「当前焦点」的轻量快照）、`/memory-audit`（审计记忆库）、`/commit`（原子拆分提交，不 push）；可选 `/agents-md-slice [<AGENTS.md 绝对路径>]`（大型 `AGENTS.md` 低频详情无损切片到目标目录 `docs/agents/`，根保留常驻核心与按需索引，先确认后执行、重跑默认 no-op）、`/template-localization [<目标层级根目录绝对路径>]`（模板安装/升级对齐后按项目实际事实具体化路径/命令/工具与基线，删除/折叠需逐项确认，不修改安全红线；根自举副本带维护仓库保护）。
- **隐藏目录**：`.memory/` 与 `.opencode/` 以点开头，属于隐藏目录。`rg` 默认跳过隐藏目录，且 `rg --hidden` 仍受 `.gitignore`/`.git/info/exclude` 影响；搜索记忆推荐 `rg --hidden --no-ignore -n "关键字" .memory`。PowerShell 列目录用 `Get-ChildItem -Force`；内置 `glob` 需开启 `hidden`。不要因为普通搜索没有结果就判定记忆或命令不存在。
- **工具链**：`opencode-cli`（或标准安装的 `opencode`）、`rg`、`markdownlint-cli2`、`lychee`、`betterleaks`（可选安全增强，泄露扫描）、`yq`、`glow`、`delta`、`fzf` 等 AI/记忆工作流工具的用途、恢复与配置要点见 `docs/ai-development-workflow.md`「工具链与环境恢复」；环境验收按根目录 `ENVIRONMENT_CHECKLIST.md`（只检查、不修复；先读执行规则并只执行当前操作系统章节）；会话启动/收尾默认检查见「会话启动/收尾检查」。
- **冷启动与渐进式读取**：会话开始只读 `.memory/state/current.md`、`.memory/state/verify.md`、`.memory/state/open-issues.md`、`.memory/state/pending.md` 的未处理条目摘要（不得当作事实引用，相关任务才展开详情）、`.memory/index.md` 与 `.memory/rules.md` 顶部「索引」表；有对应交接文档时用 `/resume <路径或 task>` 或直接 `@` 该文件；**不要默认加载整个 `.memory/` 或 `.memory/archive/`**。需要背景时按 `index.md`/`cues`/检索定位，每次最多加载 1–3 条相关详情（复杂调查可按 scope 适度放宽），并注明来源文件；涉及排障/事故时再读相关 active incident（`.memory/incidents/README.md` 与事故文件）；Cold 归档只按需查 `.memory/archive/INDEX.md` 或 `rg .memory/archive`，不要误采信已归档/失效条目。冷启动读取完成后，默认按「会话启动/收尾检查」运行项目本地化 `session-check` 脚本（缺失则用最小命令兜底）。
- **按路径预检**：修改某个文件/目录前，先检索记忆中引用该路径的内容（如 `rg --hidden --no-ignore -n "<路径>" .memory`），优先查看相关的 `rules.md` 条目、决策与事故，避免重踩已知坑；`refs` 至少包含涉及的项目内文件路径；命中 `archive/` 或 `status: invalidated/superseded` 的条目只作历史参考，不得当作现行约束；没有命中时不加载无关记忆。
- **信任层级与预算**：`AGENTS.md` 人工确认的不变量为操作权威；若根 `AGENTS.md` 已按需拆分，其索引指向的切片与根同权威（按需加载、不得仅凭摘要推断）；`decisions/`、`rules.md` 在 `status: accepted/active` 且 scope/evidence 仍匹配时范围内可信；`status: needs_review` 的决策/规则不得直接作为现行约束，先按 `reopen_when`/证据复核并标注「需复验」；`devlog/`、`incidents/` 是证据记录；`state/current.md`、`handoffs/`、`open-issues.md` 是低信任工作快照，必须用 git/代码/测试核对；`state/pending.md` 是未确认草稿，最低信任、不得作为事实引用；`index.md`、`archive/INDEX.md` 仅导航，索引与文件冲突时索引错。遵守 `.memory/README.md`「大小预算」（行数按非空行计，忽略空行；**软预警而非硬失败**）：`AGENTS.md` ≤200 非空行、`state/current.md` ≤40 非空行、`state/verify.md` ≤80 非空行、`state/open-issues.md`/`state/pending.md` ≤60 非空行、`index.md`/`archive/INDEX.md` ≤200 非空行（`index.md` 决策表 >80 行触发按主题拆分/局部索引）、`rules.md` 顶部索引 ≤50 非空行、单份 handoff ≤150 非空行；超出时优先用 `/agents-md-slice` 无损拆分、摘要化/归档而不是停止记录，不删除项目不变量与仓库地图；切片不设强制预算但审计/命令报告根+切片总指标；必要例外记录 `INFO`/原因；`/template-localization` 可选基线小节（≤12 非空行）保存在 `state/verify.md`。
- **会话结束或切换任务前**：按写入权限等级处理——L2/L3 可在触发点自动执行等效 `/recap` 固化交接并汇报；L0/L1 只提醒用户或等待用户确认。写入时按下方路由更新 devlog（如有新结论）、任务交接、决策/规则（按等级）与未决问题，并遵守硬边界。
- **任务模型（单一方案）**：所有任务用唯一 `task: <slug>` 标识；**每个 `(task, branch, worktree)` 现场最多只有一份 `status: active` 的 handoff，它就是该现场任务的当前状态**。同一现场再次 `/recap` 时，新 handoff 标 `active`，旧 handoff 标 `status: superseded` + `superseded-by`（不删除）；不同 branch/worktree 可各有 active handoff，同一 task 多现场冲突由用户确认裁决。handoff 状态支持 `active`/`superseded`/`done`/`abandoned`；轻任务一份简短交接即可；重任务/并行任务用同结构多份交接。`state/current.md` 只保留「项目现状」和「当前焦点」指针，不复制任务细节。
- **写入决策门（Writeback Gate）**：写任何持久记忆前先回答：①未来 agent 会因此改变什么行为？②适用条件与范围是什么（何时不适用）？③证据/来源是什么？④已有权威记录在哪里（先查重，优先更新或 `supersede`，同一结论只保留一个权威落点）？没有长期价值、重复或可由 Git/代码直接推导的内容不写。结果映射：无价值 → `skip`；修改已有结论 → 更新或 `supersede`；决策 → `decisions/`；未确认候选 → `state/pending.md`（`<type>` + `proposal_status: pending` + 独立 `evidence_source`，不得写成事实）；可复用规则/死路 → `rules.md`；未决项 → `open-issues.md`；达标事故 → `incidents/`；会话状态 → `handoffs/`/`current.md`。
- **来源标签与复发门槛**：证据标注来源标签：`[stated]`（用户明确说）、`[observed]`（工具/代码/日志/测试观察到）、`[inferred]`（推断）、`[suggested]`（未确认建议）；**不把推断写成事实，不把 `[inferred]`/`[suggested]` 洗白为 `[observed]`/`[stated]`；pending 草稿不得直接作为权威引用**。`[inferred]` 经验要成为长期规则/决策，需 **3+ 独立信号且跨 2+ 会话**或用户明确确认；失败教训写成可复核的事实数据（“当 X 发生时，Y 曾失败/修复过，条件为 …”），不写无条件命令。**冲突处理**：不按新旧决定，先比较范围/证据/例外；未验证矛盾保留已接受规则、报告并询问后再改权威记录；永久替换用 `supersedes`/`superseded-by` 保留历史。
- **记忆写入路由**（按写入权限等级授权执行）：先读相关文件避免重复。
  - 技术决策/取舍 → 按 `.memory/decisions/TEMPLATE.md` 新建 `.memory/decisions/YYYY/MM/YYYYMMDD-<slug>.md`（含 `scope`、`last_verified`、`cues`、`refs`（至少含涉及文件路径）、证据与来源标签），并更新 `.memory/index.md` 决策表（L2 正式条目需用户确认或显式命令；未确认候选写 `state/pending.md`；L3 可自动）；被推翻时标 `status: superseded` + `superseded-by`，不删除旧决策。
  - 可复用规则/踩坑/死路 → 更新 `.memory/rules.md` 顶部索引表与详情条目（`R-YYYYMMDD-<slug>`，含状态 active/needs_review/invalidated/superseded、范围、触发症状、规则事实、证据标签、最后验证、必填 reopen_when、cues；可选 error_signature/env_snapshot/失效说明；失效保留不删；L2 正式新增/修改需用户确认或显式命令，候选写 `state/pending.md`；L3 可自动）。
  - 已验证进度/修复/踩坑/验证证据 → 按 `.memory/devlog/TEMPLATE.md` 新建单主题 `.memory/devlog/YYYY/MM/YYYYMMDD-<slug>.md`（frontmatter 含 `date`、`title`、`status`、`last_verified`、`task`、`cues`、`refs`（至少含涉及文件路径）；`status` 为 active/superseded；不覆写，冲突加 `-2` 等后缀）。
  - 事故/故障案件 → 仅在满足 `.memory/incidents/README.md` 建案标准时按等级处理（L1 需用户确认，L2 正式条目需用户确认或显式命令、未确认候选写 `state/pending.md`，L3 可自动），按 `.memory/incidents/TEMPLATE.md` 新建/更新 `.memory/incidents/YYYY/MM/YYYYMMDD-<slug>.md`（含 scope/last_verified/cues/refs/error_signature/reopen_when/来源标签，区分临时止血与根治）；普通 debug 不建 incident，写 devlog 的排障证据、rules.md 或 handoff。
  - 未决问题/文档漂移 → `.memory/state/open-issues.md`（先查重）。
  - 未确认候选/待确认事项 → `.memory/state/pending.md`（条目带 `<type>`（decision/rule/incident/open-issue）、`proposal_status: pending`、独立的 `evidence_source`（`[stated]`/`[observed]`/`[inferred]`/`[suggested]`，不得因提升洗白）、创建日期、范围/条件、证据/依据、建议落点；用户确认后由 `/remember` 或 `/recap` 提升到正式文件，条目改为 `[x] 已提升 → <路径>（确认人/日期）` 保留确认痕迹，不得直接抹掉；已处理条目可由 `/memory-audit` 归档；预算 ≤60 行，超限/积压提醒用户批量处理，不得静默删除）。
  - 当前方向/焦点变化 → 覆写 `.memory/state/current.md` 的「当前焦点」（task、活动交接指针、一句话摘要）并刷新日期。
  - 会话交接 → `/recap` 生成 `.memory/handoffs/YYYY/MM/YYYYMMDD-<slug>.md`（结构参考 `handoffs/TEMPLATE.md`，`status` 支持 `active`/`superseded`/`done`/`abandoned`，`branch`/`worktree` 区分并行现场；同一 `(task, branch, worktree)` 现场才 supersede 旧 active；不覆写旧文件）；任务完成/放弃由用户确认后标 `done`/`abandoned` 并移出活动表。
  - Cold 归档 → 仅用户确认后将冷记录按 `.memory/archive/README.md` 移入 `.memory/archive/` 并登记 `archive/INDEX.md`（原文保留不删，更新 `superseded` 链/活动索引）。
  - 只写事实和有依据的判断，不确定项标注「待验证」。
- **不变量维护**：项目不变量只在 `AGENTS.md`「不可破坏的不变量」维护一份并同步权威文档/测试；`.memory/state/verify.md` 只保留工作流检查清单、不变量链接与最小检查命令，不重复维护全文。
- **触发点（按等级行动）**：以下时机是记忆动作触发点——上下文接近 70%–80% 或会话将结束；任务完成或切换任务前；每排除一个高概率假设；执行破坏性/长耗时命令前；连续 3–5 条命令无新结论；发现值得留存的决策或异常。L2/L3 按等级自动执行允许范围内的动作并汇报；L0/L1 只提醒或提议。长输出先重定向到临时文件（如被 `.gitignore` 忽略的 `tmp/` 或系统临时目录），写入时只记路径、退出码与关键片段。
- **最小证据切片**：排障/复现时允许记录复现命令、退出码、关键报错首行/栈帧（≤20 行且已脱敏）、原始日志路径、当前假设、已排除方案与依据；不要粘贴大段日志或完整代码。
- **不写什么**：密钥、token、私钥、真实凭据、带查询参数的敏感 URL、大段日志或完整代码、与项目无关的个人特质/价值观评价；Git/代码可直接推导的事实（目录结构、命令等以代码/权威文档为准）；`.memory/` 不能覆盖项目权威规格/代码事实。
- **禁用自动压缩的代价与兜底**：接近上下文上限时应按权限等级固化记忆并新开会话（L2/L3 可自动 `recap`，L0/L1 由用户触发/确认）；若来不及 `/recap`，触发 `/checkpoint` 保存当前焦点，或新会话从 `git status`/`git diff` + `state/current.md` 重建现场后再补记；应急可用手动 compaction。详见 `.memory/README.md`。

## 提交规范（`/commit`）

> **运行期直接执行本文件已声明的提交规范，不探测历史提交风格。** 本项目提交约定已在适配阶段确认：Conventional Commits 英文类型前缀（`feat:`/`fix:`/`docs:`/`chore:`/`refactor:`/`test:`/`build:`/`ci:`/`perf:`，可选 `(scope)`）+ 简体中文主题与正文（与仓库既有提交一致）。

- **提交格式**：主题简练（建议 ≤72 字符）、用动宾/祈使短语、结尾不加句号；一句话能说清则不写正文；需要时正文说明「为什么/影响面/注意事项」，不复述 diff。不加署名、生成器水印或无关 emoji，不伪造作者信息。若未来约定变化，在适配/变更时更新本节即可。
- **原子拆分**：按逻辑主题拆分提交，每个提交完整且可独立说明；同主题多文件合并，无关主题分开。
- **暂存前检查**：只显式 `git add <明确路径>`，禁用 `git add -A`/`git add .`；不触碰用户未要求提交的改动，无法区分先询问；同一文件混有多个无关主题且无法安全拆分时不要交互式 `git add -p`，保留在同一提交并在正文说明或先询问。
- **不提交**：密钥、token、私钥、真实凭据、构建产物、临时文件、生成的大体积无关文件；暂存后检查 `git diff --cached --stat` 与 `git diff --cached`，发现敏感内容停止并报告，不要打印敏感内容。
- **泄露扫描（可选）**：已安装 `betterleaks` 时，提交前须确认暂存区经过泄露扫描——若项目已有本地化 `session-check` 脚本，默认由其覆盖；否则，或在需要单独补扫时，提交前（暂存后）按 `docs/ai-development-workflow.md` 第 10.4 节扫描暂存区。脚本因 `no staged changes` 返回 `SKIP` 后又暂存/改动 index 须重跑或补扫；退出码 `1` 停止并只报告文件/行号/规则 ID，退出码 `2` 报告工具错误；可接受字串须由用户确认后按第 10.4 节最小范围处理，不自行添加忽略标记或改写历史。
- **提交前验证**：提交前（`git add` 暂存后、`git commit` 前）默认先运行项目本地化会话检查脚本（若存在，见「会话启动/收尾检查」，并确认脚本覆盖当前暂存区）；无脚本或脚本未覆盖/跳过必需项时运行项目最小相关检查（测试/lint/构建，以项目约定为准；已安装 `betterleaks` 时泄露扫描放在 `markdownlint-cli2` 等质量检查之前）。门禁遇到 `FAIL` 一律停止并报告，不得以“仅汇报”继续提交，不使用 `--no-verify` 绕过 hooks。
- **Git 边界**：只提交当前任务相关改动，不 `git push`（项目 `opencode.json` 的 `permissions` 已拒绝）、不 `git commit --amend`、不 `reset`/`restore`/`checkout`/`rebase`、不改写历史；没有可提交内容时直接说明并停止。
- **提交后核对**：用 `git log -1 --stat`（多个提交逐个列出）与 `git status --short` 核对，报告每个提交的短 hash、主题、涉及文件数量及仍未提交的改动。
- **与 `/recap` 的推荐顺序**：代码改动先 `/commit`，再固化交接（用户触发 `/recap`，或在 L2/L3 下由 agent 自动执行），最后 `/commit` 提交记忆文件（`/recap` 本身不提交 git）。

## 项目速览

`vibecoding-startup` 是面向 OpenCode（V2）的 vibe coding 工作区启动模板仓库：把仓库内可配置写入权限的 agent 记忆（`.memory/`）、项目命令（`.opencode/commands/`）、提交规范、环境检查清单与操作指南做成可复制到任意项目的 `template/` 产物。

- 核心产物：`template/`（直接复制/合并到目标项目根目录的模板）。
- 设计源与维护者文档：`docs/`（完整设计哲学 `memory-system-design-philosophy.md`、目标项目适配提示词 `adapt-to-project.md`、本仓库运行用的 `ai-development-workflow.md`）。
- 本仓库自举配置：根 `AGENTS.md`、`.memory/`、`.opencode/commands/`、`opencode.json`、`.markdownlint-cli2.jsonc`、`.betterleaksignore`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`。
- 本仓库无编程语言运行时/构建系统；核心工作是维护 Markdown 模板、命令与文档，并验证其结构与链接。

## 不可破坏的不变量

- **产物/设计源边界**：`template/` 必须是无需上游设计哲学文档即可运行的自包含产物；完整设计哲学只保存在 `docs/memory-system-design-philosophy.md`（模板维护者参考），不复制进 `template/`，也不在 `template/` 中放哲学路径/链接。
- **根与模板记忆隔离**：根 `.memory/` 是本模板仓库自身的维护者记忆；`template/.memory/` 是给目标项目的空白骨架（含项目占位注释），不得把根记忆写入/复制进模板骨架。
- **模板不绑定项目技术栈**：通用模板内容不得假设特定语言、框架或目录结构；项目特定内容只能用项目占位注释，由目标项目适配时填写。
- **语言约定**：面向用户与 agent 的模板/文档/命令内容优先使用简体中文；YAML 字段名、命令/路径标识符按约定保留英文。
- **只读环境检查**：`ENVIRONMENT_CHECKLIST.md` 只检查不修复；核心必需工具缺失为 `FAIL`，质量/安全增强/可选工具缺失为 `INFO`；已安装 `betterleaks` 时扫描错误或命中疑似泄漏按清单记 `FAIL`，只报告位置并提示处理，不自行修复。
- **记忆管理**：模板内规则遵循 `.memory/README.md` 写入权限（默认 L2）、写入决策门、来源标签不洗白、历史不可静默删除（合规受控擦除例外）、冷热归档与大小预算；根记忆按同一规则维护。

## 环境与常用命令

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

## 仓库地图

| 路径 | 作用 | 修改注意 |
|---|---|---|
| `README.md` | 模板仓库使用说明、复制清单与设计约定 | 修改模板行为后同步更新目录树、复制步骤与通用设计约定 |
| `docs/memory-system-design-philosophy.md` | 设计哲学源文档（维护者参考，不随模板分发） | 不复制到 `template/`；变更哲学后同步根 `.memory` 决策/规则与模板内自包含要点 |
| `docs/adapt-to-project.md` | 交给目标项目 agent 的适配提示词 | 与模板占位、命令、检查清单保持一致 |
| `docs/agents-md-slice.md` | `/agents-md-slice` 功能设计文档（维护者参考，不随模板分发） | 与模板/根命令、工作流文档、预算/审计集成同步；不复制到 `template/` |
| `docs/ai-development-workflow.md` | 本仓库自举使用的操作指南 | 由模板指南适配路径（`docs/`）而来，与根 `AGENTS.md`/`.memory` 同步 |
| `docs/template-localization.md` | `/template-localization` 功能设计文档（维护者参考，不随模板分发） | 与模板/根命令、工作流文档、基线/审计集成同步；不复制到 `template/` |
| `docs/memory-audit-snippets.md` | 可选只读机械审计片段 | 与 `template/doc/memory-audit-snippets.md` 保持同步；不替代 `/memory-audit` 语义审查 |
| `template/` | 分发产物的唯一源头（目标项目根目录布局） | 保持自包含、无根记忆/设计源路径、简体中文优先；只在预期位置写项目占位注释，不写入项目事实 |
| `template/.memory/` | 目标项目记忆骨架与模板 | 修改模板规则时同步根 `.memory/README.md` 与根决策记录 |
| `template/.opencode/commands/` | 目标项目 8 个命令模板（6 核心 + 2 可选：`agents-md-slice`、`template-localization`） | 与根 `.opencode/commands/` 同步（根用于自举；根自举副本含维护仓库保护与 `docs/` 路径差异） |
| `.memory/` | 本模板仓库维护者记忆（非模板产物） | 不放项目占位注释；记录模板设计决策、规则、devlog、handoff |
| `.opencode/commands/`、`opencode.json` | 本仓库自举运行配置 | 与 `template/` 对应文件保持一致 |
| `ENVIRONMENT_CHECKLIST.md` | 本仓库自举环境检查清单 | 根检查项指向 `docs/ai-development-workflow.md`；模板内版本仍指向目标项目的 `doc/` |
| `.markdownlint-cli2.jsonc` | 本仓库 Markdown lint 配置 | 与 `template/.markdownlint-cli2.jsonc` 保持一致 |
| `.betterleaksignore` | 本仓库 Betterleaks 精确值指纹忽略列表（仅注释基线） | 与 `template/.betterleaksignore` 保持一致；不写真实凭据或原值 |
| `scripts/session-check.ps1` | 本仓库自举会话启动/收尾一键检查脚本（只读，可选工具缺失 SKIP） | 与 `template/scripts/session-check.ps1` 同步适配（`docs/` vs `doc/` 等路径差异）；不自动 commit/push/修复 |
| `template/scripts/session-check.ps1` | 目标项目会话启动/收尾参考脚本（PowerShell 7+） | 保持通用、可裁剪，不绑定项目技术栈；说明见工作流第 5.4 节 |

## 文档导航与权威顺序

1. 现行事实以仓库文件、`git log` 与验证命令输出为准。
2. 模板行为与约束以 `template/AGENTS.md`、`template/.memory/README.md`、`template/doc/ai-development-workflow.md` 与 `template/ENVIRONMENT_CHECKLIST.md` 为准。
3. 模板仓库自身工作流以根 `AGENTS.md`、`.memory/README.md`、`docs/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md` 为准。
4. 设计背景与取舍参考 `docs/memory-system-design-philosophy.md`、根 `.memory/decisions/` 与 `docs/adapt-to-project.md`；历史设计文档和 `.memory/` 不能覆盖当前代码/权威文档。
5. 模板内文档提到 `doc/...` 是目标项目部署后的路径约定；本模板仓库根使用 `docs/`（避免与 `template/doc/` 混淆），不得在根创建重复的 `doc/`。

## 常见任务入口

| 任务 | 主要修改 | 需同步/验证 |
|---|---|---|
| 修改记忆系统规则/模板 | `template/.memory/**`、`template/AGENTS.md`、`template/.opencode/commands/**` | 根 `.memory/README.md`、根 `.opencode/commands/`、根 `AGENTS.md`、`docs/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md`；写入或更新根 `.memory` 决策/规则 |
| 修改设计哲学/边界 | `docs/memory-system-design-philosophy.md`、根 `.memory/decisions/` | 不复制到 `template/`；检查模板内自包含要点/上游提示仍足够 |
| 修改模板使用说明/适配步骤 | `README.md`、`docs/adapt-to-project.md` | 核对 `template/` 目录树、占位检索与复制清单 |
| 修改命令模板 | `template/.opencode/commands/**` | 同步根 `.opencode/commands/**`；检查 frontmatter 与 `$ARGUMENTS` |
| 修改 lint/环境配置 | `.markdownlint-cli2.jsonc`、`ENVIRONMENT_CHECKLIST.md` | 同步 `template/` 对应配置并运行验证 |
| 会话收尾/切换任务/提交前 | 默认先运行项目本地化 `scripts/session-check.ps1`（若存在；结果处理见「会话启动/收尾检查」） | 记录 `PASS`/`FAIL`/`SKIP`（`SKIP` 说明原因、普通收尾 `FAIL` 处理或明确报告）；提交前须在 `git add` 暂存后确认暂存区 `PASS` 且 `FAIL` 停止，再按主题 `/commit` 或 `/recap` |

## 测试与编码约定

- 无代码单元测试；验证依靠 Markdown lint、离线链接检查、占位/边界检索与手工审查。
- 文档/命令/模板正文使用简体中文；YAML 键名、命令名、路径与占位符（项目占位注释、`YYYY`、`<slug>` 等）按既有格式。
- 修改模板或规则后必须运行 `markdownlint-cli2`、`lychee --offline`（改动涉及链接时）、占位/边界检索，并核对 `git diff`；若已安装 `betterleaks`，在 `markdownlint-cli2` 之前运行泄露扫描（命令见「环境与常用命令」）。
- 提交遵循 `AGENTS.md`「提交规范（`/commit`）」：沿用既有 Conventional Commits + 简体中文风格、按主题拆分、显式暂存相关路径、不 push；提交前运行最小相关验证。
- 重要模板设计决定按 `.memory/README.md` 写入决策/规则；会话结束或切换任务前按写入权限等级 `/recap` 固化交接。
