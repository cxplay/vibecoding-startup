# `/template-localization` 功能设计

> 状态：已实现（模板 1.6.0，`memory_schema` 保持 1.0.0）。
>
> 实现位置：`template/.opencode/commands/template-localization.md`（模板分发副本，默认路径 `doc/`）、`.opencode/commands/template-localization.md`（本维护仓库自举副本，默认路径 `docs/`，带维护仓库保护模式）。
>
> 本文为模板仓库维护者参考的功能设计文档，不随 `template/` 分发。

## 1. 背景与定位

### 1.1 问题

- 模板为兼容所有目标项目，保留大量防御性探测、可选分支与通用回退：如「若项目已本地化 `scripts/session-check.ps1`（其他 shell 可等价实现）」「若已安装 `betterleaks`」「缺失时回退 `state/verify.md` 最小命令」「PowerShell 参考或 bash/zsh/make」「`doc/` 可按项目调整」「可选精简版/按需切片」等。
- 项目安装完成并适配、或完成升级对齐后，已具备明确的项目事实：OS/Shell、文档目录、脚本路径、已安装/必需工具、构建/测试/lint 命令、单/多平台支持、是否采用可选能力等。
- 此时继续按模板原文做防御性探测与回退，会增加上下文与工具调用成本、降低执行确定性。`/template-localization` 用于由用户显式触发，按目标项目层级实际事实把泛化模板内容具体化/收窄，并维护可重跑的本地化基线。

### 1.2 三段式职责边界

| 阶段/入口 | 职责 | 不做什么 |
|---|---|---|
| `adapt-to-project`（目标项目适配提示词） | 初次填空：清理占位、选 L0–L3、一次性确定提交规范、建立最小可用脚本/lint/忽略基线 | 不重写通用规则正文，不做升级后的收窄 |
| `upgrading-memory-system`（升级对齐） | 按合并矩阵合入上游变更、保留项目定制、更新 `.memory/VERSION`、记录升级决策 | 不自动链式执行本地化 |
| `/template-localization`（本命令） | 仓库内可重跑的「去泛化/收窄」：具体化路径/命令/脚本/工具分级，经确认收窄可选分支，维护本地化基线 | 不替代适配/升级，不做通用文档自由改写器 |

- 适配/升级文档只在收尾建议运行本命令（不自动执行）；升级合并后 `template_release` 前进或引入新章节/命令时提示做增量本地化。
- 目标项目没有随模板分发的 `adapt-to-project.md`/`upgrading-memory-system.md`，因此该命令必须自带完整流程、自包含可运行。

### 1.3 目标与非目标

目标：

1. 基于项目实际证据识别模板中的通用/防御性/占位内容；
2. 将可确定部分具体化为项目实际路径、命令、工具状态、平台/Shell 与检查范围；
3. 经用户确认后收窄/移除不适用分支，或采用「标注不适用」而不是硬删；
4. 保留项目既有定制、不可破坏的不变量、安全门禁与用户选择的记忆写入权限；
5. 维护轻量本地化基线记录，使升级/重跑能确定性地识别漂移并保留本地化选择；
6. 重复运行幂等：已本地化项目只做检查/漂移提示，不反复删减。

非目标：

- 不替代适配或升级本身，不做有损改写安全规则的「通用自由改写器」；
- 不修改业务代码、构建/发布配置、依赖、协议/schema/公开 API；
- 不改变用户选择的记忆写入权限等级，不删除安全硬边界、不变量、提交/会话检查门禁；
- 不自动 commit/push，不改写历史记忆/归档；
- 不做程序化安装器或自动探测脚本；核心是项目 agent 基于证据与用户确认的编辑工作流。

## 2. 使用时机与触发

- 显式命令：`/template-localization [<目标项目层级根目录绝对路径>] [范围或补充说明]`。
  - 未提供路径：处理当前项目/工作区顶层（仓库根；无 git 时为当前工作目录）；
  - 提供路径：**只处理该指定层级**的项目模板本地化，不递归扫描父/子/兄弟层级，不自动处理嵌套 `AGENTS.md`；
  - 支持绝对路径（Windows 盘符/UNC、Unix 绝对路径、带空格引号）与仓库根相对路径；无法区分路径与补充说明时询问；单次只允许一个目标层级。
