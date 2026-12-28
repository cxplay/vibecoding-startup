# 记忆系统版本与升级指南

本文件供模板维护者与使用过 `vibecoding-startup` 模板的目标项目参考，说明版本标记、兼容性规则与升级操作。它属于模板仓库维护者/升级文档，**不随 `template/` 分发**；模板运行本身不需要读取本文。

## 执行边界（先读）

- 升级前确认工作树干净并创建升级分支（通用示例名 `chore/memory-system-upgrade`）+ 本地备份 tag；指纹/结构不明确时停止并询问，不猜测迁移。
- 只修改模板/记忆/文档/配置；不修改业务代码与项目权威规格；不静默删除/改写历史记忆。
- 升级执行者默认不自动 `git commit`/`git push`；由用户审阅后按项目规范在升级分支提交（不 push）。**连续补丁升级**时建议每个补丁验证通过后提交一次；若用户选择合并提交，在升级 decision/devlog 中写明覆盖的 `template_release` 范围（如 `1.0.0 → 1.0.2`）。**升级结束汇报时应说明当前未提交改动覆盖的 `template_release` 范围（如 `1.0.1 → 1.0.3`）及已提交/未提交边界**，方便用户决定是否一次提交；若一次提交包含多个补丁，提交正文注明覆盖范围。临时升级文档/反馈文档不纳入提交，由用户决定保留或删除。
- 归档原文保持原样（相对链接可能断链，不改写归档原文），归档副本防止被后续模板复制覆盖。
- 详细步骤见下文；项目已有成熟约定（提交规范、工具链、较长 AGENTS 等）时按本文「项目本地化审阅」优先保留项目约定。
- **AI 辅助升级**：可以把上游公开地址 `https://github.com/cxplay/vibecoding-startup` 与上游 README「升级（推荐交给 agent）」提示交给目标项目 agent，让它读取上游 `template/.memory/VERSION`、`CHANGELOG.md` 与本文，先只读汇报升级方案（含从当前版本到目标版本的全部中间合并矩阵），经用户确认后按矩阵语义合并；默认不自动 commit/push，只使用上游 `template/` 产物，不复制上游根 `.memory/`/`LICENSE*`/`docs/` 等非模板文件，不猜测 `memory_schema` 迁移，并保留目标项目写入权限等级与本地化。

## 1. 版本概念

| 版本 | 标记位置 | 含义 |
|---|---|---|
| 模板发布版本 | 本仓库 Git tag（如 `v1.0.0`）与 [`CHANGELOG.md`](../CHANGELOG.md) | 整个 `template/` 产物（文档、命令、配置、检查清单）的发布版本 |
| 记忆系统格式版本 | `.memory/VERSION` 的 `memory_schema` | `.memory/` 目录结构、frontmatter 字段、状态枚举、命名与升级规则的兼容版本 |
| 模板来源版本 | `.memory/VERSION` 的 `template_release` | 目标项目最近一次升级（或初始适配）所依据的模板发布版本，仅记录一个值；用于查发布说明 |
| 目标项目版本 | 目标项目自己的发布体系 | 与模板/记忆系统无关，不由模板管理 |

`template/.memory/VERSION` 与模板仓库根 `.memory/VERSION` 使用相同纯文本键值格式：

```text
memory_schema: 1.0.0
template_release: 1.6.0
```

- 它是元数据，不属于冷启动必读记忆；`/memory-audit` 与升级流程会读取它。
- 目标项目适配/升级后应保持该文件更新；不要把它当作业务项目版本号。

## 2. Schema 版本规则（SemVer）

- **Major**：破坏兼容的结构、字段、状态枚举、路径命名或命令语义变更；目标项目需要按迁移指南处理后再合并。
- **Minor**：向后兼容的新增可选字段、模板、命令增强、文档/规则补充；目标项目可合并对应文件或手工同步。
- **Patch**：文字修正、链接/检查修复、无结构影响的修正。

模板发布版本可以独立于 `memory_schema` 递增（例如模板 `1.1.0` 仍使用 `memory_schema: 1.0.0`）。`template_release` 按模板发布 SemVer 更新：模板发布 Major 不强制 `memory_schema` Major，但 `memory_schema` Major 变化时必须同步更新 `template_release` 到提供该迁移的模板版本。

