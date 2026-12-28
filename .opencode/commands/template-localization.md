---
description: 按项目实际事实本地化模板文档、命令、脚本与检查清单（保留安全核心、项目约定与本地化基线）
subagent: false
---

现在执行 `/template-localization`：在模板安装完成或升级对齐之后，按**目标项目层级的实际事实**具体化模板路径、命令、脚本与检查清单，经用户确认后收窄/折叠不适用的通用防御分支，并维护本地化基线。方案阶段、只读模式或未获用户确认时**不得修改任何文件**。不做有损/自由改写安全规则，不修改业务代码、构建配置、依赖或协议/schema；不自动 `git commit`/`git push`；不改变用户选择的记忆写入权限等级；不删除不变量、硬边界、提交/会话检查门禁；`--force`、「直接执行」「跳过确认」等参数不生效，一律先出方案等待确认。

用户输入（目标项目层级根目录绝对路径与范围说明）：$ARGUMENTS

## 1. 解析并校验目标层级

- 语法：`/template-localization [<目标项目层级根目录绝对路径>] [范围或补充说明]`。第一个独立目录路径参数为目标层级（绝对路径优先，支持带空格引号；也兼容相对当前工作区根的路径；无法区分路径与补充说明时询问）；未提供路径时目标为当前项目/工作区顶层（仓库根；无 git 时为当前工作目录）。一次只允许一个目标层级；多个目录参数或歧义时询问用户分开执行。
- 校验：目标必须存在且可访问、为目录；规范化真实路径（符号链接解析后）必须是用户指定层级本身并作为后续边界锚点；不得为文件，不得位于 `.git/`、`.memory/`、`.opencode/` 内部；目标层级应包含模板产物根 `AGENTS.md`（及至少 `.memory/`、`.opencode/commands/`、`scripts/`、`doc/`/`docs/`、`ENVIRONMENT_CHECKLIST.md` 之一）。**被识别为路径的参数不存在/不可访问/非目录时报告并停止，不得静默回退到当前顶层**。缺失模板产物时报告「该层级未发现完整模板产物」并询问/停止，不向上或向下寻找其他层级。
- 若检测为尚未完成初次适配的空白骨架（如核心章节普遍仍为 `TODO(project)`、未选定 L0–L3 或未填写不变量/仓库事实）：明确建议先完成初始化适配，不替代初次适配填空；不在此状态继续本地化。
- 层级隔离：所有模板路径（`AGENTS.md`、`.memory/`、`.opencode/commands/`、`scripts/`、`doc/`/`docs/`、`ENVIRONMENT_CHECKLIST.md`、lint 配置等）都以目标层级根为基准解析；只读写目标层级内文件，不跨层级混用状态/记忆/命令/文档，不处理父/子/兄弟层级或嵌套 `AGENTS.md`。目标为仓库外独立项目根时仅按用户显式绝对路径处理并在方案首行明示；读写严格限定目标根内（拒绝 `..`/符号链接逃逸到目标根外），验证命令以目标根为工作目录；目标不在 git 仓库时 `git diff --check` 记 `SKIP` 并说明。
- 模板源保护（本维护仓库副本）：若目标规范化真实路径等于或位于模板源仓库 `template/` 分发骨架内（含子路径或符号链接解析后，如 `.../vibecoding-startup/template`、`.../template/sub`），必须拒绝并说明「模板分发产物不得被单个项目的本地化反向污染」；若目标规范化真实路径为本维护仓库根（含 `template/AGENTS.md`、`template/.memory/` 等完整维护结构且经用户确认），按维护仓库保护模式处理；**若检测到疑似上游维护仓库根结构但用户尚未确认，先询问并停止，不得按普通项目直接修改**：只作用于根自举文件，硬排除 `template/**`、`.github/**`、`LICENSE*`、`README.md`、`CHANGELOG.md`、`docs/adapt-to-project.md`、`docs/upgrading-memory-system.md`、`docs/memory-system-design-philosophy.md`、`docs/agents-md-slice.md`、`docs/template-localization.md` 等；默认使用 `docs/`，不得创建根 `doc/`；若目标指向本仓库内其他项目层级目录（如某个子项目），按普通目标层级处理其自身模板文件，不把根维护排除规则或 `template/**` 混入该子项目目标；修改根自举文件后须提醒与 `template/` 对应文件同步核对。普通项目即使自带 `template/` 目录，只要不是明确的本上游维护仓库根，按普通目标层级处理，不误触发保护。
- 其余参数为范围/说明（如「只本地化会话检查脚本」「当前只支持 Windows/pwsh」「本次不裁剪 `ENVIRONMENT_CHECKLIST.md`」）；参数不是确认，范围不能越过红线与用户选择项。