- 典型时机：模板安装并完成占位填充后；模板升级合并对齐完成后；项目工具链/OS/文档结构发生明显变化、旧本地化假设失效时。
- 触发边界：只有用户显式运行命令才执行改写；`/memory-audit` 只基于基线做确定性 `INFO` 漂移提示（比较 `base_template_release` 与 `.memory/VERSION` 的 `template_release`），不自动改写。
- 参数不是确认；`--force`、「直接执行」「跳过确认」不生效，一律先出方案等待确认。

## 3. 核心原则

1. **证据优先与证据分级**：
   - **仓库证据**：CI 配置、`Dockerfile`、`Makefile`、脚本、`CONTRIBUTING.md`、项目文档、配置文件、已提交脚本等；
   - **本机观察 `[observed]`**：当前会话 OS、Shell、`Get-Command`/工具是否存在；
   - 本机观察**不得单独作为**删除平台章节、移除必需检查或去掉 `-Optional` 的依据；项目单/多平台及工具必需性必须由仓库证据支持并经用户确认；不确定或多平台/多环境时保留回退。
2. **项目约定优先于模板默认**：已有项目规范/命令/目录/提交约定不得被模板默认覆盖。
3. **默认保守**：默认只做「具体化」；裁剪整章/整文件/删除可选内容必须逐项列出并经用户明确确认；优先「标注不适用/折叠说明」而非硬删。
4. **安全核心不可本地化掉（红线）**：见第 4 节。
5. **先方案后修改**：方案列出关键段落旧→新原文、证据、保留/具体化/收窄/移除清单与待用户决定项，输出后结束本轮等待确认；拒绝零改动。
6. **安全执行**：确认后写入前校验 SHA-256 指纹（无工具时才弱校验）；快照所有拟修改与拟删除的既有文件到仓库外/目标外唯一临时目录并记录 manifest 与新建文件清单；失败全量恢复并删除新建文件/本次新建空目录；不自动 commit/push。
7. **幂等与可回归**：已本地化项目重跑默认只读检查；只在模板升级、项目事实变化或局部范围变化时提出增量方案。
8. **子代理自足**：`subagent: false`，子代理不运行本命令、不直接写 `.memory/`；本地化后的 `AGENTS.md` 必须对无会话历史的全新子代理自足。

## 4. 本地化力度、红线与文件边界

### 4.1 三分动作

- **必须保留（红线）**：
  - `AGENTS.md`「记忆写入权限」（L0–L3 与所有等级硬边界）、「不可破坏的不变量」、提交核心门禁（显式 `git add`、暂存后检查、Betterleaks `PASS`、门禁 `FAIL` 停止、不 `push`/`--amend`/`reset`/`restore`/`checkout`/`rebase`/`--no-verify`）；
  - `session-check` 只读边界、`PASS`/`FAIL`/`SKIP` 与 `0`/`1` 退出码语义、`-StagedOnly`/`-SummaryOnly`、Betterleaks 直接管道规则（不加 `2>&1`，不先捕获到变量再重放）与硬参数（`--redact --no-banner --log-level warn --validate=false --analyze=false`）、禁止扫描 `.`/禁止 `-v`/`-a`；
  - `lychee` 档案排除规则（`.memory/archive` 为预期例外，不改写归档修链接）；历史记忆/归档/已完成或被取代 handoff 不可改写；
  - `.memory/README.md` 写入决策门、来源标签、预算规则；`.memory/VERSION`；`记忆写入权限` 语义；项目既有自定约定；
  - **核心 6 个命令禁删**：`recap.md`、`resume.md`、`remember.md`、`checkpoint.md`、`memory-audit.md`、`commit.md`；不得削弱/删除 `template-localization.md` 自身的红线、保护模式、TOCTOU 与回滚语义（确要删除可选 `template-localization.md` 命令本身须另行确认）。