## 3. 通用升级流程（目标项目）

模板是手动复制产物，不是依赖包；升级必须由用户/维护者显式执行，**不得自动重写目标项目历史记忆**。

1. **确认版本**：读取目标项目 `.memory/VERSION` 的 `memory_schema`/`template_release`；对照本仓库 `CHANGELOG.md` 与本文判断兼容性。若 `.memory/VERSION` 缺失，**不要直接假定为 0.x**：先核对是否匹配原型指纹（存在扁平 `decisions/NNNN-*.md` / `devlog/YYYY-MM-DD.md` / `handoffs/YYYY-MM-DD-*.md`，且无 `rules.md`/`state/pending.md`/`archive/`）；指纹匹配才按第 4 节迁移；指纹不明或结构混合则停止并询问用户/维护者，不自动推断。
2. **准备工作**：提交/备份目标项目当前状态；在被保护的分支或可回滚工作区操作；保留目标项目已有的 `AGENTS.md` 定制、决策、日志、事故、归档与数据。
3. **按主要版本处理**：
   - 同一 major：按 changelog 合并模板文档/命令/配置/规则；保留目标项目自定义内容；不要覆盖已有历史记忆。
   - major 变化：按对应迁移指南逐项处理结构/字段/命名迁移，确认无误后再更新 `memory_schema`。
   - 当前 `/memory-audit` 支持的 `memory_schema` 为 `1.x`（当前模板发布 1.6.0，`memory_schema` 1.0.0）；遇到更高 major 或无法识别的格式应停止升级并询问维护者，不猜测迁移。
4. **手动合并**：`AGENTS.md`、`.memory/README.md`、`opencode.json`、命令与检查清单可能与目标项目已有定制冲突，需人工合并；不得盲目覆盖。升级过程中的编辑/验证由执行者完成；**默认不自动 `git commit`/`git push`**：由用户审阅改动后，按项目提交规范在升级分支显式暂存并提交（若用户明确要求执行者提交，也只在升级分支按项目规范提交，不 push）。
5. **更新版本标记**：完成结构迁移并通过验证后，再创建/更新 `.memory/VERSION`（`memory_schema` 与 `template_release` 同步为目标版本；迁移前不要提前写入 1.0 的 `VERSION`）。`template_release` 只记录最近一次升级所依据的模板版本。
6. **验证与记录**：运行 `/memory-audit`、`markdownlint-cli2`、`lychee --offline` 与占位检索（如有）；如已安装 `betterleaks`，按工作流第 10.4 节先运行泄露扫描（可接受字串由用户确认后最小范围处理，缺失可跳过）；若目标项目已有本地化 `scripts/session-check.ps1`，在 `git add` 暂存后运行并确认暂存区 Betterleaks 为 `PASS`（`SKIP` 说明原因，门禁 `FAIL` 停止；无脚本时用 `state/verify.md` 最小命令兜底；分批原子提交可用 `-StagedOnly` 仅补跑暂存区门禁）；按目标项目记忆写入权限等级记录升级结论（L0 仅提醒；L1 确认后写；L2 下 `decisions/` 正式条目需用户确认、未确认候选写入 `state/pending.md`；L3 按路由自动写入并汇报；`devlog/`/`handoff/` 按等级记录）；旧历史/归档保持可追溯；结束汇报当前未提交改动覆盖的 `template_release` 范围与已提交/未提交边界（多补丁合并在一个提交时在提交正文注明覆盖范围）。
7. **回滚**：如升级失败，使用 git 回退未提交变更或恢复升级前提交；不要删除旧记忆规避问题。

### 3.1 项目本地化审阅（必做）

模板文字是默认参考，**项目自身的 `AGENTS.md` 与明确约定优先**；合并模板章节后请按项目语言/约定本地化，删除与项目已有约定重复或冲突的模板措辞。**完整模板章节主要面向新项目；已有项目默认按本节压缩为摘要 + 链接，不要求逐字同步模板长段落**（补丁合并矩阵列出各文件常见已本地化形态，供快速跳过或按语义合并）：