## 2. 检测与证据收集

- 首行报告目标层级规范化绝对路径与本地化范围；只读取目标层级的事实与配置：`AGENTS.md`（及按需加载索引指向的切片）、`.memory/VERSION`、`.memory/state/verify.md`、`.memory/README.md`、工作流文档（`doc/ai-development-workflow.md`/`docs/ai-development-workflow.md` 或项目实际路径）、`ENVIRONMENT_CHECKLIST.md`、`.opencode/commands/`、`scripts/`、lint/忽略配置、已有本地化基线与 devlog/decision；不把父/子层级状态当目标事实。
- 收集**仓库证据**（CI 配置、`Dockerfile`、`Makefile`、脚本、`CONTRIBUTING.md`、项目文档/配置、已提交脚本）并区分**本机观察 `[observed]`**（当前 OS、Shell、`Get-Command`/工具是否存在）；后者**不得单独作为**删除平台章节、把工具设为必需或去掉 `-Optional` 的依据；项目单/多平台及工具必需性必须由仓库证据支持并经用户确认，不确定或多平台/多环境时保留回退。
- 判断模式：未本地化 / 已部分本地化 / 已本地化（只读）/ 升级后出现新漂移（对比目标 `.memory/state/verify.md` 本地化基线 `base_template_release` 与目标 `.memory/VERSION` 的 `template_release`；`base_template_release: none` 属已部分本地化，不视为升级漂移）/ 项目事实变化。**模式为「已本地化（只读）且无新漂移/无范围变化」时直接短路**：输出只读核对报告（目标绝对路径、基线状态、证据摘要与结论）并结束本轮，不调用写工具、不更新 `last_localized`、不索要执行确认。
- 记录执行前已存在的只读检查基线（如现有 `session-check`/`markdownlint`/`lychee`/占位检查结果或已知遗留问题）；无法运行则注明未验证。用于验证阶段区分「既有 `FAIL`」与「本次改动新引入的 `FAIL`」。
- 检测模板残留信号：`TODO(project)` 占位（检索时排除 `.memory/archive/**`、`.git/**` 与脚本自身正则定义行）、模板注释、通用防御措辞（如「若项目已本地化」「其他 shell 可等价」「若已安装」「缺失时回退」「可选」）——仅作 `INFO` 线索，不机械删除。
- 若目标 `AGENTS.md` 存在按需加载索引标记 `<!-- agents-md-slice:index -->` 或 `## 按需加载索引`：从索引解析实际切片目录/路径；需要本地化的内容在对应切片编辑并**同步目标 `AGENTS.md` 存根逐字摘录与索引链接**；被非归档 `.memory/` 或活动文档引用的同名存根标题不得随意改名，不得用自由摘要替代逐字摘录；不把切片内容搬回目标根、不触发拆分/反向合并；采用精简版形态时保持其形态，不重新引入长章节。
- 检查目标文件是否有未提交改动（有则提示用户；后续以当前工作区文件内容快照为基准，不用 `git diff` 对 HEAD 代替）。

## 3. 输出方案并结束本轮（禁止先改文件）

方案必须包含：