- **默认具体化**：
  - 脚本路径与调用命令、`doc/` → 项目实际文档目录、`opencode` vs `opencode-cli`、已知工具必需/可选分级（须用户确认必需性）；
  - 活动 `lychee`/占位检索/泄露扫描路径按项目实际补全；
  - 清理已填写的占位与「适配时确认」过渡提示；固定提交规范（运行期不探测历史）；
  - 更新命令文件中已知路径/脚本/工具分支（`commit.md` 保持触发句不膨胀；`memory-audit.md` 谨慎避免遗漏未来审计项）。
- **仅逐项明确确认后移除/折叠**：
  - `ENVIRONMENT_CHECKLIST.md` 不适用 OS 章节：优先折叠/标注「不适用（YYYY-MM-DD 排除，如需恢复见上游模板）」，硬删需逐章确认；
  - 未使用的**可选**命令/文档章节（如 `/agents-md-slice`）；核心 6 命令禁删；删除须同步全部命令计数引用（README、C03/W03/L03/M03、`AGENTS.md`、`.memory/README.md`、工作流文档、`state/verify.md`、`session-check` 活动/扫描列表等）；
  - 模板中纯面向未适配新项目的过渡说明可确认后折叠为链接。

### 4.2 文件权限与只读红线

| 文件/路径 | 权限 | 约束 |
|---|---|---|
| `opencode.json(c)` / `.opencode/opencode.json(c)` | 只读红线 | 仅只读核对生效路径并具体化文档措辞；不改 `compaction`/`permissions`/MCP/模型配置 |
| `.betterleaksignore` | 只读红线 | 禁止本命令增删；可接受字串仍按工作流 10.4 由用户确认处理 |
| `.memory/VERSION` | 只读红线 | 仅读取与基线 `base_template_release` 对比；禁止改版本号 |
| 历史记忆（既有 `decisions/`、`devlog/`、`incidents/`、`handoffs/`、`archive/`） | 只读红线 | 禁止改写、移动、归档、删除 |
| `.markdownlint-cli2.jsonc` | 默认只读 | 仅明确目录/忽略不匹配且用户确认时做最小 `ignores` 调整；禁止删 `.memory/**/*.md`/`.opencode/commands/*.md` globs 或放宽规则掩盖告警 |
| `AGENTS.md`（或已拆分时对应切片） | 允许具体化（需确认） | 禁止动写入权限等级/硬边界/不变量/提交核心门禁；见 4.3 与 `/agents-md-slice` 协作 |
| `scripts/session-check.*` | 允许本地化（需确认） | 可调路径/工具/`-Optional`/项目检查；不得弱化退出码/只读边界/`-StagedOnly`/Betterleaks 管线与参数 |
| `ENVIRONMENT_CHECKLIST.md` | 允许收窄/标注（需确认） | OS 章节优先折叠标注；删可选命令须同步 C03/W03/L03/M03 等计数 |
| `.opencode/commands/*.md` | 谨慎受控 | 核心 6 命令禁删；`commit.md` 保持触发句不膨胀；可选命令仅确认后删并同步计数 |
| `.memory/README.md`、`doc/ai-development-workflow.md` | 仅最小同步 | 默认不重写规则正文/流程章节；只同步路径、命令表、本地化入口，降低升级冲突 |
| `.memory/state/verify.md` | 允许（逐项确认） | 写入本地化基线、具体检查命令/链接/例外；不在 L2 自动写入白名单，须方案列明并获确认 |
| `.memory/devlog/`、`state/open-issues.md`、`state/pending.md` | 按权限与方案确认 | 本地化记录与原因按第 5 节；遵循 L0–L3 与方案确认规则 |
| 业务代码/构建配置/依赖/协议/schema | 禁止 | 本命令永不修改 |

### 4.3 与 `/agents-md-slice` 及 AGENTS 形态协作

- 首版作用域为目标层级根 `AGENTS.md`；不自动扫描/修改嵌套 `AGENTS.md`。
- 若目标 `AGENTS.md` 存在 `<!-- agents-md-slice:index -->` 或按需加载索引：从索引解析实际切片目录与路径，需要本地化的内容在对应切片编辑，并**同步检查/更新目标 `AGENTS.md` 存根逐字摘录与索引链接**（被非归档 `.memory/` 或活动文档引用的同名存根标题不得随意改名，不得用自由摘要替代逐字摘录）；不把切片搬回目标根、不触发拆分/反向合并。
- 若项目已采用精简版 AGENTS：保留其形态，只在其已有章节边界内具体化，不重新引入完整长章节。