- **AGENTS.md 规模**：已有 `AGENTS.md` 非空行接近或超过 150 时，可**按项目上下文选择**：无损按需拆分（`/agents-md-slice` 到 `doc/agents/`，根保留常驻核心与按需索引/同名存根，详见 `doc/ai-development-workflow.md`「AGENTS.md 按需无损拆分」；默认先评估此方案并需用户确认），或使用 `doc/ai-development-workflow.md`「大型项目精简版 AGENTS 记忆章节（可选）」有损片段（仅用户明确接受摘要压缩时），或在软预警例外下恢复/保留完整模板章节（对需要完整规则常驻的 agent 同样合理）。不要把所有项目都强制压缩；所选方式与原因记录到升级 decision/devlog，超出软预算时按「已知预算例外（INFO）」登记到 `state/verify.md`。
- **已拆分 AGENTS 的项目**：以根 `AGENTS.md` 的 `<!-- agents-md-slice:index -->`/`## 按需加载索引` 识别拆分形态；模板通用章节的更新按索引合并到对应 `doc/agents/` 切片（不写回根），根只同步按需索引/同名存根逐字摘录与说明，不整文件覆盖切片；判断是否拆分/覆盖前先读取现有索引与基线。
- **模板本地化**：已完成再本地化（`/template-localization` 基线写入 `state/verify.md`「模板本地化基线（可选）」）的项目，升级时保留该基线、本地化记录与既有拆分/精简形态；合并对齐后按需运行 `/template-localization [<目标层级根目录绝对路径>]` 做增量本地化并更新 `base_template_release`（局部运行不推进全量基线；不自动链式执行）。
- **提交规范**：项目已有固定约定时，在 `AGENTS.md` 中只保留项目规范并删除「探测历史」/默认格式冗余；运行期直接执行，不再探测历史提交风格（仅适配阶段一次性确认并写入）。
- **工具与命令名**：保留项目实际命令名/工具链（`opencode` vs `opencode-cli`、fnm、PowerShell 版本、Go 版本等），不要用模板通用描述覆盖。若项目将 `markdownlint-cli2`/`lychee` 等质量工具设为必需（缺失 `FAIL`），需同步本地化 `AGENTS.md`/工作流 5.4 的 `SKIP` 示例与本地化脚本中对应的 `-Optional`；模板参考默认把这些工具视为可选。
- **写入权限**：只保留用户选择的等级与必要摘要，完整 L0–L3/写入决策门/预算链接到 `.memory/README.md`。
- **项目不变量**：只维护一份（`AGENTS.md`）；`state/verify.md` 只放链接与最小检查命令，不重复长文。
- **归档/链接检查**：链接检查排除 `.memory/archive/` 作为预期例外（见下文示例）；不为了修链接改写归档原文。
- **预算**：统一按非空行统计；超限时优先摘要化/拆分/归档，不删除项目不变量与仓库地图。
- **本地化记录**：在升级 decision/devlog 中记录「哪些模板规则被项目本地化/覆盖」（如提交规范固定化、精简 AGENTS、归档排除、工具链），便于后续补丁升级判断合并冲突点。

## 4. 原型 `0.x` → 1.0.0 迁移说明

原型基线为初始提交 `94ddc34`（tag `v0.1.0-prototype`；`template/.memory` 仅含 `README.md`、`index.md`、`decisions/`、`devlog/`、`handoffs/README.md`、`state/current.md`、`state/open-issues.md`、`state/verify.md`）。旧原型没有 `VERSION`、`rules.md`、`incidents/`、`pending.md`、`archive/`，路径为扁平命名。确认指纹匹配后，升级到 1.0.0 建议按以下步骤**手工迁移**（日期类文件 slug 仅允许小写英文字母、数字、连字符 `[a-z0-9-]`，**不含点号**；版本号用 `1-0-1` 而非 `1.0.1`）：