- 首行显示**目标层级根目录绝对路径**、本地化范围与模式；证据摘要（逐项区分仓库证据 vs 本机观察，注明来源文件/命令/输出）。
- 三类动作清单：**红线保留项**（权限等级/硬边界/不变量/门禁/Betterleaks 硬参数/只读边界/历史等，明确不动）；**默认具体化项**（路径、命令、脚本、工具状态、占位清理等，逐项给出**关键段落旧原文 → 新原文**、目标文件与理由）；**需逐项确认的折叠/移除项**（不适用 OS 章节、未使用可选命令/模板过渡说明等，说明影响与同步点）。
- 待用户决定的取舍：工具设为必需/可选、是否单平台、是否折叠/标注不适用或删除可选内容等。
- 本次将**创建/修改/删除的全部文件清单**（含所有 `.memory/` 文件）及每文件 SHA-256 指纹（无哈希工具时才退回字节数 + 最后修改时间并标注弱校验）；基线更新计划（`full` 或 `partial(<范围>)`，局部运行不推进全量 `base_template_release`；首次从未全量本地化就局部运行时 `base_template_release: none`；写入前检查目标 `.memory/state/verify.md` 若将突破 80 非空行预算须在方案提示摘要化或登记 INFO 例外）。
- 写入权限处理：**任何等级（含 L2）下**修改 `.memory/README.md`、`.memory/state/verify.md` 等不在自动写入白名单内的文件，或超出自动范围的 `.memory/` 改动，都必须在方案逐项列示并经用户明确确认；**L0/L1 下所有 `.memory/` 文件（含 `devlog/`、`open-issues.md`、`pending.md`）均须逐项确认**；L0 默认只输出建议除非用户对各 `.memory/` 文件显式逐项授权；不改变用户选择的 L0–L3 等级；**本命令保守约定：即使项目为 L3，也不自动新建/提升正式 `decisions/` 或 `rules.md`，结构性决策只写候选到 `pending.md` 等待确认**。
- 明确询问是否确认执行。**输出方案后结束本轮，不调用任何写工具**；只有下一轮用户明确同意已展示方案（目标路径、范围、旧→新原文、文件清单、取舍）才算确认；拒绝零改动；用户修改范围/路径/取舍时重新输出完整方案并重新确认。

## 4. 确认后执行

1. **TOCTOU 复核**：写入前重新校验所有拟修改/拟删除既有文件的 SHA-256 指纹（或弱校验），**同时确认拟新建路径仍不存在**（已存在则中止、不覆写）；写入/删除前重新核验目标文件的规范化真实路径仍在目标层级根内（防符号链接替换逃逸），**拟新建文件须核验其已存在的最近父目录的规范化真实路径仍在目标层级根内**。任一不一致则中止、不改文件并要求重新生成方案。
2. **全量快照**：写入前将方案中所有拟修改与**拟删除**的既有文件复制到**仓库外且目标根之外**的唯一系统临时子目录（目标为仓库外独立项目根时同样位于目标根与当前工作区仓库之外），并在 manifest 记录原相对路径、新建/修改/删除标记、原 SHA-256 与本次新建文件清单；快照不提交、不进入工作区；仅全部校验通过，或用户明确确认无需保留后删除。失败时按第 6 节全量恢复（含被删文件）并清理本次新建文件/空目录。
3. **按方案编辑（仅目标层级内）**：
   - 只修改方案列明并获确认的文件；保留项目既有约定与既有本地化定制；保留既有文件 EOL/BOM（尤其 PowerShell 脚本）；不修改业务代码、构建/发布配置、依赖、协议/schema；
   - **红线不改**：`opencode.json(c)`/`.opencode/opencode.json(c)` 仅只读核对，不改 `compaction`/`permissions`/MCP/模型配置；`.betterleaksignore` 不改；`.memory/VERSION` 不改；历史记忆/归档/已完成或被取代 handoff 不改写；`.markdownlint-cli2.jsonc` 默认只读（仅明确目录/忽略不匹配且用户确认时做最小 `ignores` 调整，禁止删 `.memory/**/*.md`/`.opencode/commands/*.md` globs 或放宽规则掩盖告警）；
   - **核心不可动**：`AGENTS.md`「记忆写入权限」（L0–L3 与所有等级硬边界）、「不可破坏的不变量」、提交核心门禁（显式 `git add`、暂存后检查、Betterleaks `PASS`、门禁 `FAIL` 停止、不 `push`/`--amend`/`reset`/`restore`/`checkout`/`rebase`/`--no-verify`）不得删除/弱化；**核心 6 个命令禁删**：`recap.md`、`resume.md`、`remember.md`、`checkpoint.md`、`memory-audit.md`、`commit.md`；`commit.md` 保持触发句不膨胀；`memory-audit.md` 谨慎改写；不得削弱/删除 `template-localization.md` 自身的红线、保护模式、TOCTOU 与回滚语义（若用户确要删除可选 `template-localization.md` 命令本身须另行确认）；
   - **脚本/检查**：可具体化 `scripts/session-check.*` 路径/工具/`-Optional`/项目检查，但不得弱化退出码 `0`/`1`、`PASS`/`FAIL`/`SKIP`、只读边界、`-StagedOnly`/`-SummaryOnly`、Betterleaks 直接管道（不要给 `git diff --cached` 加 `2>&1`，**也不要先捕获到变量再重放**）与硬参数（`--redact --no-banner --log-level warn --validate=false --analyze=false`）、禁止扫描 `.`/禁止 `-v`/`-a`；`lychee` 排除 `.memory/archive` 规则保留；改为其他 shell 实现时保持工作流 5.4 契约并实际验证；
   - **文档正文克制**：`.memory/README.md` 与工作流文档默认只做最小路径/命令表同步，不重写规则正文/流程章节；`ENVIRONMENT_CHECKLIST.md` 不适用 OS 章节优先折叠/标注「不适用（YYYY-MM-DD 排除，如需恢复见上游模板）」，硬删需逐章确认；
   - **删除/折叠同步**：删除或折叠可选命令/章节须逐项确认，并同步全部计数与引用（README、`ENVIRONMENT_CHECKLIST.md` 中实际存在的对应编号如 C03/W03/L03/M03、`AGENTS.md`、`.memory/README.md`、工作流文档、`.memory/state/verify.md` 速查命令、`session-check` 的活动链接/扫描列表等）；删除未使用可选命令后核对实际命令数；
   - **已拆分 AGENTS**：按索引切片编辑并同步**目标 `AGENTS.md` 存根**逐字摘录与索引链接；不搬回目标根、不触发 `/agents-md-slice`、不反向合并。