## 5. 本地化基线记录

- 不新增 `.memory/` 顶层契约文件或模板哈希 lockfile；基线写入目标层级根目录的 `.memory/`：
  1. 目标层级 `.memory/state/verify.md` 增加可选、**标题 + 11 个单行键（不含标题 ≤11 非空行，总 ≤12 非空行）**的 `## 模板本地化基线（可选）` 小节（示例，每个键独立单行）：
     - `base_template_release: 1.6.0`（取自目标 `.memory/VERSION` 的 `template_release`，仅全量确认时更新；首次未全量先局部运行时写 `none`；升级后 `template_release` 前进可确定性提示漂移）
     - `localized_scope: full` 或 `partial(<范围>)`
     - `os_shell:` / `doc_dir:` / `session_script:`
     - `required_tools:` / `optional_tools:`
     - `agents_mode: full | compact | sliced`
     - `excluded_items:`（如被折叠/标注不适用项、删除的可选命令）
     - `last_localized:`
     - `devlog:`（指向说明性 devlog 路径）
  2. 写入前检查目标 `verify.md` 非空行数，若将超过 80 行软预算须在方案提示摘要化或登记预算例外；
  3. 原因与取舍写入单主题 `devlog/`（结构性决策按等级写 `pending.md` 候选等待确认，不直接提升；**本命令保守约定：即使项目为 L3，也不自动新建/提升正式 `decisions/`/`rules.md`，只写 `pending.md` 候选**）。
- **局部运行语义**：带范围参数的局部本地化在记录中标 `localized_scope: partial(<范围>)`，不得推进全量 `base_template_release`（首次局部写 `base_template_release: none`），除非方案确认其他维度无漂移；下次重跑据此继续增量。
- 目标无 `.memory/` 时跳过基线与记忆记录步骤并在汇报中说明。
- 可选 `/memory-audit` 集成：仅比较 `base_template_release` 与 `.memory/VERSION`（或 `partial`/`none` 状态），输出 `INFO` 建议运行本命令，不自动改写。

## 6. 命令契约

实现文件：`template/.opencode/commands/template-localization.md`、`.opencode/commands/template-localization.md`；frontmatter 使用 `subagent: false`。

### 6.1 目标层级路径与参数

- 目标路径：只把指向 `AGENTS.md` 的独立路径参数识别为目标（绝对路径优先，支持 Windows 盘符/UNC、Unix 绝对路径及带空格引号；也兼容仓库根相对路径）。带「目标目录/替代目录」等说明前缀的目录路径属于补充说明，不能误作目标文件；无法区分时先询问。未提供目标路径时只处理当前项目/工作区顶层（仓库根；无 git 时为当前工作目录）。
- 校验：目标必须存在且可访问、为目录；规范化真实路径（符号链接解析后）必须是用户指定层级本身并作为后续边界锚点；不得为文件，不得位于 `.git/`、`.memory/`、`.opencode/` 内部；目标层级应包含模板产物根 `AGENTS.md`（及至少 `.memory/`、`.opencode/commands/`、`scripts/`、`doc/`/`docs/`、`ENVIRONMENT_CHECKLIST.md` 之一）。**被识别为路径的参数不存在/不可访问/非目录时报告并停止，不得静默回退到当前顶层**；缺少模板产物时报告并询问/停止，不向上或向下寻找其他层级。
- 空白骨架：若核心章节普遍仍为 `TODO(project)`、未选定 L0–L3 或未填写不变量/仓库事实，明确建议先完成初始化适配，不在此状态继续本地化。
- 层级隔离：所有模板路径都以目标层级根为基准解析；只读写目标层级内文件，不跨层级混用状态/记忆/命令/文档，不处理父/子/兄弟层级或嵌套 `AGENTS.md`。仓库外独立项目根仅按用户显式绝对路径处理并在方案首行明示；读写严格限定目标根内（拒绝 `..`/符号链接逃逸到目标根外）；验证命令以目标根为工作目录；目标不在 git 仓库时 `git diff --check` 记 `SKIP` 并说明。
- 模板源保护：若目标规范化真实路径等于或位于模板源仓库的 `template/` 分发骨架内（含子路径或符号链接解析后），必须拒绝并说明「模板分发产物不得被单个项目的本地化反向污染」；若目标是模板维护仓库根（含 `template/AGENTS.md` 等完整维护结构且经用户确认），按维护仓库保护模式处理；若检测到疑似维护仓库根结构但用户尚未确认，先询问并停止，不按普通项目直接修改。普通项目即使自带 `template/` 目录，只要不是明确的上游维护仓库根，按普通目标层级处理，不误触发保护。
- 其余参数为范围/说明；参数不是确认；`--force`、「直接执行」「跳过确认」不生效；范围不能越过红线与用户选择项。