1. **不要覆盖旧历史**：先提交/备份现有 `.memory/`；保留旧文件内容作为原始证据，必要时先将旧文件移入临时备份目录。
2. **补齐 1.0.0 结构**（先不要写入 `VERSION`）：
   - 从新模板复制 `.memory/README.md`、`index.md`、`rules.md`、`decisions/TEMPLATE.md`、`devlog/TEMPLATE.md`、`handoffs/README.md`、`handoffs/TEMPLATE.md`、`incidents/README.md`、`incidents/TEMPLATE.md`、`archive/README.md`、`archive/INDEX.md`、`state/pending.md` 与 `state/current.md`/`verify.md`/`open-issues.md` 的空白结构；**不要直接覆盖目标项目已有 `state/current.md`/`verify.md`/`open-issues.md`**，需合并保留其项目内容。
   - 保留并合入目标项目已有 `state/verify.md` 的项目检查命令与任何自定义规则；旧 `state/open-issues.md` 的未解决项合并保留（已解决项按需标注并可归档），不得丢弃。
   - 复制 1.0.0 的命令模板（`.opencode/commands/`）、`AGENTS.md` 通用章节、`opencode.json` 的 `compaction`/`permissions`、`ENVIRONMENT_CHECKLIST.md` 与 `.markdownlint-cli2.jsonc`，与目标项目已有内容手工合并；新模板含可选 `/agents-md-slice`、`/template-localization` 命令，核心 6 个命令必保留、可选命令按项目需要取舍。
   - **复制保护**：先复制/合并活动文件，再放置归档副本；后续复制模板文件时不得覆盖 `.memory/archive/` 下已归档原文（如使用递归复制，先排除 `archive/`）。合并 `ENVIRONMENT_CHECKLIST.md` 时保留目标项目已有的系统检查编号（W/L/M 等），只重写/合并通用 C 系列检查；合并 `doc/ai-development-workflow.md` 时保留项目工具链/环境版本说明（Go/fnm/OS 等），不要把通用指南整文件覆盖项目定制。大型项目可将 `AGENTS.md` 记忆章节压缩为摘要+指向 `.memory/README.md`（精简版片段见模板工作流指南），避免既有的长 `AGENTS.md` 再膨胀。
3. **迁移旧记忆文件**（建议逐个手工移动/重命名，旧内容进入新结构并更新索引，不要静默丢失；**`last_verified` 保留原记录日期或标 `needs_review`，禁止刷成迁移当天**）：
   - `decisions/NNNN-slug.md` → `decisions/YYYY/MM/YYYYMMDD-<slug>.md`；按新模板补必填 `id`（建议 `YYYYMMDD-<slug>`）、`date`、`title`、`status`（历史已接受用 `accepted`）、`scope`、`last_verified`（原日期或 `needs_review`）、`reopen_when`、`cues`、`refs` 等元数据；旧编号保留在正文/refs 中便于追溯。若原决策有多个日期（初版 + 补充），路径/frontmatter 的 `date` 取旧索引或最后更新日期，并在正文/refs 保留所有原始日期说明，不丢弃初版日期。
   - `devlog/YYYY-MM-DD.md` → 按主题拆分为 `devlog/YYYY/MM/YYYYMMDD-<slug>.md`（单主题单文件），补 `date`/`title`/`status`（`active`）/`last_verified`（原日期，无法确认标 `needs_review`）/`task`/`cues`/`refs`；内容保持原意，可标注迁移来源。
     - **标题/格式**：`title` 放在 frontmatter 作为标题（Markdown lint 的 `MD025` 会把 frontmatter title 计为 H1）；**不要再在正文添加同名的 `# H1`**，可保留原 `##` 小标题或直接从正文开始。`refs` 保留原按日路径 `devlog/YYYY-MM-DD.md` 作为追溯来源；拆分后用脚本或抽查确认每个原 `##` 正文片段完整出现在新文件中，不丢段落/数字/commit。
   - `handoffs/YYYY-MM-DD-<slug>.md` → `handoffs/YYYY/MM/YYYYMMDD-<slug>.md`，补必填 `status`、`date`、`task`、`branch`、`worktree`（可选）、`head`、`refs`，并与 `state/current.md` 的当前焦点指针一致。
     - **状态与 `head`**：结合 `git log`、后续提交/文档判断历史 handoff 是否已完成/被取代（`done`/`superseded`），仍待继续才用 `active`；`head` 保留该交接记录时的原始 HEAD（不要改成升级时 HEAD），并在正文/迁移说明写明判断依据。
   - `state/current.md`：合并保留「项目现状」；旧版「已完成」内容移入 devlog 或归档，旧版「已知漂移」移入 `open-issues.md` 或归档；旧版「当前工作/下一步」如仍有效则转为活动 handoff/新 `current.md` 的当前焦点（或保留在交接文档），旧内容不要丢失。
   - `index.md`：按 1.0.0 重新整理为当前状态入口 + 决策表 + 活动 handoff 表（含 task/现场）；历史项可按归档规则处理并登记 `archive/INDEX.md`。