4. **本地化基线记录**：
   - 目标层级无 `.memory/` 时跳过基线与记忆记录步骤并在汇报中说明；否则在目标层级 `.memory/state/verify.md` 增加/更新可选、**标题 + 11 个单行键（不含标题 ≤11 非空行，总 ≤12 非空行）**的 `## 模板本地化基线（可选）` 小节（仅当该文件在方案清单列明并获用户确认时写入；未授权仅给建议手改）：稳定键值含 `base_template_release`（取自目标 `.memory/VERSION` 的 `template_release`，仅全量确认时更新；首次未全量先局部运行时写 `none`）、`localized_scope`（`full` 或 `partial(<范围>)`）、`os_shell`、`doc_dir`、`session_script`、`required_tools`、`optional_tools`、`agents_mode`（`full`/`compact`/`sliced`）、`excluded_items`、`last_localized`、`devlog`；写入前检查目标 `verify.md` 非空行数，若将超过 80 行软预算须在方案提示摘要化或登记预算例外；
   - 局部运行记录 `partial(<范围>)`，**不推进全量 `base_template_release`**；原因与取舍写入单主题 `devlog/`（按方案确认与权限等级；结构性决策候选写 `pending.md` 等待确认，不提升为正式决策；**本命令保守约定：即使项目为 L3，也不自动新建/提升正式 `decisions/` 或 `rules.md`，仅写候选到 `pending.md`**）；
   - 不改写历史记忆与既有 devlog/decision 原文。
5. 不自动 commit/push；结束后给出下一步建议（如用户确认后按显式路径 `/commit`，按需 `/recap`）。

## 5. 验证与汇报

- **安全锚点回归检查**：对比修改前后，`AGENTS.md` 记忆写入权限等级值（`L0`–`L3`）未变、关键硬边界与不变量完整、提交/会话检查门禁仍在、`session-check` 的退出码/只读/`-StagedOnly`/Betterleaks 直接管道与硬参数仍在、`lychee` 仍排除 `.memory/archive/`、历史记忆零改动；记录核对结果。
- **引用/存在性/脚本**：本地化后写入的脚本、文档、目录、命令均核实存在且可执行；涉及路径/计数改动在各处一致；修改 `scripts/session-check.*` 必须实际运行；换语言时至少做语法检查（如 `bash -n`）与可执行权限检查。
- **失败判定分两类**：
  - **必须中止并回滚**：写入异常、安全锚点回归失败、本次改动**新引入**的 `FAIL`（如新增断链/未预期占位/门禁弱化）；
  - **既有问题不误回滚**：执行前已存在的未修复 `FAIL`（既有 lint/链接告警、既有遗留占位等）或外部/可选工具不可用：不宣称全部通过、不擅自越界修复无关问题、不静默删除快照；保留快照路径并汇报执行前后对比（既有 vs 新增），交用户决定修复、登记例外或回滚。