### 6.2 方案输出与确认协议

1. 方案输出后结束本轮，不调用任何写工具；只有下一轮用户明确同意已展示方案（目标路径、范围、旧→新原文、拟改/删除文件清单、取舍）才算确认；拒绝零改动；修改范围/路径/取舍时重新输出完整方案并重新确认。
2. 方案必须包含：
   - 首行目标层级规范化绝对路径与范围/模式；证据摘要（逐项区分仓库证据 vs 本机观察，注明来源）；当前/预计拆分或本地化后指标；典型修改任务额外读取成本（若涉及 AGENTS 拆分）；
   - 三类动作清单：红线保留项；默认具体化项（逐项给出关键段落旧原文 → 新原文、目标文件与理由）；需逐项确认的折叠/移除项（影响与同步点）；
   - 待用户决定的取舍（工具是否设为必需、是否单平台、是否折叠/删除可选内容）；
   - 本次将创建/修改/删除的全部文件清单（含所有 `.memory/` 文件）与每文件 SHA-256 指纹（无哈希工具时才退回字节数 + 最后修改时间并标注弱校验）；基线更新计划（`full` / `partial(<范围>)` / 首次局部 `base_template_release: none`；写入前检查 `verify.md` 80 行预算）；
   - 已有未提交改动时提示用户，并以当前工作区文件快照为基准（不用 `git diff` 对 HEAD 代替）；
   - 明确询问是否确认执行。

### 6.3 检测、执行与验证

1. **检测与证据收集**：按 6.1 解析/校验目标；只读取目标层级事实与配置（`AGENTS.md` 及索引切片、`.memory/VERSION`、`state/verify.md`、`.memory/README.md`、工作流文档、`ENVIRONMENT_CHECKLIST.md`、`.opencode/commands/`、`scripts/`、lint/忽略配置、已有基线与 devlog/decision、CI/Dockerfile/Makefile/脚本/文档等仓库证据）；判断模式：未本地化 / 已部分本地化 / 已本地化（只读）/ 升级后新漂移（对比 `base_template_release` 与 `template_release`；`base_template_release: none` 属已部分本地化不视为升级漂移）/ 项目事实变化。**模式为「已本地化（只读）且无新漂移/无范围变化」时直接短路**：输出只读核对报告并结束，不写工具、不更新 `last_localized`、不索要确认。记录执行前既有只读检查基线（已有 `FAIL`/`SKIP`/遗留问题或注明未验证）。检测残留信号（占位 `TODO(project)`、模板注释、通用防御措辞）仅作 `INFO` 线索，不机械删除。
2. **确认后执行**：
   - **TOCTOU 复核**：写入前重新校验所有拟修改/拟删除既有文件的 SHA-256 指纹（或弱校验），确认拟新建路径仍不存在（已存在则中止、不覆盖）；写入/删除前重检目标真实路径与拟新建最近父目录真实路径仍在目标层级根内（防符号链接替换逃逸）；任一不一致中止、不改文件并要求重新出方案。
   - **全量快照**：将拟修改与拟删除的所有既有文件复制到仓库外且目标根之外的唯一系统临时子目录（目标为仓库外独立项目根时同样在目标根与当前工作区仓库之外），manifest 记录相对路径、新建/修改/删除标记、原 SHA-256 与新建文件清单；快照不提交、不进入工作区；仅全部校验通过，或用户明确确认无需保留后删除；失败按第 6.4 节回滚。
   - **按方案编辑（仅目标层级内）**：只修改确认文件；保留项目既有约定/既有本地化定制；保留既有文件 EOL/BOM（尤其 PowerShell 脚本）；不修改业务代码/构建配置/依赖/协议/schema。红线文件与安全门禁按 4.2 保留；`.memory/README.md` 与工作流文档默认只做最小路径/命令表同步；删除/折叠可选内容同步全部计数引用（含 `verify.md` 速查命令、`session-check` 活动/扫描列表）；不改写历史记忆/归档/既有 devlog/decision；`.memory/` 写入权限：任何等级（含 L2）下修改不在自动白名单内的 `.memory/` 文件须方案逐项列明并获用户确认，L0/L1 下所有 `.memory/` 文件逐项确认（L0 默认仅建议），不改变用户选择 L0–L3，不直接提升 pending 候选为正式决策；新建 devlog 须方案清单列明并按已确认方案写入（L2/L3 随已确认方案写入；L0/L1 逐项确认）；若改为其他 shell 实现须保持工作流 5.4 契约并实跑验证。
   - **本地化基线**：目标无 `.memory/` 时跳过基线与记忆记录并说明；否则按第 5 节更新目标 `.memory/state/verify.md`（仅方案列明并确认时）；局部标记 `partial(...)` 不推进全量基线；原因写单主题 devlog（L3 也仅写 `pending.md` 候选）；不自动 commit/push。