4. **保留与去重**：旧 `state/verify.md` 只保留检查命令/链接；旧决策/日志/交接的重复历史可保留在归档或原路径并在 `index.md`/归档索引登记，不静默删除；事故/规则如需新增按 1.0.0 模板补记；重命名/移动后扫描 **`.memory/`、`AGENTS.md`、`README.md`、`doc/`** 中指向旧 `decisions/NNNN-*` / 旧扁平 devlog/handoff 的引用并更新（旧路径只允许保留在 `refs`、归档原文或迁移说明中，不作为活动链接；扫描时区分这些位置，避免误报）。
   - 归档旧原型原文后核对与升级前快照一致（如 `git diff`/哈希比对），防止后续模板复制误覆盖归档副本。
5. **验证与写入版本**：运行 `/memory-audit` 检查结构、链接、索引、版本标记与跨文件引用；人工审查新旧记忆对照；将迁移记录写为一条决策或 devlog；确认通过后再创建 `.memory/VERSION`，写入 `memory_schema: 1.0.0` / `template_release: 1.6.0`（不在迁移前提前写入；如仅按当前参考版本填写，以上游 `template/.memory/VERSION` 为准，并核对与根 `.memory/VERSION` 一致）。

## 5. `/memory-audit` 版本检查

`/memory-audit` 会检查 `.memory/VERSION` 是否存在、字段格式是否合法，并按当前支持范围（`memory_schema` 1.x）核对关键结构（`rules.md`、`incidents/`、`state/pending.md`、`archive/`、日期分片等），提示：

- 缺失 `VERSION`：疑似 `0.x` 原型或未完成适配，需先对照原型指纹与本文第 4 节，不自动视为 0.x；
- `memory_schema` 主版本不在当前支持范围（非 1.x）或与目录结构明显不符（声明 1.x 但缺少关键结构）：先按对应版本的升级/迁移文档处理；遇到未知 major 停止并询问；
- 若模板仓库同时存在根 `.memory/VERSION` 与 `template/.memory/VERSION`，两者应一致；
- 不得自动修改版本号或自动迁移历史记忆，需用户确认。
- 行数/预算检查统一按**非空行**计数（忽略空行，可用 `rg -c '\S' <文件>` 统计）；大型项目已有的 `AGENTS.md` 可能接近或超过 200 非空行，优先保持精简/摘要化，而不是为满足预算删除不变量。

归档说明：归档原文按设计保留原样，移动到 `archive/` 后其中的相对 Markdown 链接可能失效；**不要为了修链接改写归档原文**，链接检查可排除 `archive/` 并把它当作预期例外，检索/溯源使用 `archive/INDEX.md` 与 `rg --hidden --no-ignore`。

### 5.1 归档链接检查排除示例（注意隐藏目录）

**主检查应显式列出活动文档与活动记忆文件**：`.memory/` 是隐藏目录，不能假设 `lychee .` 会遍历到它（不同版本/忽略配置行为可能不同）。

```powershell
# 主检查：显式包含活动文档与活动记忆（示例；按项目实际活动文件补充）
lychee --offline --no-progress doc/ai-development-workflow.md .memory/README.md .memory/index.md AGENTS.md
# 可再显式加入 .memory/state/*.md、.memory/rules.md 等；已按需拆分时加入 doc/agents/*.md
# 全仓库扫描作为补充：排除归档；确认当前 lychee 版本对隐藏目录的遍历行为
lychee --offline --no-progress --exclude-path '.memory/archive' .
```

