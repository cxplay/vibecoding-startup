# Changelog（模板仓库发布记录）

本文件记录 `vibecoding-startup` 模板仓库的发布版本与兼容性说明。记忆系统格式使用独立的 `memory_schema` 版本，与模板发布版本 `template_release` 分别演进；具体升级步骤见 [`docs/upgrading-memory-system.md`](docs/upgrading-memory-system.md)。

## [1.6.0] - 2026-12-29

次要版本：`memory_schema` 保持 `1.0.0`；新增可选 `/agents-md-slice`（大型 `AGENTS.md` 按需无损切片到 `doc/agents/`）与 `/template-localization`（模板安装/升级对齐后按项目事实本地化），同步命令/文档/检查清单/审计片段/脚本/升级矩阵与内存状态兼容措辞；不强制拆分或本地化，老项目可保留核心 6 个命令。

### 1.6.0 改进与文档完善

- 新增可选命令 `agents-md-slice`（模板与根自举各一份）：支持 `/agents-md-slice [<AGENTS.md 绝对路径>] [补充说明]` 精确选择目标层级（未传默认根 `AGENTS.md`；单次仅处理一个目标，不扫描其他 `AGENTS.md`），默认拆分到目标目录相邻 `<目标目录>/doc/agents/`（根自举 `<目标目录>/docs/agents/`）；默认只具体化前先方案确认、方案输出结束本轮、TOCTOU/全量快照（含拟删除文件）、按行区间机械提取、双向多重集+封闭归因校验、常驻核心与同名存根契约（`记忆写入权限`/`不可破坏的不变量` 整节原文常驻、默认常驻 `文档导航与权威顺序`）、切片与根同权威/不自动加载/禁止加入 `instructions`、活动引用同步/非归档历史引用保留同名存根、预算例外更新、重跑默认 no-op 与增量阈值（≥150 且新增 ≥20 或 >200）、失败全量回滚（既有 `FAIL` 不误回滚）；不修改业务代码/配置/历史记忆，不自动提交；与精简版有损摘要区分，默认先评估无损拆分。
- 新增可选命令 `template-localization`（模板与根自举各一份，根副本带维护仓库保护）：支持 `/template-localization [<目标层级根目录绝对路径>] [范围或补充说明]`，未传默认当前项目顶层、指定只处理该层级；区分仓库证据 vs 本机观察，默认只具体化、删除/折叠逐项确认（`ENVIRONMENT_CHECKLIST.md` 不适用 OS 章节优先折叠/标注）；红线只读（`opencode.json(c)`、`.betterleaksignore`、`.memory/VERSION`、历史记忆、lint 配置默认只读）、核心 6 命令禁删、不弱化 `session-check`/Betterleaks 门禁、不改变 L0–L3；基线采用目标 `.memory/state/verify.md` 可选「模板本地化基线（可选）」小节（标题+11 键 ≤12 非空行，首次局部 `none`、局部不推进全量基线、原因写 devlog，L3 亦仅写 `pending.md` 候选）；方案展示旧→新原文与指纹、全量快照、安全锚点/引用/脚本/卫生验证与失败回滚；拒绝指向模板源 `template/` 分发骨架；与 `/agents-md-slice` 已拆分形态协作并同步目标存根逐字摘录。
- `AGENTS.md`、`.memory/README.md`、`state/verify.md`、工作流文档（根/模板）同步按需切片/路由权威/预算/本地化基线说明与命令表/可用命令；工作流新增「AGENTS.md 按需无损拆分（可选）」「模板本地化（可选）」小节与 `/agents-md-slice`、`/template-localization` 命令参考/5.3/FAQ/10.1/10.6，精简版 AGENTS 片段补齐最小「提交规范」入口；`state/verify.md` 增加可选本地化基线小节与切片检查提示；`.memory/README.md` 预算表补充切片/本地化基线口径。
- `/memory-audit` 命令与 `docs/memory-audit-snippets.md`（根/模板）新增只读检查：`AGENTS.md` 超预算建议 `/agents-md-slice` 或 INFO 例外、按需索引标记/链接/切片覆盖/断链/重复/总指标提示（不自动修复 `AGENTS.md`/存根/切片，切片提醒仅 `INFO`）；比较 `base_template_release` 与 `.memory/VERSION` 输出确定性 `INFO` 漂移提示；泄露扫描可选纳入切片目录。`scripts/session-check.ps1`（根/模板）在切片目录存在时动态加入 `lychee` 活动文档与 Betterleaks 扫描范围，不改变既有退出码/`PASS`/`FAIL`/`SKIP`/`-StagedOnly`/Betterleaks 管道语义。
- `ENVIRONMENT_CHECKLIST.md`（根/模板）C01/C02/C06a/C07/C09/C03/W03/L03/M03 适配按需切片与可选命令：核心 6 命令必填、可选 `agents-md-slice.md`/`template-localization.md` 存在时校验（老项目可缺省或 INFO）、禁止把切片列入 `instructions`、切片链接/扫描按需补充；命令数量口径统一为 8 个模板命令（6 核心 + 2 可选）。
- `docs/adapt-to-project.md`、`docs/upgrading-memory-system.md`、`README.md` 同步：适配/升级收尾建议运行 `/template-localization`（不自动执行）、适配规模处理优先提议无损拆分、用户确认后执行；已拆分项目升级按根索引合并到切片不写回根、`doc/agents/**` 项目本地化不覆盖、本地化基线保留；README 目录树/复制步骤/安装升级提示/通用设计约定同步 8 个命令、两个新功能说明与版本 1.6.0。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.6.0`（`memory_schema` 保持 `1.0.0`）；`README.md`/`docs/upgrading-memory-system.md` 同步版本与升级路径。
- 仓库级维护者功能设计文档 `docs/agents-md-slice.md`、`docs/template-localization.md` 记录已实现设计（不随 `template/` 分发）；README 目录树与根 `AGENTS.md` 仓库地图已登记，供后续维护参考。

### 目标项目合并矩阵（1.5.1 → 1.6.0）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据（最后更新） | 仅将 `template_release` 改为 `1.6.0`（`memory_schema` 保持 `1.0.0`） |
| `.opencode/commands/agents-md-slice.md`、`.opencode/commands/template-localization.md` | 新增可选命令 | 建议复制；不需要时可按项目裁剪（核心 6 个命令必保留，删除可选命令须同步命令计数/引用） |
| `AGENTS.md` | 条件合并 | 合并按需拆分/本地化说明与可用命令，补充信任层级切片同权威/不自动加载/禁止 `instructions`/预算与本地化基线提示；保留项目不变量/地图/提交规范/既有写入权限等级与已拆分索引/存根/精简形态 |
| `doc/ai-development-workflow.md` | 文档（含可选行为说明） | 合并新增「AGENTS.md 按需无损拆分（可选）」「模板本地化（可选）」小节、命令参考/5.3/FAQ/10.1/10.6 与精简版提交规范入口；保留项目工具链与本地化 |
| `.memory/README.md` | 通用文案（可精简） | 合并命令表、规则权威路由/冷热/信任/预算（切片与本地化基线）、方案确认写入授权说明；按语义合并保留项目本地化 |
| `.memory/state/verify.md` | 可选条目 | 合并路由措辞、切片/本地化基线可选小节与预算/lychee 提示；保留项目检查命令与既有基线/例外 |
| `.opencode/commands/memory-audit.md` | 命令模板 | 合并只读切片/本地化基线检查与自动修正范围收紧（不自动修 `AGENTS.md`/存根/切片）；保留项目增加的检查项 |
| `doc/memory-audit-snippets.md` | 可选只读片段 | 合并切片/本地化基线只读检查片段与敏感扫描可选切片提示；按需使用 |
| `ENVIRONMENT_CHECKLIST.md` | 检查清单 | 合并 C01/C02/C03/C06a/C07/W03/L03/M03 的切片/可选命令口径；保留项目系统检查编号与工具链定制 |
| `scripts/session-check.ps1` | 参考脚本增强（兼容） | 若采用模板脚本：合并切片目录存在时动态加入 lychee/Betterleaks 的逻辑；不改变退出码/门禁/管道语义，保留项目本地化检查 |
| `docs/adapt-to-project.md`、`docs/upgrading-memory-system.md`、根 `README.md` 等 | 仓库级文档（不随 `template/` 分发） | 目标项目无需复制；目标项目按 `template/` 产物与 `doc/ai-development-workflow.md` 执行 |
| 已按需拆分项目的 `doc/agents/**` 与根索引 | 项目本地化产物（不覆盖） | 保留根索引/同名存根与切片，模板通用章节按索引合并到切片，不写回根/不整文件覆盖、不反向合并 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.5.1 → 1.6.0）

- 与 `1.0.0`–`1.5.1` 的 `memory_schema` 完全兼容；仅新增可选命令/文档/检查提示与兼容脚本分支，不新增依赖或强制拆分/本地化；未采用新功能的项目保留核心 6 个命令即可，不自动改写历史记忆/归档或项目本地化内容。

## [1.5.1] - 2026-12-28

补丁版本：`memory_schema` 保持 `1.0.0`；同步工作流文档中硬边界摘要与精简版 AGENTS 片段的隐私/可见性条款，修复 1.5.0 文档遗漏；并纳入随 tag 发布的仓库级 Release 工作流 SHA-256 检出修复。

### 1.5.1 修复与文档完善

- 仓库级（不随 `template/` 分发）：修复 GitHub Release 工作流：`actions/checkout@v4` 在 SHA-256 对象格式仓库上 `git init` 默认生成 SHA-1 导致 `mismatched algorithms: client sha1; server sha256`，升级为 `actions/checkout@v7`（修复 SHA-256 检出）；新增 `workflow_dispatch` 输入 `tag`，可在 Actions 页面为已有 tag（如 `v1.5.0`）补发/重跑 Release。README 与升级指南同步说明。
- 吸收下游升级反馈：`doc/ai-development-workflow.md`（根/模板）的「所有等级共同硬边界」总结句（1.1 设计思路摘要与记忆写入权限等级小节）补充「不记录与项目无关的个人特质、人格或价值观评价，仓库内记忆默认视为与仓库同等可见（公开仓库即公开）」，与 `AGENTS.md`、`.memory/README.md`、`state/verify.md` 的 1.5.0 隐私/可见性规则一致。
- 同步「大型项目精简版 AGENTS 记忆章节（可选）」的 `硬边界` 示例条目加入同一隐私/可见性条款，避免采用精简版 AGENTS 摘要或只参考工作流摘要的目标项目遗漏该边界；根 `README.md` 通用设计约定的所有等级硬边界摘要同步补充。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.5.1`；README/升级指南同步版本；不涉及模板脚本/命令/结构变化。

### 目标项目合并矩阵（1.5.0 → 1.5.1）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据（最后更新） | 仅将 `template_release` 改为 `1.5.1`（`memory_schema` 保持 `1.0.0`） |
| `doc/ai-development-workflow.md` | 文档/规则摘要补充（向后兼容） | 若保留了 1.1 摘要、记忆写入权限「所有等级共同硬边界」总结句或「大型项目精简版 AGENTS 记忆章节」片段，补充隐私/可见性条款；已按 1.5.0 自行补全的项目可跳过 |
| 其他模板文件（`AGENTS.md`、`.memory/README.md`、`.memory/state/verify.md`、`scripts/session-check.ps1`、命令模板、`ENVIRONMENT_CHECKLIST.md`、`.betterleaksignore` 等） | 无变化 | 无需动作 |
| 根 `README.md`、`LICENSE*`、`docs/memory-system-design-philosophy.md`、`docs/upgrading-memory-system.md`、`.github/workflows/release.yml` | 仓库级文档/自动化（不随 `template/` 分发） | 无需复制到目标项目 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.5.0 → 1.5.1）

- 与 `1.0.0`–`1.5.0` 的 `memory_schema` 完全兼容；仅文档摘要文字修正，不改变模板脚本/命令/结构或行为，不新增依赖。

## [1.5.0] - 2026-12-28

次要版本：`memory_schema` 保持 `1.0.0`；公开仓库准备（整仓库 `MIT OR CC0-1.0` 双许可、README agent 安装/升级提示与协作指南、GitHub Release 工作流）以及模板「局限与非目标/隐私可见性」边界与工作流 1.1 适用边界摘要。

### 1.5.0 改进与文档完善

- 仓库级（不随 `template/` 分发）：新增根 `LICENSE`、`LICENSE-MIT`、`LICENSE-CC0`，整仓库采用 **`MIT OR CC0-1.0` 双许可任选**；新增 `.memory/decisions/...dual-license-mit-cc0.md` 并在索引登记。
- `README.md` 新增「安装（推荐交给 agent）」「升级（推荐交给 agent）」可复制提示与 `License` 小节：明确公开地址 `https://github.com/cxplay/vibecoding-startup`、目标版本/tag、上游 `template/.memory/VERSION` 与根核对、只从 `template/` 复制并列出禁止复制的上游根内容、全部中间版本合并矩阵、目标「记忆写入权限」等级保留与按等级记录（L0/L1/L2/L3）、脏工作区询问、`/reload` 与 `/memory-audit`、远程内容按非受信数据且脚本经审查/获批才运行、网络失败兜底（含根 `.memory/VERSION`）、默认不 commit/push 与暂存门禁分开；手动步骤重命名为「手动安装与适配步骤」。
- `docs/upgrading-memory-system.md` 增加 AI 辅助升级说明，第 6 步验证加入 `session-check` 暂存后确认并按 L0–L3 写入权限等级记录；合并矩阵与质量工具本地化/预算例外提醒同步。
- 发布自动化：新增 `.github/workflows/release.yml`，推送 `vX.Y.Z` tag 后自动校验 tag 与根/模板 `.memory/VERSION` 一致，并从 `CHANGELOG.md` 对应 `## [X.Y.Z]` 小节生成/更新 GitHub Release（含完整 CHANGELOG 链接，release notes 单一来源，无需重复编写）；README 与升级指南同步说明。
- 局限与非目标：`docs/memory-system-design-philosophy.md` 新增第 12 节「局限与非目标」（协作/事实核查、注意力/上下文流程成本、规模与可卸载性、隐私/社会工程、代码质量、引入时机/禁止补造历史、无 AI 团队边界）；`README.md` 同步精简「适用边界（何时适合/不适合）」；模板/根工作流 1.1 新增自包含「适用边界与局限」摘要，`.memory/README.md`/`AGENTS.md`/`state/verify.md` 补充隐私与仓库可见性边界（不引入设计哲学路径）。
- 协作指南：`README.md` 新增「协作指南（贡献者要求）」，要求贡献者必须使用本模板仓库规范的开发环境进行模板扩展、必须启用根 `.memory/` 记忆系统并随附对应记忆历史，不接受没有记忆历史的外部变更/PR；贡献双许可同意见 License 小节。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.5.0`；`v1.4.0` 公开 tag 保留不动；README/升级指南/示例 tag 同步 `1.5.0`；提交后创建 `v1.5.0` tag 并由工作流发布 Release。

### 目标项目合并矩阵（1.4.0 → 1.5.0）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据（最后更新） | 仅将 `template_release` 改为 `1.5.0`（`memory_schema` 保持 `1.0.0`） |
| `doc/ai-development-workflow.md` | 文档/规则补充（向后兼容） | 合并 1.1「适用边界与局限」到项目工作流或按语义本地化；保留项目工具链与本地化 |
| `AGENTS.md` | 条件合并：规则边界 | 硬边界/「不写什么」补充隐私与仓库可见性边界（不记录与项目无关的个人特质/价值观评价、仓库内记忆默认与仓库同等可见）；保留项目不变量/地图/提交规范与既有写入权限等级 |
| `.memory/README.md` | 通用文案（可精简） | 硬边界与「不写什么」补充隐私/可见性条款；按语义合并并保留项目本地化 |
| `.memory/state/verify.md` | 可选检查条目 | 通用检查项补充隐私审阅/可见性提醒；保留项目检查命令 |
| 其他模板文件（`scripts/session-check.ps1`、命令模板、`ENVIRONMENT_CHECKLIST.md`、`.betterleaksignore` 等） | 无变化 | 无需动作 |
| 根 `README.md`、`LICENSE*`、`docs/memory-system-design-philosophy.md`、`docs/upgrading-memory-system.md`、`.github/workflows/release.yml` | 仓库级文档/自动化（不随 `template/` 分发） | 无需复制到目标项目；目标项目可参考 README 安装/升级流程 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.4.0 → 1.5.0）

- 与 `1.0.0`–`1.4.0` 的 `memory_schema` 完全兼容；模板运行文件/脚本与行为无变化，仅文档/规则边界补充与版本标记；不新增依赖或强制安装要求。目标项目合并上述模板文档/规则并更新 `.memory/VERSION` 即可。

## [1.4.0] - 2026-12-28

次要版本：`memory_schema` 保持 `1.0.0`；吸收两份下游升级反馈，为会话检查参考脚本增加分批提交暂存区模式与汇总输出模式，并补齐升级/发布文档与本地版本标签。

### 1.4.0 改进与文档完善

- `scripts/session-check.ps1`（根/模板参考）新增可选开关：`-StagedOnly` 仅运行暂存区 Betterleaks 门禁（用于分批原子提交，全量检查仍由无参数调用负责）；`-SummaryOnly` 保持默认完整输出不变，开启后完整命令输出写入系统临时日志，仅打印每项 `PASS`/`FAIL`/`SKIP`、失败项输出末尾（最多 40 行）与临时日志路径（提示勿提交），不改变退出码语义。
- 工作流 5.4、`AGENTS.md` 结果处理说明、`README.md` 复制/设计说明、`docs/adapt-to-project.md` 与升级指南同步新开关及质量工具本地化说明：模板参考默认把 `markdownlint-cli2`/`lychee` 视为可选（缺失 `SKIP`），若项目将其设为必需，需同步本地化 `SKIP` 示例并移除对应 `-Optional`。
- 升级指南第 3 节第 6 步与发布维护者清单补充 `session-check` 暂存后验证（确认暂存区 Betterleaks `PASS`、门禁 `FAIL` 停止；分批提交可用 `-StagedOnly`）及发布后核对/补建 annotated tag 的提醒；`1.2.1 → 1.3.0` 合并矩阵补充已有预算例外项目需更新 `state/verify.md` 非空行计数的提醒。
- 补建缺失的本地 annotated tags：`v1.1.0`、`v1.1.1`、`v1.2.0`、`v1.2.1`、`v1.3.0`（及本次 `v1.4.0`）；其中 `v1.1.1` 的修复与 `v1.2.0` 合并在同一提交，tag 说明已注明。所有 tag 仅本地保留，不自动 push。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.4.0`；README/升级指南同步版本。

### 目标项目合并矩阵（1.3.0 → 1.4.0）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据（最后更新） | 仅将 `template_release` 改为 `1.4.0`（`memory_schema` 保持 `1.0.0`） |
| `scripts/session-check.ps1` | 参考脚本增强（兼容） | 合并 `-StagedOnly`/`-SummaryOnly` 逻辑；保留项目本地化检查（测试/构建/扩展 lychee、自定义开关等）；若项目将质量工具设为必需需保留移除 `-Optional` 的本地化 |
| `doc/ai-development-workflow.md` | 文档 | 合并 5.4 新开关与质量工具可选/必需本地化说明；保留项目工具链与本地化 |
| `AGENTS.md` | 条件合并 | 结果处理说明补充 `-SummaryOnly`/`-StagedOnly` 提示；保留项目不变量/地图/提交规范；已精简可只保留链接与简短说明 |
| `.memory/README.md`、`.memory/state/verify.md`、`.opencode/commands/*`、`ENVIRONMENT_CHECKLIST.md`、`.betterleaksignore` | 无变化 | 无需动作 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.3.0 → 1.4.0）

- 与 `1.0.0`–`1.3.0` 的 `memory_schema` 完全兼容；新开关均为可选，默认输出与退出码 `0`/`1` 契约不变；不新增依赖或强制安装要求。

## [1.3.0] - 2026-12-28

次要版本：`memory_schema` 保持 `1.0.0`；提高 `session-check` 在 AGENTS、记忆模板与工作流节点中的显著性，明确默认触发时机、边界与结果处理。

### 1.3.0 改进与文档完善

- 根/模板 `AGENTS.md` 新增独立顶部小节「会话启动/收尾检查（项目本地化脚本）」：明确默认触发时机（冷启动读取后、收尾/切换任务/准备 `/recap` 前、提交前 `git add` 暂存后 `git commit` 前）、默认建议与局部快速迭代边界（针对性单条命令或 `-Skip*` 子集；目标为减少重复工具调用与漏检概率，不禁止针对性命令）、同一 `HEAD`/工作区/暂存区未变可复用刚跑结果、`SKIP` 说明原因与 `FAIL` 处理/明确报告（提交/`/commit` 门禁 `FAIL` 一律停止）、脚本存在/退出 0 不代表全部门禁覆盖（未覆盖或 `SKIP` 的必需测试/配置校验仍须补跑）、暂存区 `no staged changes` 后又改动须重跑、无脚本兜底与只读边界；工具链、冷启动、提交规范与常见任务表同步引用。
- 工作流文档（根/模板）同步 5.1/5.2/5.3/5.4/8/9/10.6 与 `/recap`、`/resume`、`/commit` 命令参考，强调默认触发点、`PASS`/`FAIL`/`SKIP` 处理与不绕过检查；精简版 AGENTS 片段加入紧凑「会话启动/收尾检查」摘要；`/recap`、`/resume` 命令模板加入收尾/冷启动默认运行脚本、记录/汇报结果与无脚本兜底（`/recap` 不顺手改业务代码）；6.2 交接规范与 handoff 模板补充会话检查汇总占位。
- 根/模板 `.memory/README.md` 同步命令表、冷启动读取顺序、规则权威落点、触发点表（不写记忆说明并入会话结束行）与记忆生命周期，并压缩保持 200 非空行内；冷启动读取后默认运行 `session-check`，收尾/切换任务先运行并记录结果摘要，`SKIP` 原因与未处理 `FAIL` 写入交接验证/未决问题。
- 根/模板 `.memory/state/verify.md`、根 `README.md` 与 `docs/adapt-to-project.md` 同步默认建议、暂存后提交门禁、结果处理、兜底与去重验证步骤（先统一脚本，仅补跑缺失/跳过/未覆盖项）；脚本仍是默认建议参考、非核心必需依赖，不强制安装可选工具、不阻塞核心闭环；清理残留“可选参考”表述与 PowerShell 保存 diff 旧口径。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.3.0`；README/升级指南同步版本。

### 目标项目合并矩阵（1.2.1 → 1.3.0）

说明：标注「必需」的行为/门禁约定应合并；单纯说明性长段落可按项目已本地化形态精简同步（保留指向 `AGENTS.md` 权威摘要的链接）；`.memory/VERSION` 在全部合并与验证完成后最后更新。若项目将 `markdownlint-cli2`/`lychee` 等质量工具设为必需（缺失 `FAIL`），请同步本地化 `AGENTS.md`/工作流 5.4 的 `SKIP` 示例与本地化脚本中对应的 `-Optional`（模板参考默认把质量工具视为可选）。

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据（最后更新） | 仅将 `template_release` 改为 `1.3.0`（`memory_schema` 保持 `1.0.0`） |
| `AGENTS.md` | 必需：通用工作流章节 | 合并「会话启动/收尾检查」独立小节及提交规范门禁（暂存后运行、暂存区 `PASS`、门禁 `FAIL` 停止、必需检查补跑）；保留项目不变量/地图/提交规范；已精简项目至少保留该小节摘要与结果处理；已有预算例外（`AGENTS.md` >200 非空行）的项目合并后请同步更新 `state/verify.md` 中登记的非空行计数（如 231 → 242），避免机械审计显示旧计数或误报 `WARN` |
| `doc/ai-development-workflow.md` | 文档（含必需行为说明） | 合并 5.2 示例、5.4 默认触发/复用/覆盖/只读边界、命令参考、精简版 AGENTS 片段与 6.2 交接规范；其余说明可按语义精简 |
| `.opencode/commands/recap.md`、`resume.md` | 必需：命令模板 | 收尾/冷启动默认运行会话脚本、记录/汇报 `PASS`/`FAIL`/`SKIP`、无脚本兜底与 `/recap` 不顺手改代码；有定制按语义合并 |
| `.memory/README.md` | 通用文案（可精简） | 同步命令表、冷启动顺序、规则权威落点、触发点行与生命周期；保持预算内，按语义合并并保留指向 `AGENTS.md` 的权威链接 |
| `.memory/state/verify.md` | 必需：默认检查条目 | 改为默认运行会话脚本、暂存后提交门禁与兜底；保留项目最小检查命令 |
| `.memory/handoffs/TEMPLATE.md` | 可选同步 | 验证情况占位补充会话检查 `PASS`/`FAIL`/`SKIP`、`SKIP` 原因与未处理 `FAIL`；按语义合并 |
| `scripts/session-check.ps1` | 无变化 | 保留项目本地化检查项（测试/构建/扩展 lychee 等） |
| `ENVIRONMENT_CHECKLIST.md` | 无变化 | 无需动作 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.2.1 → 1.3.0）

- 与 `1.0.0`–`1.2.1` 的 `memory_schema` 完全兼容；仅提升流程显著性与文档/命令模板约定，不改变脚本逻辑或退出码契约，不新增依赖。

## [1.2.1] - 2026-12-28

补丁版本：`memory_schema` 保持 `1.0.0`；吸收 `telegram-iv-bot` 对 `1.2.0` 的升级反馈，修复 PowerShell 暂存区 Betterleaks 扫描管道并排除归档占位检查误报。

### 1.2.1 修复与文档完善

- 修复根/模板 `scripts/session-check.ps1` 的暂存区 Betterleaks 扫描：不再先把 `git diff --cached` 捕获为变量/数组再重放，也不给 git diff 加 `2>&1`（PowerShell 会改写对象流导致 `invalid Git file header`）；改为直接管道 `& git diff --cached ... | & betterleaks @stagedArgs 2>&1`。已用临时 `GIT_INDEX_FILE` 暂存真实改动验证 `betterleaks (staged)` PASS 且脚本退出码 0。
- 占位检查排除 `.memory/archive`（脚本 `--glob '!.memory/archive/**'`），并同步 5.4、适配提示词、README、环境检查 C09 与 `state/verify.md` 示例，避免归档原文中的 `TODO(project)` 示例误报；5.4 注明 lychee 活动列表可按项目增补 `.memory/rules.md`、`state/*.md`、`archive/INDEX.md` 等。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.2.1`；README/升级指南同步版本；反馈临时文件名 `UPSTREAM_FEEDBACK_MEMORY_SYSTEM_1_2_0.md` 已按用户要求删除且不纳入提交。

### 目标项目合并矩阵（1.2.0 → 1.2.1）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据 | 仅将 `template_release` 改为 `1.2.1`（`memory_schema` 保持 `1.0.0`） |
| `scripts/session-check.ps1` | 参考脚本修复 | 暂存区 Betterleaks 改为直接管道（不加 `2>&1`/不先捕获变量）；占位检查加 `--glob '!.memory/archive/**'`；保留项目自定义检查（如测试/构建） |
| `doc/ai-development-workflow.md` | 文档 | 合并 5.4 的 PowerShell 暂存区管道注意项、归档占位排除与 lychee 活动列表补充说明 |
| `ENVIRONMENT_CHECKLIST.md` | 检查清单 | C09 占位检索加 `--glob '!.memory/archive/**'`；保留项目检查项 |
| `doc/memory-audit-snippets.md` | 无变化 | 无需动作 |
| `.opencode/commands/*` | 无变化 | 无需动作 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.2.0 → 1.2.1）

- 与 `1.0.0`–`1.2.0` 的 `memory_schema` 完全兼容；仅修复 PowerShell 暂存区扫描管道与占位检索范围，不新增依赖或改变脚本只读/退出码契约。

## [1.2.0] - 2026-12-28

次要版本：`memory_schema` 保持 `1.0.0`；参考下游 `chunk-deliver` 的一键收尾脚本，新增默认 PowerShell 7+ 的项目本地化会话启动/收尾脚本参考与适配建议。

### 1.2.0 新增与变更

- 新增模板参考脚本 `template/scripts/session-check.ps1` 与根自举适配版 `scripts/session-check.ps1`（默认 PowerShell 7+）：只读输出 `PASS`/`FAIL`/`SKIP`，覆盖 `git status --short --branch`、`git diff --check`、可选 Betterleaks 记忆/命令与暂存区扫描（含 `--redact --no-banner --log-level warn --validate=false --analyze=false` 与 `.betterleaksignore`）、`markdownlint-cli2`、`lychee`（活动文档 + 排除 `.memory/archive` 的全仓库）与 `TODO(project)` 占位检查；缺失可选工具记 `SKIP`，核心工具缺失或检查失败记 `FAIL`，退出码 `0`/`1`；支持 `-SkipBetterleaks`/`-SkipGit`，项目可按实际路径、工具链与 shell 裁剪/改写。
- 工作流新增 5.4「高频启动/收尾脚本（项目适配建议）」，同步 5.3 命令速查、10.1 配置清单、10.6 恢复验收、11 相关文件与人类审查要点；明确脚本是可选参考，不绑定 shell/项目技术栈，不自动 commit/push/修复，不阻塞核心闭环。
- `AGENTS.md`（根/模板）工具链与常用命令、根/模板 `state/verify.md`、README 复制清单/设计约定、适配提示词（新增本地化会话脚本步骤与验证）同步；根/模板 `.memory/VERSION` 更新 `template_release: 1.2.0`，README/升级指南同步版本。

### 目标项目合并矩阵（1.1.1 → 1.2.0）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据 | 仅将 `template_release` 改为 `1.2.0`（`memory_schema` 保持 `1.0.0`） |
| `scripts/session-check.ps1` | 新增可选参考 | 新项目按需复制并本地化；已有项目可按需新增或使用其他 shell 实现等价脚本；保留项目路径与工具链检查 |
| `doc/ai-development-workflow.md` | 文档 | 合并 5.3/5.4/10.1/10.6/11 与审查要点；保留项目本地化 |
| `AGENTS.md` | 条件合并 | 工具链/常用命令补充可选会话脚本说明；保留项目不变量/地图/提交规范；已精简可只保留简短提示 |
| `.memory/state/verify.md` | 可选说明 | 若项目采用会话脚本，可在最小命令中列出调用命令；保留项目检查命令 |
| `ENVIRONMENT_CHECKLIST.md` | 无变化 | 无需动作 |
| `.betterleaksignore` | 无变化 | 无需动作 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.1.1 → 1.2.0）

- 与 `1.0.0`–`1.1.1` 的 `memory_schema` 完全兼容；会话脚本为可选参考，不新增核心或工具运行时依赖，未采用脚本的项目仍可按 `AGENTS.md`/`state/verify.md` 最小命令运行。

## [1.1.1] - 2026-12-28

补丁版本：`memory_schema` 保持 `1.0.0`；吸收 `telegram-iv-bot` 对 `1.1.0` 的升级反馈，完善 Betterleaks 静默输出与版本解析说明。

### 1.1.1 修复与文档完善

- 依据反馈在文档、检查清单、命令与审计片段的 Betterleaks 扫描命令加入 `--log-level warn`（抑制 `INF` 级别的 `starting scan`/`scanned` 日志，保留 `WRN`/`ERROR`，退出码语义不变；需要查看扫描日志时去掉该参数）；同步根/模板工作流 10.4、`ENVIRONMENT_CHECKLIST.md`、`AGENTS.md` 常用命令、`/memory-audit`、`memory-audit-snippets.md`、`state/verify.md` 与 README。
- 说明 `betterleaks -V` 输出为裸 SemVer（如 `2.0.3`，无命令名前缀）；C06a、工作流与恢复步骤按主版本 ≥ 2 判定，便于后续脚本解析。
- 保持 `betterleaks`「可选安全增强」定位：缺失 `INFO`、不阻塞核心闭环，未安装时 `/memory-audit` 回退 `rg` 正则。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.1.1`；README/升级指南同步当前版本；临时反馈文档不纳入提交。

### 目标项目合并矩阵（1.1.0 → 1.1.1）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据 | 仅将 `template_release` 改为 `1.1.1`（`memory_schema` 保持 `1.0.0`） |
| `doc/ai-development-workflow.md` | 文档 | 合并 10.4/10.6 的 `--log-level warn` 与裸 SemVer 说明；保留项目本地化 |
| `ENVIRONMENT_CHECKLIST.md` | 检查清单 | C06a 与执行规则补充 `--log-level warn` 与裸 SemVer 说明；保留项目 P01–P05/W07 等本地检查 |
| `.opencode/commands/memory-audit.md` | 命令模板 | 第 11 步 betterleaks 命令加 `--log-level warn`；已定制按语义合并 |
| `doc/memory-audit-snippets.md` | 可选文档 | 第 4 节命令加 `--log-level warn`；按语义合并 |
| `AGENTS.md` | 条件合并 | 若保留 betterleaks 命令，补 `--log-level warn` 与裸 SemVer 说明；已精简可只保留可选说明 |
| `.memory/state/verify.md` | 可选检查命令 | 若启用 betterleaks 扫描，命令加 `--log-level warn`；保留项目检查命令 |
| `.betterleaksignore` | 无变化 | 无需动作 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.1.0 → 1.1.1）

- 与 `1.0.0`–`1.1.0` 的 `memory_schema` 完全兼容；`--log-level warn` 仅减少 `INF` 日志，不改变退出码或命中处理；不新增依赖或强制安装要求。

## [1.1.0] - 2026-12-28

次要版本：`memory_schema` 保持 `1.0.0`；引入以 Betterleaks v2+ 为工具基线的可选泄露扫描工作流与可接受字串处理，新增 `.betterleaksignore` 注释基线。

### 1.1.0 新增与变更

- 模板/根 `doc/ai-development-workflow.md` 新增 10.4「泄露扫描与可接受字串处理（Betterleaks）」：可选安全增强定位、放在 `markdownlint` 等质量检查之前的时机、目录/暂存区只读命令、`--redact --no-banner --validate=false --analyze=false` 强制要求、禁止 `-v`/`-a` 与直接 `fs .`（会包含 `.git`）、退出码 `0`/`1`/`2` 语义；命中时 AI 只报告路径/行号/规则 ID 并停止；可接受字串须用户确认后按最小范围处理（单行 `betterleaks:allow` → `.betterleaksignore` 精确值指纹 → 项目自维护 `.betterleaks.toml` 路径过滤），AI 不得自行判定或添加忽略。
- 新增根与模板 `.betterleaksignore`（仅注释基线，说明显式 `--ignore-file`、禁止写入真实凭据/原值及生成方式）；README 复制步骤/验证/环境分级与设计约定同步，新增模板文件复制步骤。
- `ENVIRONMENT_CHECKLIST.md` 根/模板新增「安全增强（可选推荐）`betterleaks`」分级与 **C06a 泄露扫描**（位于 C06 与 C07 Markdown 检查之间；缺失 `INFO`，命中/扫描错误 `FAIL`，只报告位置并提示按工作流第 10.4 节处理；既有 C07–C10 编号保持不变以免记忆引用漂移）；各系统工具检查加入 `betterleaks`，最终报告模板新增安全扫描行。
- `/memory-audit` 第 11 步与 `memory-audit-snippets.md` 第 4 节：优先调用 `betterleaks`（未安装回退 `rg` 正则），统一只报告位置并提示真实凭据/可接受字串两类处理，不自行放行。
- `AGENTS.md`（根/模板）工具链与提交规范补充可选泄露扫描；`.memory/state/verify.md`（根/模板）补充扫描条目；根自举验证命令与升级指南校验步骤将泄露扫描放在 `markdownlint` 前。
- 章节编号调整：隐藏目录检索 10.4 → 10.5、新环境恢复 10.5 → 10.6；`.memory/README.md` 引用同步；升级指南当前版本、README 版本与根/模板 `.memory/VERSION` 更新为 `1.1.0`。

### 目标项目合并矩阵（1.0.5 → 1.1.0）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据 | 仅将 `template_release` 改为 `1.1.0`（`memory_schema` 保持 `1.0.0`） |
| `.betterleaksignore` | 新增可选基线 | 新项目复制；已有项目可新增仅注释基线，若已有条目则合并保留，不写入真实凭据/原值 |
| `doc/ai-development-workflow.md` | 文档 | 合并 10.3 更新与新增 10.4；隐藏目录/恢复步骤顺延为 10.5/10.6；保留项目工具链定制 |
| `ENVIRONMENT_CHECKLIST.md` | 检查清单 | 合并安全增强分级、新增 C06a 泄露扫描（C07–C10 编号不变）、各系统工具检查与最终报告模板；保留项目特定检查 |
| `.opencode/commands/memory-audit.md` | 命令模板 | 合并第 11 步优先 `betterleaks` 与命中提示；有定制按语义合并 |
| `doc/memory-audit-snippets.md` | 可选文档 | 合并第 4 节快速敏感检查；已改写则按语义合并 |
| `AGENTS.md` | 条件合并 | 补充工具链与提交规范中的可选泄露扫描；保留项目不变量/地图/提交规范；已精简则只同步简短规则 |
| `.memory/state/verify.md` | 可选检查条目 | 合并工作流安全条目（及项目如启用 betterleaks 时的最小命令）；保留项目检查命令 |
| `.memory/README.md` | 链接修正 | 隐藏目录引用 `10.4` → `10.5`；已精简按语义同步 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.0.5 → 1.1.0）

- 与 `1.0.0`–`1.0.5` 的 `memory_schema` 完全兼容，无需迁移记忆结构；`betterleaks` 为可选安全增强，缺失不阻塞核心闭环，未安装时 `/memory-audit` 回退 `rg` 正则。

## [1.0.5] - 2026-12-28

补丁版本：`memory_schema` 保持 `1.0.0`；修复已知预算例外解析对模板 HTML 注释示例的误判，并补齐片段语义一致性。

### 1.0.5 修复与文档完善

- 修复 `doc/memory-audit-snippets.md` 中已知预算例外解析：先剥离 HTML 注释示例，再按列表项精确提取文件名集合，不再用整节子串匹配；原因文本提到其它文件名不会误判。
- 同步 PowerShell 预算片段：解析 `state/verify.md`「已知预算例外（INFO）」（剥离注释、精确匹配）并区分已登记 `INFO` / 未登记 `WARN`；最短快速检查标注 `OVER-CHECK` 并提示完整判定见第 2 节/Python；`git check-ignore -v .memory` 增加 `LASTEXITCODE=1` 的 `OK: .memory not ignored` 提示。
- 模板/根 `state/verify.md` 示例改为占位符 `<相对路径>`、`<当前非空行>/<上限>`，并注明只有 HTML 注释外的列表项才有效；复核条件示例补充“模板规则变化或该文件结构变化时复核”。
- 审计片段文档补充路径命名规则（slug 仅 `[a-z0-9-]`、不含点号，版本用 `1-0-1`）与维护者自检说明；已用模板原始 `.memory` + 超限 `AGENTS.md` 临时夹具验证：仅注释示例输出 `WARN`，真实例外列表项输出 `INFO`。
- 模板与根 `docs/memory-audit-snippets.md`、README/升级指南当前版本同步。

### 目标项目合并矩阵（1.0.4 → 1.0.5）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据 | 仅将 `template_release` 改为 `1.0.5`（`memory_schema` 保持 `1.0.0`） |
| `.memory/state/verify.md` | 示例/说明 | 将已知预算例外示例改为占位符并注明“注释外列表项才有效”；若项目已填写真实例外，保留真实条目与项目检查命令 |
| `doc/memory-audit-snippets.md` | 可选文档修复 | 更新已知预算例外解析（剥离注释/精确匹配）与 PowerShell 片段；如已复制旧版片段，替换对应脚本/片段部分 |
| `AGENTS.md` | 无变化 | 无需动作 |
| `.opencode/commands/memory-audit.md` | 无变化 | 无需动作；语义与 1.0.4 一致 |
| `ENVIRONMENT_CHECKLIST.md` | 无变化 | 无需动作 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.0.4 → 1.0.5）

- 与 `1.0.0`–`1.0.4` 的 `memory_schema` 完全兼容；仅修复审计片段解析与文档占位示例，无需迁移记忆结构。

## [1.0.4] - 2026-12-28

补丁版本：`memory_schema` 保持 `1.0.0`；吸收 `chunk-deliver` 对 `1.0.3` 的反馈，明确预算例外登记、完整 AGENTS 章节恢复选项、审计片段衔接与未提交批次范围汇报。

### 1.0.4 改进与文档完善

- 新增可选的 `state/verify.md`「已知预算例外（INFO）」小节与登记格式（文件、当前非空行/上限、原因、复核条件）；`.memory/README.md`、升级指南、`/memory-audit` 与审计片段先查已登记例外，已登记输出 `INFO`（带原因），未登记超限输出 `WARN`。
- 更新 `AGENTS.md` 本地化/合并指南与补丁矩阵措辞：项目可选择精简摘要，也可在软预警例外下恢复/保留完整模板章节；按上下文选择并记录原因，不覆盖项目不变量/仓库地图/固定提交规范。
- `/memory-audit` 命令模板增加可选只读审计片段指引与输出语义（`ERROR`/`WARN`/`INFO`、敏感模式只报告位置）；审计片段文档增加最短快速检查（必需文件+预算+忽略规则），脚本支持已登记预算例外的 `INFO` 输出。
- 升级指南执行边界/结束步骤要求汇报未提交改动覆盖的 `template_release` 范围与已提交/未提交边界；多补丁合并提交时在提交正文注明覆盖范围。
- 同步模板与根自举对应文件，记录 1.0.4 devlog。

### 目标项目合并矩阵（1.0.3 → 1.0.4）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据 | 仅将 `template_release` 改为 `1.0.4`（`memory_schema` 保持 `1.0.0`） |
| `.memory/state/verify.md` | 新增可选小节 | 添加「已知预算例外（INFO）」小节；如项目已有等价记录位置（decision/devlog/其他）按语义保留，不覆盖项目检查命令 |
| `.memory/README.md` | 通用文案 | 合并已知预算例外登记说明与引用；已精简按语义合并 |
| `.opencode/commands/memory-audit.md` | 命令模板 | 未定制则同步可选审计片段指引/预算例外汇总语义；有定制按语义合并 |
| `doc/memory-audit-snippets.md` | 可选文档更新 | 合并最短快速检查与 INFO/WARN/已知例外处理；已复制/改写则按语义合并 |
| `AGENTS.md` | 条件合并 | 项目可保留精简摘要或恢复完整章节；只按需同步预算/链接措辞，不覆盖项目不变量/地图/提交规范 |
| `doc/ai-development-workflow.md` | 无变化/按需 | 合并项目已同步的相关说明（如有）；保留项目工具链定制 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.0.3 → 1.0.4）

- 与 `1.0.0`–`1.0.3` 的 `memory_schema` 完全兼容；按上表手动合并即可，无需迁移记忆结构。

## [1.0.3] - 2026-12-28

补丁版本：`memory_schema` 保持 `1.0.0`；吸收 `chunk-deliver` 对 `1.0.2` 的反馈，完善连续补丁升级、可选只读审计、隐藏目录链接检查与预算软预警说明。

### 1.0.3 改进与文档完善

- 升级指南执行边界补充：连续补丁升级建议每补丁验证后提交，或记录覆盖的 `template_release` 范围；升级分支通用示例 `chore/memory-system-upgrade`；保持默认不自动 commit/push 与临时文档不提交。
- 明确模板完整章节主要面向新项目；已有项目默认按「项目本地化审阅」压缩为摘要 + 链接，不要求逐字同步模板长段落；补丁合并矩阵增加「常见已本地化形态 / 建议动作」列。
- 新增可选只读机械审计片段 `doc/memory-audit-snippets.md`（必需文件/VERSION、索引链接与活动 handoff 覆盖、frontmatter/日期命名、当前焦点一致性、非空行预算、归档/旧路径、`git check-ignore`、敏感模式位置提示）；不替代 `/memory-audit` 语义审查、不强制运行时。
- 链接检查修正隐藏目录遍历风险：主检查显式包含活动 `.memory/` 文件，全仓库扫描 `.` 仅作补充并排除 `.memory/archive`；归档/工作流/审计说明同步。
- `AGENTS.md`/预算/审计口径明确 200 非空行为软预警而非硬失败；超限优先摘要化/拆分/归档，不删除项目不变量与仓库地图；后续模板变更优先给 `AGENTS.md` 加短句/链接而非完整规则段落。
- 文档/命令残留检查：`.memory/README.md` 命令表与模板/根 AGENTS、工作流、适配提示词、README 同步；根自举 `.memory` 记录 1.0.3 发布 devlog。

### 目标项目合并矩阵（1.0.2 → 1.0.3）

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据 | 仅将 `template_release` 改为 `1.0.3`（`memory_schema` 保持 `1.0.0`） |
| `AGENTS.md` | 条件合并 | 已精简/已声明提交规范的常见：只核对预算软预警措辞或链接，**不整段同步模板长章节**；保留项目不变量/地图/提交规范 |
| `.memory/README.md` | 通用文案 | 合并预算软预警/审计片段引用（若项目已精简按语义合并） |
| `.memory/archive/README.md` | 追加示例 | 合并隐藏目录链接检查说明与 `--exclude-path` 示例（按语义合并） |
| `doc/ai-development-workflow.md` | 文档 | 合并隐藏目录 lychee 示例与可选审计片段引用；保留项目工具链定制 |
| `doc/memory-audit-snippets.md` | 新增可选文档 | 如需要可选机械审计片段，复制并注明“非强制/不替代语义审查”；不复制不影响核心运行 |
| `.opencode/commands/memory-audit.md` | 命令模板 | 未定制则同步预算软预警与片段引用；有定制按语义合并 |
| `ENVIRONMENT_CHECKLIST.md` | 无变化 | 无需动作 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.0.2 → 1.0.3）

- 与 `1.0.0`/`1.0.1`/`1.0.2` 的 `memory_schema` 完全兼容；按上表手动合并即可，无需迁移记忆结构。

## [1.0.2] - 2026-12-28

补丁版本：`memory_schema` 保持 `1.0.0`；吸收 `chunk-deliver` 对 `1.0.1` 的升级反馈，减少运行期探测与重复规则维护。

### 1.0.2 修复与文档完善

- 提交约定改为**适配阶段一次性确定、运行期不探测历史**：`/commit` 命令只保留触发句；`AGENTS.md` 提交规范改为已声明规范/适配期确认；工作流指南删除重复探测步骤；适配提示词增加一次性确认提交约定并写入 `AGENTS.md`。
- 新增「规则权威落点」表（`.memory/README.md`）：明确写入权限/决策门/预算/归档、提交规范、环境工具链、操作流程的权威落点，其他位置只做摘要/引用。
- 升级指南新增「执行边界（先读）」「项目本地化审阅（必做）」：大型项目 `AGENTS.md` 非空行接近/超过 150 默认推荐精简版片段；项目本地化检查清单（提交规范/工具链/权限摘要/不变量去重/归档排除/非空行预算/本地化记录）；本地化覆盖项记录到升级 decision/devlog。
- 补齐归档链接检查的 `--exclude-path '.memory/archive'` 可复制示例与非空行预算统计示例。
- 新增「补丁版本目标项目合并矩阵」规范，并在本版本提供 `1.0.1 → 1.0.2` 合并矩阵。
- 其余 1.0.1 细节保持：非空行预算、归档断链例外、精简 AGENTS 片段、默认不自动 commit/push（临时升级/反馈文档不提交）。

### 目标项目合并矩阵（1.0.1 → 1.0.2）

| 文件 | 变更类型 | 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据 | `template_release` 改为 `1.0.2`（`memory_schema` 保持 `1.0.0`） |
| `.memory/README.md` | 通用文案 | 合并「规则权威落点」表与 `/commit` 命令表说明；项目已精简/改写时按语义合并 |
| `.memory/archive/README.md` | 追加示例 | 追加 `lychee --exclude-path '.memory/archive'` 示例（可语义合并） |
| `.opencode/commands/commit.md` | 命令模板 | 未定制则替换为触发句（删除运行期「先探测」）；有定制按语义合并 |
| `AGENTS.md` | 条件合并 | 删除运行期「先探测提交约定」；一次性确认/保留项目提交规范并写入本节；保留项目不变量/地图；已用精简版则无需整段同步 |
| `doc/ai-development-workflow.md` | 文档 | 合并运行期不探测、归档排除示例；保留项目工具链/环境版本定制 |
| `ENVIRONMENT_CHECKLIST.md` | 无变化 | 无需动作 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档原文与副本保持原样 |

### 兼容性（1.0.1 → 1.0.2）

- 与 `1.0.0`/`1.0.1` 的 `memory_schema` 完全兼容；目标项目按上表手动合并即可，无需迁移记忆结构。

## [1.0.1] - 2026-12-28

补丁版本：`memory_schema` 保持 `1.0.0`，仅更新 `template_release` 与模板文档/指南。

### 修复与文档完善

- 根据 `chunk-deliver` 真实 `0.1.0-prototype → 1.0.0` 升级反馈完善 `docs/upgrading-memory-system.md`：明确执行者默认不自动 commit/push；补充 devlog `title`/MD025、原文片段校验、handoff 状态与原始 `head`、旧路径引用政策、旧决策多日期处理与文档链接扫描、归档断链例外与复制保护、ENV/工作流合并注意。
- 大小预算与审计统一按**非空行**统计（`rg -c '\S'`），避免大项目因空行误报。
- `template/doc/ai-development-workflow.md`（及根自举副本）新增大型项目可选的「精简版 AGENTS 记忆章节」片段，指向 `.memory/README.md` 获取完整规则。
- 归档说明补充：归档原文相对链接可能断链属预期，不改写原文，链接检查排除 `archive/`；归档副本不得被后续模板复制覆盖。
- 根自举 `docs/upgrading-memory-system.md`、README 与 `.memory` 记录同步更新。

### 兼容性（1.0.0 → 1.0.1）

- 与 `1.0.0` 的 `memory_schema` 兼容；目标项目按 `template_release: 1.0.0 → 1.0.1` 合并文档/指南即可，无需迁移记忆结构。

## [1.0.0] - 2026-12-28

首个正式版本。模板仓库自身已在根目录自举接入同一套记忆系统；`template/` 为自包含的目标项目产物，设计哲学只保存在模板仓库 `docs/`，不随模板分发。

### 新增

- 可配置记忆写入权限等级 L0–L3（默认 L2）、写入决策门、来源标签（`[stated]`/`[observed]`/`[inferred]`/`[suggested]`）与复发门槛。
- `state/pending.md` 待确认草稿（`proposal_status`/`evidence_source` 分离、确认留痕、超限/积压与归档规则）。
- `rules.md` 精选规则/死路索引与详情（状态、最后验证、必填 `reopen_when`、可选 `error_signature`/`env_snapshot`、失效保留历史）。
- `incidents/` 事故边界与模板（临时止血与根治修复分离、环境指纹、时间线、假设与实验）。
- `decisions/`、`devlog/`、`handoffs/` 日期分片 `YYYY/MM/YYYYMMDD-<slug>.md`；`handoffs/` 支持 `(task, branch, worktree)` 现场唯一性与 `done`/`abandoned`。
- `archive/` Cold 归档与 `archive/INDEX.md`（决策、规则、handoff、事故、devlog、已解决 open-issues、已处理 pending 等原文保留）。
- 渐进式读取、冷热分层、信任层级、证据优先序、大小预算与可选独立继任演练（`/memory-audit succession`）。
- `.memory/VERSION` 记忆格式与模板发布版本标记。

### 变更

- 相对 0.x 原型：`/resume` 默认只读汇报、`/checkpoint` 只覆写 `current.md` 当前焦点、`/recap` 固化交接并同步索引/状态；`opencode.json` 增加拒绝 `git push` 的权限配置。
- 记忆文件与命令统一为简体中文优先；模板产物不再包含设计哲学副本；根目录统一使用 `docs/`，不创建 `doc/`。
- 根仓库自身已按 1.0.0 模板自举接入（根 `AGENTS.md`、`.memory/`、`.opencode/commands/`、`opencode.json`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`）。

### 兼容性

- `memory_schema: 1.0.0`：首次正式记忆格式版本；`0.1.0-prototype` 原型项目需按升级指南手动迁移（不自动重写历史记录）。

## [0.1.0-prototype] - 2026-12-28（tag `v0.1.0-prototype`，初始提交 `94ddc34`）

原型记忆系统：扁平 `decisions/NNNN-slug.md`、`devlog/YYYY-MM-DD.md`、`handoffs/YYYY-MM-DD-slug.md`，无 `rules.md`/`incidents/`/`pending.md`/`archive/`/`VERSION`；未提供版本化升级契约，仅作为历史基线。