3. **验证与汇报**：
   - **安全锚点回归检查**：对比修改前后，`AGENTS.md` 权限等级值未变、关键硬边界/不变量完整、`session-check` 退出码/只读/`-StagedOnly`/Betterleaks 直接管道（不加 `2>&1`、不先捕获变量再重放）与硬参数仍在、`lychee` 仍排除 `.memory/archive/`、历史记忆零改动。
   - **失败判定分两类**：写入异常/安全锚点回归失败/本次改动新引入 `FAIL` → 中止并回滚；执行前既有未修复 `FAIL`/外部工具不可用 → 不宣称全部通过、不越界修复无关问题、不静默删除快照，保留快照路径并汇报对比（既有 vs 新增）交用户决定修复/登记例外/回滚。
   - **引用/存在性/脚本**：本地化后写入的路径/命令/文档真实存在且可执行；路径/计数改动在各处一致；修改 `scripts/session-check.*` 必须实跑；换语言时做语法检查（如 `bash -n`）与可执行权限检查。
   - **验证顺序**：优先目标本地化 `scripts/session-check.*`（优先基线 `session_script` 或现有 `session-check.ps1`，存在时）；缺失/未覆盖当前改动时按顺序补跑：`betterleaks fs`（若已安装，未安装 `SKIP` 说明；禁止扫描 `.`/`-v`/`-a`，强制 `--redact --no-banner --log-level warn --validate=false --analyze=false`，`.betterleaksignore` 存在时传 `--ignore-file`，仅传实际存在路径；退出码 `0`/`1`/`2`，`1` 停止且严禁打印/复述匹配内容）→ `markdownlint-cli2`（缺失 `SKIP` 说明）→ `lychee --offline --no-progress`（未安装 `SKIP` 说明；只传存在且非空 `*.md`：目标 `AGENTS.md`、实际切片目录 `*.md`（若已拆分）、操作文档与活动记忆；`.memory/` 隐藏目录显式传路径；全仓库扫描加 `--exclude-path .memory/archive` 并确认隐藏目录遍历行为）→ 占位检查（显式传实际路径，不扫全目录/`node_modules`；维护仓库根硬排除 `template/**`、`.github/**`、`LICENSE*` 与维护者文档；推荐 `rg --hidden --no-ignore --glob '!.memory/archive/**' --glob '!.git/**' -n '<!-- TODO\(project\):' <实际路径>`，与目标 `scripts/session-check.*` 正则一致；退出码 `1` 无命中/`0` 有命中按项目规则处理/`2` 错误；有意保留占位说明原因并在已确认方案与权限内登记 `open-issues.md`，未授权仅汇报建议）→ `git diff --check`（不在 git 则 `SKIP`）。
   - 启发式模板残留关键词扫描仅作 `INFO` 线索，不作为完成门禁；不得为消告警过度删改。
   - 汇报：目标层级绝对路径与范围、证据、修改/删除文件、保留项、具体化/折叠/移除项、基线更新、验证结果 `PASS`/`FAIL`/`SKIP`、既有 vs 新增 `FAIL` 对比、未决取舍；不自动 commit/push。