`--exclude-path` 的值按正则匹配（当前 lychee 支持）；也可按项目需要配置 `.lycheeignore`（确保仍排除 `.memory/archive/`）。全仓库链接扫描报归档断链属于预期，不算升级失败；活动记忆与正式文档链接必须全部有效。

### 5.2 非空行预算统计示例

```powershell
# 常规预算文件（非空行；忽略空行）
$files = @('AGENTS.md','.memory/README.md','.memory/index.md','.memory/archive/INDEX.md','.memory/state/current.md','.memory/state/verify.md','.memory/state/open-issues.md','.memory/state/pending.md')
foreach ($f in $files) { if (Test-Path $f) { "{0}: {1} 非空行" -f $f, ((Get-Content $f | Where-Object { $_ -match '\S' }).Count) } }
# 单份 handoff 与 rules.md 顶部索引（≤50 非空行）按需单独统计/人工核对
```

注：`rules.md` 的预算只约束顶部索引表（≤50 非空行），详情按需读取；`AGENTS.md` 非空行接近上限时可选择 `/agents-md-slice` 无损按需拆分、精简摘要或（在软预警例外下）保留/恢复完整章节，后续模板变更优先只给 `AGENTS.md` 加短句/链接（不追加完整规则段落），**不删除项目不变量与仓库地图**。200 非空行是软预警而非硬失败：确有必要保留的关键内容导致略超时，请在 `state/verify.md`「已知预算例外（INFO）」小节登记（文件、当前非空行/上限、原因、复核条件），`/memory-audit` 对已登记例外输出 `INFO`、对未登记超限输出 `WARN`，不强删内容。`/agents-md-slice` 拆分后的切片不设强制预算，但报告根+切片总非空行/bytes（单切片 >200 提示复核）；`/template-localization` 本地化基线为 `state/verify.md` 可选小节（≤12 非空行），不改变 `memory_schema`。

### 5.3 可选只读机械审计片段

可使用模板 `doc/memory-audit-snippets.md` 提供的可选、只读、零强制依赖的检查片段（必需文件/`VERSION` 字段、索引链接与活动 handoff 覆盖、frontmatter/日期命名、当前焦点一致性、非空行预算、归档/旧路径、`git check-ignore`、敏感模式位置提示）。它只辅助 `/memory-audit` 的机械检查，不替代语义审查，也不要求额外运行时。

## 6. 发布维护者清单（模板仓库）

1. 更新 `template/.memory/VERSION` 与根 `.memory/VERSION`（`memory_schema` 仅在格式兼容性变化时改；两处保持一致）。
2. 更新 `CHANGELOG.md`（版本、日期、意义、兼容性、tag 名）与必要的升级/迁移说明；将 `[Unreleased]` 中所有随本次 tag 发布的条目（含仓库级 CI/文档修复）并入新版本小节，确认对应 `## [X.Y.Z]` 小节覆盖 tag 内容，避免 release notes 遗漏；无剩余条目时移除空 `[Unreleased]`。
3. 按本仓库 `AGENTS.md` 与 `README.md` 同步根自举文件与 `template/` 对应文件；显式核对根 `docs/ai-development-workflow.md` 与 `template/doc/ai-development-workflow.md`（路径差异除外内容同步）、根与模板 `AGENTS.md`/`.memory/README.md`/`ENVIRONMENT_CHECKLIST.md`/`.opencode/commands/**`/`opencode.json`/`.markdownlint-cli2.jsonc`。
4. 运行 `markdownlint-cli2`、`lychee --offline`（显式包含活动 `.memory` 文件，归档排除）、占位/边界检索与 `/memory-audit`；如已安装 `betterleaks`，在最前面运行第 10.4 节泄露扫描（缺失可跳过）；默认运行本仓库 `scripts/session-check.ps1`（提交前在 `git add` 暂存后确认暂存区 Betterleaks `PASS`，门禁 `FAIL` 停止；可用 `-StagedOnly` 仅补跑暂存区门禁、`-SummaryOnly` 输出汇总）。
5. 提交后创建带说明的 Git tag（如 `vX.Y.Z`）；tag 需由维护者在合适时手动 push，不自动 push。发布后用 `git tag -n` 核对每个 `CHANGELOG.md` 版本（含补丁/次要版本）都有对应 annotated tag，缺失时补建本地 tag（同样不自动 push）。推送 `vX.Y.Z` tag 后，`.github/workflows/release.yml` 会自动校验 tag 与根/模板 `.memory/VERSION` 一致，并从 `CHANGELOG.md` 提取对应 `## [X.Y.Z]` 小节创建/更新 GitHub Release（附完整 CHANGELOG 链接）；也可在 Actions 页面通过 `workflow_dispatch` 输入已有 tag 手动补发/重跑；release notes 只维护 `CHANGELOG.md` 单一来源，无需重复编写；若版本不一致或缺少对应小节，工作流失败且不发布 Release。工作流使用 `actions/checkout@v7` 以支持 SHA-256 对象格式仓库。
6. 每个补丁/发布在 `CHANGELOG.md` 附带「目标项目合并矩阵」（见第 7 节示例与 `CHANGELOG.md` 最新补丁条目），列出模板改动文件、变更类型与目标项目建议动作；目标项目按矩阵逐项核对，避免漏改或误覆盖定制。