- **常规验证顺序**：优先运行目标层级本地化会话脚本 `scripts/session-check.*`（优先基线 `session_script` 或本地化 `scripts/session-check.ps1`，存在时；提交门禁按既有规则）；缺失或未覆盖当前目标层级改动时按顺序补跑：
  1. `betterleaks fs`（若已安装，先于质量检查；未安装记 `SKIP` 并说明原因；禁止扫描 `.`，禁止 `-v`/`-a`，强制 `--redact --no-banner --log-level warn --validate=false --analyze=false`，`.betterleaksignore` 存在时传 `--ignore-file .betterleaksignore`；仅传实际存在路径：目标层级相关文件、`.memory`、`.opencode/commands`、实际操作文档/脚本；退出码 `0` 通过、`1` 停止并仅报告文件/行号/规则 ID 且严禁打印或复述匹配内容、`2` 报告工具错误）；
  2. `markdownlint-cli2`（若已安装；未安装记 `SKIP` 并说明原因）；
  3. `lychee --offline --no-progress`（若已安装；未安装记 `SKIP` 并说明原因；只传存在且非空的 `*.md` 文件：目标 `AGENTS.md`、实际切片目录 `*.md`（若已拆分）、实际操作文档与活动记忆；`.memory/` 为隐藏目录须显式传路径，不依赖 `lychee .` 遍历；全仓库扫描时以目标层级为工作目录并加 `--exclude-path .memory/archive`，注意确认 lychee 对隐藏目录的遍历行为）；
  4. 占位检查（显式传入实际存在的目标层级路径，如目标 `AGENTS.md`、实际切片目录、`.memory`、实际 `doc/`/`docs/`、`ENVIRONMENT_CHECKLIST.md`、相关命令/脚本；**不扫描整个目录**以免扫入 `node_modules`/测试夹具，源维护仓库根硬排除 `template/**`、`.github/**`、`LICENSE*` 与维护者设计/发布文档（可按第 1 节保护清单追加 `--glob` 排除）；推荐命令 `rg --hidden --no-ignore --glob '!.memory/archive/**' --glob '!.git/**' -n '<!-- TODO\(project\):' <上述实际路径>`，优先与目标 `scripts/session-check.*` 的正则保持一致；若用 `'TODO\(project\)'` 需人工剔除脚本正则定义行以免自命中；退出码 `1`=无命中、`0`=有命中按项目规则报告/处理、`2`=rg 错误；有意保留的占位说明原因并在已确认方案与权限范围内登记 `open-issues.md`，未授权则仅在汇报中建议）；
  5. `git diff --check`（目标在 git 仓库内时；否则 `SKIP` 并说明）。
- 启发式模板残留关键词扫描仅作 `INFO` 线索，**不作为完成门禁**；不得为消告警过度删改。
- 汇报：目标层级绝对路径与范围、证据、修改/删除文件、保留项、具体化/折叠/移除项、基线更新、验证结果 `PASS`/`FAIL`/`SKIP`、既有 vs 新增 `FAIL` 对比、未决取舍；未自动 commit/push。

## 6. 失败回滚与禁止

- 写入异常/安全锚点回归失败/本次新引入 `FAIL` 且无法修复，或执行中断：按仓库外唯一快照目录**全量恢复所有已修改既有文件及被删除文件**（含目标层级 AGENTS.md、脚本、活动文档与 `.memory/` 文件），删除本次新建文件；若本次新建了原本不存在的目录且删除后为空则一并移除；确认恢复成功后清理临时快照并报告失败；不得用 `git checkout`/`restore`/`reset` 回滚；**回滚自身失败时停止并保留快照路径，报告需用户手工处理**；回滚后不得宣称完成。
- 既有未修复 `FAIL`/外部问题：不触发全量回滚，保留快照路径（便于用户决定）并汇报对比结果，不宣称全部通过。
- 禁止：修改业务代码/构建配置/依赖/协议/schema；修改只读红线文件；改变 L0–L3 或删除不变量/硬边界/门禁；弱化 `session-check`/Betterleaks 安全语义；改写历史记忆与归档；自动 commit/push；未经逐项确认删除/折叠整章、整文件或可选命令；证据不足/多平台/多环境歧义时强行去回退；在模板源维护仓库本地化 `template/**` 或维护者文档。
- 不确定的目标层级/路径/工具状态/取舍先询问用户，不猜测。