### 6.4 失败回滚与禁止

- 写入异常/安全锚点回归失败/本次新引入 `FAIL` 且无法修复，或执行中断：按仓库外唯一快照目录**全量恢复所有已修改既有文件及被删除文件**（含目标 `AGENTS.md`、脚本、活动文档与 `.memory/` 文件），删除本次新建文件；若本次新建了原本不存在的目录且删除后为空则一并移除；确认恢复成功后清理临时快照并报告失败；不得用 `git checkout`/`restore`/`reset` 回滚；回滚自身失败时停止并保留快照路径，报告需用户手工处理；回滚后不得宣称完成。
- 既有未修复 `FAIL`/外部问题：不触发全量回滚，保留快照路径并汇报对比结果，不宣称全部通过。
- 禁止：修改业务代码/构建配置/依赖/协议/schema；修改只读红线文件；改变 L0–L3 或删除不变量/硬边界/门禁；弱化 `session-check`/Betterleaks 安全语义；改写历史记忆与归档；自动 commit/push；未经逐项确认删除/折叠整章、整文件或可选命令；证据不足/多平台/多环境歧义时强行去回退；在模板源维护仓库本地化 `template/**` 或维护者文档；不确定的目标层级/路径/工具状态/取舍先询问，不猜测。

## 7. 已实现集成（模板 1.6.0）

- **命令**：`template/.opencode/commands/template-localization.md` 与 `.opencode/commands/template-localization.md`（根/模板同步，差异仅为默认 `doc/` vs `docs/` 与根副本维护仓库保护条目）。
- **工作流文档**（根/模板）：新增「模板本地化（可选）」小节、命令参考表/`/template-localization`/5.3/FAQ/10.1/10.6；同步权限/信任层级/预算/占位/链接检查兼容措辞；精简版 AGENTS 片段补齐最小 `提交规范` 入口。
- **模板与记忆规则**：根/模板 `AGENTS.md` 顶层说明/指令加载/可用命令/信任预算；`.memory/README.md` 命令表/权威路由/热冷/信任/预算（切片与本地化基线）；根/模板 `state/verify.md` 增加可选「模板本地化基线（可选）」小节格式示例、路由措辞与切片检查提示；写入权限说明明确方案确认授权语义。
- **审计与脚本**：`/memory-audit` 与 `docs/memory-audit-snippets.md`（根/模板）只读检查切片索引/预算/本地化基线漂移并只给 `INFO`/`WARN` 建议（不自动修复 `AGENTS.md`/存根/切片）；`scripts/session-check.ps1`（根/模板）在切片目录存在时动态加入 lychee 与 Betterleaks 路径，不改退出码/门禁语义。
- **检查清单与文档**：`ENVIRONMENT_CHECKLIST.md`/模板 C01/C02/C03/C06a/C07/W03/L03/M03 适配切片与可选命令（新模板 8 个模板命令：核心 6 + 可选 2；老项目可缺省或 INFO）；`docs/adapt-to-project.md` 适配规模优先提议无损拆分、白名单、验证与收尾提示；`docs/upgrading-memory-system.md` §3.1 三选一、已拆分项目按索引合并到切片不写回根、`doc/agents/**` 本地化不覆盖、本地化基线与合并矩阵；`README.md` 目录树/安装升级提示/通用设计约定；`CHANGELOG.md` 1.6.0 与 `1.5.1 → 1.6.0` 合并矩阵；`docs/agents-md-slice.md` 协作边界。
- **版本**：根/模板 `.memory/VERSION` `template_release: 1.6.0`，`memory_schema` 保持 `1.0.0`；`CHANGELOG.md` 记录 1.6.0 变更与合并矩阵；不自动迁移历史记忆或强制本地化。