## 7. 补丁版本目标项目合并矩阵（示例：1.0.0 → 1.0.1）

目标项目按矩阵逐项核对；**标为条件合并/已定制的文件不要整文件覆盖**。

| 文件 | 变更类型 | 常见已本地化形态 / 建议动作 |
|---|---|---|
| `.memory/VERSION` | 元数据 | 无本地化差异：仅将 `template_release` 改为对应版本（`memory_schema` 不变则保持）；确认根/模板版本标记一致 |
| `.memory/README.md` | 通用文案 | 项目可能已精简/改写：只按语义合并新增口径（如非空行预算、规则权威落点），不整段覆盖 |
| `.memory/archive/README.md` | 追加规则 | 通常未定制：追加归档断链例外/复制保护/归档路径说明；已改写时按语义追加 |
| `.opencode/commands/memory-audit.md` | 命令模板 | 未定制则同步命令段；有定制时按语义合并，保留项目增加的检查项 |
| `.opencode/commands/commit.md` | 命令模板 | 若已按项目规范定制：仅确保触发句引用 `AGENTS.md`，不覆盖项目命令定制 |
| `AGENTS.md` | 条件合并 | 项目可保留按需拆分（根索引/同名存根 + `doc/agents/` 切片）、精简摘要或在软预警例外下保留完整章节；按项目上下文选择并记录原因；保留项目不变量/仓库地图/固定提交规范，不覆盖本地化内容；已拆分时通用章节更新按索引合并到切片而非写回根；只按需合并预算软预警/链接措辞 |
| `doc/agents/**`（已按需拆分时） | 项目本地化产物（不覆盖） | 保留目录结构与根索引/存根逐字摘录同步；模板通用章节更新按语义合并到对应切片，不整文件覆盖、不把切片搬回根，不自动触发拆分/反向合并 |
| `.opencode/commands/agents-md-slice.md`、`.opencode/commands/template-localization.md` | 新增可选命令 | 核心 6 个命令必保留；可选命令可按项目需要复制/保留或删除（删除须同步命令计数/引用）；命令计数从 6 更新为 8（或说明可选） |
| `.memory/state/verify.md` 的「模板本地化基线（可选）」小节 | 项目本地化记录 | 由 `/template-localization` 维护；保留既有基线与 `excluded_items` 等记录，合并后按需运行 `/template-localization` 增量更新 `base_template_release`（局部运行不推进全量基线） |
| `doc/ai-development-workflow.md` | 文档 | 通常已保留项目工具链/环境版本定制：只合并新增流程/示例段落，按语义合并 |
| `.memory/archive/` 既有内容 | 不覆盖 | 归档副本不得被模板复制覆盖；保持原样 |
| `ENVIRONMENT_CHECKLIST.md` | 视变更而定 | 无通用变化时无需动作；有变更按项目系统编号/工具定制合并 |

后续发布请按「文件 | 变更类型 | 常见已本地化形态 / 建议动作」在 `CHANGELOG.md` 或本文提供对应矩阵；目标项目按“常见已本地化形态”决定跳过整段复制或按语义合并。