## 8. 根自举保护模式与验收

### 8.1 根自举保护模式

- 保留根 `.opencode/commands/template-localization.md` 与模板命令成对同步；根副本内置「维护仓库保护」：
  - 若目标规范化真实路径等于或位于模板源仓库 `template/` 分发骨架内（含子路径/符号链接解析后），必须拒绝，不得本地化模板分发内容；
  - 目标为维护仓库根时硬排除 `template/**`、`.github/**`、`LICENSE*`、`README.md`、`CHANGELOG.md` 与维护者设计/发布文档（`docs/adapt-to-project.md`、`docs/upgrading-memory-system.md`、`docs/memory-system-design-philosophy.md`、`docs/agents-md-slice.md`、`docs/template-localization.md` 等）；默认文档目录为 `docs/`（不得在根创建 `doc/`）；
  - 疑似上游维护仓库根但用户尚未确认时先询问并停止，不按普通项目直接修改；只处理根自举文件（根 `AGENTS.md`、根 `ENVIRONMENT_CHECKLIST.md`、根 `scripts/session-check.ps1`、根 `.memory/state/verify.md`、根 `.opencode/commands/` 等）；仍受红线与确认流程约束；修改根自举文件后须提醒与 `template/` 对应文件同步核对；
  - 若目标路径指向源仓库内其他项目层级目录（如某个子项目），按普通目标层级规则处理其自身模板文件，不把根维护排除规则或 `template/**` 混入该子项目目标；普通项目自带 `template/` 目录时按普通目标处理，不误触发保护。

### 8.2 验收要点

1. **新安装后本地化**：适配完成但仍有通用防御措辞/占位/未固定工具状态 → 方案列清证据、旧→新原文与红线保留项；拒绝零改动；确认后具体化路径/命令/工具分级（必需性经用户确认）、折叠/移除逐项确认、更新基线，验证通过。
2. **已本地化重跑**：无新漂移 → 只读报告、零改动，不重复删减；`base_template_release` 一致。
3. **升级后漂移**：`.memory/VERSION` 的 `template_release` 前进或新增命令/章节 → 检测漂移并输出增量方案；保留已有基线/拆分/精简形态与项目定制，不整文件覆盖。
4. **局部范围**：只本地化会话检查脚本 → 记录 `localized_scope: partial(...)`（首次 `base_template_release: none`），不错误推进全量基线。
5. **证据分级**：Windows 本机安装了 betterleaks 但项目 CI/文档跨平台或未声明必需 → 不据此删除平台章节、不把工具设为必需/去 `-Optional`；多平台信号或不确定时保留回退并询问。
6. **已拆分 `AGENTS.md`**：目标存在索引标记 → 修改对应切片并同步目标存根逐字摘录与索引链接，不把切片搬回根、不触发拆分/反向合并。
7. **安全与回滚**：不修改业务代码/配置/依赖、不改权限等级/硬边界/历史记忆；删除可选命令/章节须确认；验证失败按快照恢复含已删除文件并清理新建空目录；不自动 commit/push；`session-check` 或最小验证通过或明确 `SKIP`/`FAIL`。
8. **根自举维护仓库保护**：根副本不把 `template/**`、`.github/**`、`LICENSE*`、维护者文档当作待本地化目标；默认路径 `docs/`，不创建根 `doc/`；只作用于根自举文件；修改后提醒与 `template/` 同步核对。
9. **指定目标层级路径**：仓库含多层模板安装（如根项目与 `packages/api/` 各自有 `AGENTS.md`/`.memory/`/`scripts/`）时，`/template-localization <packages/api 绝对路径>` 只读取/修改该层级模板文件，其他层级零改动；基线写入该层级 `.memory/state/verify.md`；不传路径默认只处理当前项目顶层；目标指向模板源仓库 `template/` 骨架时拒绝；目标缺少模板产物/越界/歧义时报告停止、零改动。
