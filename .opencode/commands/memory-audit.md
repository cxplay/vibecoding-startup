---
description: 审计 .memory 的一致性与整洁度（断链、过期状态、重复、任务/生命周期、预算、泄密；支持可选继任演练）
subagent: false
---

现在审计 `.memory/` 和仓库内相关状态。只做审查；明显且无风险的修正（仅限 `.memory/` 内的断链、索引漏项、过时的「当前焦点」）可以直接修正，**不得自动修复 `AGENTS.md`/按需存根/`doc/agents/`（或 `docs/agents/`）索引与切片，只报告建议**；涉及删除、归档、改变结论或修改代码的先报告并询问。不要提交 git。归档/移动文件、清理待确认草稿必须经用户明确确认后执行。

可选参数或备注（如 `succession` / `继任演练`）：$ARGUMENTS

可选机械辅助：可先运行 `docs/memory-audit-snippets.md` 的只读机械片段（非强制），再执行下列语义审查。片段 `ERROR` 需处理/确认；预算软预警 `WARN`/`OVER` 属提示（`state/verify.md`「已知预算例外（INFO）」中已登记的超限输出 `INFO` 并带原因，未登记输出 `WARN`）；疑似敏感模式只报告文件/行号，不打印内容。

检查项：

1. 结构与命名：`.memory/README.md` 所述目录与模板是否存在（`VERSION`、`rules.md`、`decisions/TEMPLATE.md`、`devlog/TEMPLATE.md`、`handoffs/README.md`、`handoffs/TEMPLATE.md`、`incidents/README.md`、`incidents/TEMPLATE.md`、`state/pending.md`、`archive/README.md`、`archive/INDEX.md`）；检查 `.memory/VERSION` 是否存在且含合法 `memory_schema`/`template_release`；当前命令支持 `memory_schema` 1.x：若缺失 VERSION，提示可能为 0.x 原型或未完成适配（先对照原型指纹/上游升级指南，不自动视为 0.x）；若主版本不在 1.x 或声明 1.x 但缺少关键结构（`rules.md`、`incidents/`、`state/pending.md`、`archive/`、日期分片等）则报告版本/结构不一致并停止推测必须迁移；若仓库同时存在根 `.memory/VERSION` 与 `template/.memory/VERSION`（模板仓库自举），核对两者一致；不自动修改版本号或迁移历史记忆；日期类文件是否符合 `YYYY/MM/YYYYMMDD-<slug>.md` 分片；`AGENTS.md`「记忆写入权限」当前等级是否为合法值 `L0`–`L3` 且与 `.memory/README.md` 定义一致；`index.md` 是否覆盖全部活动 decisions 与 `status: active` handoffs（忽略 `README.md`、`TEMPLATE.md` 与 `status: superseded`/`done`/`abandoned` 的历史 handoff），链接是否有效；有无未登记的决策/活动 handoff。检查 frontmatter 字段（`status` 枚举、日期/slug 命名、重复编号/同路径）。
2. 任务模型与 handoff：每个 `(task, branch, worktree)` 现场是否最多只有一份 `status: active` handoff；状态是否为 `active`/`superseded`/`done`/`abandoned`；同一现场旧 handoff 是否已标 `superseded` + `superseded-by`；`index.md` 活动表每个现场是否只有一行且只列 active（含现场列）；`done`/`abandoned` 是否已从活动表移除并列为归档候选；`state/current.md`「当前焦点」的活动交接路径是否存在且为 active；不同 branch/worktree 各有 active 为正常，仅同一现场多 active 才算冲突；同一 task 多现场在合并/收尾时提示用户确认裁决。
3. 规则与死路：`rules.md` 顶部索引表是否与详情条目同步、ID 是否唯一且符合 `R-YYYYMMDD-<slug>`、索引是否包含 `状态` 与 `最后验证` 列；每条详情是否有 `状态`（`active`/`needs_review`/`invalidated`/`superseded`）、`范围`、`触发/症状`、`规则/事实`、`证据`（含来源标签）、`最后验证`、必填 `reopen_when`；可选字段 `cues`/`error_signature`/`env_snapshot` 是否合理；失效/取代条目是否保留历史或经确认归档并留追溯指针；是否存在 `needs_review`/过期条目（`最后验证` 过久、`reopen_when` 条件已发生或环境/依赖已变化）、缺少复发门槛的 `[inferred]` 规则或重复 `error_signature`。
4. 待确认草稿：`state/pending.md` 是否 ≤60 行；条目是否含 `<type>`（decision/rule/incident/open-issue）、`proposal_status: pending`、独立 `evidence_source`、创建日期、范围/条件、证据/依据、建议落点；是否被误当作事实引用或直接晋升为权威；是否积压（如 >30 天）、重复或已有可确认/可丢弃条目；已提升条目是否保留 `[x] 已提升 → <路径>（确认人/日期）` 确认痕迹（不得静默抹掉）；超限时只建议用户批量确认/丢弃/归档到 `archive/pending/`，不得静默删除。
5. 开发日志与事故：`devlog/` 是否单主题单文件、frontmatter 是否含 `date`/`title`/`status`/`last_verified`（以及 `task`/`cues`/`refs`）；`refs` 是否含项目内文件路径；有无未覆写冲突或重复条目；`status`/`last_verified` 是否与实际纠正/复核一致。`incidents/` frontmatter 是否含合法 `status`/`severity`/`opened`/`scope`/`task`/`last_verified`/`cues`/`refs`、可选 `error_signature`/`reopen_when`、路径是否符合分片；active incident（`investigating`/`mitigated`）是否被相关 handoff 关联；临时止血与根治是否分开、已解决/关闭状态是否有证据。
6. 归档（Cold）：`archive/README.md` 与 `archive/INDEX.md` 是否存在且索引可读；归档索引的 `归档路径` 是否都存在、原路径/原因/现行替代指针是否完整；`superseded`/`invalidated` 链是否能到达现行结论终点；活动索引/冷启动列表是否已移除已归档条目；归档原文是否被保留（未删除/未静默改写）；**扫描 `.memory/` 内是否仍有指向已移动原路径的旧引用/断链**；`state/open-issues.md` 已解决条目与 `state/pending.md` 已处理条目是否列为归档候选（确认后移入 `archive/open-issues/`、`archive/pending/`）；归档内容是否仍可被 `rg --hidden --no-ignore -n "关键字" .memory/archive` 检索；只提出归档候选与计划，不在未确认时移动文件。
7. 一致性与可信度：`state/current.md`、`state/open-issues.md`、最新 devlog/handoff 与 git 现状（`git status`、`git log -5 --oneline`）是否矛盾；open-issues 已解决项是否标注（先核实证据，不确定标「待验证」）；open-issues 是否只保留未解决项且 ≤60 行；交接 HEAD/验证是否过期；是否存在未标注的 `[inferred]`/`[suggested]` 被写成事实、来源标签被洗白（如 `[inferred]` 变 `[observed]`）；是否存在冲突记忆（按证据优先序比较，不得按新旧决定，列出冲突与证据并建议询问/修复权威记录）；决策/规则是否因 `reopen_when`/依赖变化被标 `needs_review`。
8. 证据过期与路径检查：提取记忆（尤其 `decisions/`、`rules.md`、`incidents/`）中引用的文件/路径，确认路径是否仍存在；对比 `git log -1 --format=%cs -- <路径>` 与记录的 `date`/`last_verified`，若路径在记录后有新提交，标记「可能过期，需复核」；检查 `last_verified` 是否过久（环境/依赖变化后需复核），扫描锁文件/依赖变更与 `reopen_when` 是否触发关联规则/事故的 `needs_review` 标记。
9. 预算与按需切片/本地化基线：检查 `.memory/README.md`「大小预算」，行数统一按**非空行**统计（忽略空行，可用 `rg -c '\S' <文件>`；可选只读机械检查片段见 `docs/memory-audit-snippets.md`）：`AGENTS.md` ≤200 非空行、`state/current.md` ≤40 非空行、`state/verify.md` ≤80 非空行、`state/open-issues.md`/`state/pending.md` ≤60 非空行、`index.md`/`archive/INDEX.md` ≤200 非空行、`rules.md` 顶部索引 ≤50 非空行、单份 handoff ≤150 非空行；先核对 `state/verify.md`「已知预算例外（INFO）」登记：已登记超限输出 `INFO`（带原因与复核条件），未登记超限输出 `WARN`（建议摘要化/拆分/归档；不删除项目不变量与仓库地图，不要擅自截断内容或丢弃未处理候选）。若 `AGENTS.md` 超 200 非空行且无 INFO 例外：无按需索引时 `WARN` 建议 `/agents-md-slice` 或登记 INFO 例外；已拆分时报告根+切片总非空行/bytes 并核对根索引标记 `<!-- agents-md-slice:index -->`/`## 按需加载索引`、每个非 README 切片恰有一行索引且链接有效、切片内链接有效、可选 README 不含加载条件/清单、根存根逐字摘录与切片同步、是否存在大段重复；单切片 >200 或总量明显增长给 `INFO` 提示复核（不自动再拆/不自动修改 AGENTS.md、存根或切片）；索引与目录不一致/断链给 `WARN` 并只报告。若 `state/verify.md` 存在可选「模板本地化基线（可选）」小节，比较 `base_template_release` 与 `.memory/VERSION` 的 `template_release`（或 `localized_scope: partial(...)`/`base_template_release: none`）：不一致或局部基线输出 `INFO` 建议运行 `/template-localization`（只提示不自动执行）；无基线不报错。
10. 生命周期：过期、重复或已被取代的 handoff/decision 是否已标对应状态；只提出归档或清理建议，不擅自删除或改写历史记录。
11. 安全：扫描 `.memory/` 与 `.opencode/commands/` 是否误写入密钥、token、私钥、真实凭据或带查询参数的敏感 URL（若存在按需切片目录 `docs/agents/`/`doc/agents/` 可一并纳入扫描范围）。优先泄露扫描（可选，不要求安装）：若 `betterleaks` 可用，运行 `betterleaks fs .memory .opencode/commands --redact --no-banner --log-level warn --validate=false --analyze=false --ignore-file .betterleaksignore`（若 `.betterleaksignore` 不存在则省略该参数；不要直接扫描 `.`，避免扫入 `.git`；禁止 `-v`/`-a`，避免向 provider 发送凭据）；退出码 `0` 通过，`1` 疑似泄漏，`2` 工具/扫描错误。未安装则用 `rg --hidden --no-ignore -n -i "(api[_-]?key|token|secret|password|authorization|bearer|private[ _-]?key)" .memory .opencode/commands` 辅助检查。确认 `.memory/` 未被忽略：`git check-ignore -v .memory`。如有发现：只报告文件、行号与规则 ID，不在回复/日志中复述或打印匹配内容或疑似秘密，并提示用户如何处理——疑似真实凭据建议立即轮换/撤销并移除（已入 git 历史由用户确认受控清理，不自行改写历史）；若为可接受字串，先由用户确认，再按 `docs/ai-development-workflow.md` 第 10.4 节选择最小范围处理（单行加 `betterleaks:allow`；多处或无法加行内标记时用 `betterleaks fingerprint` 或脱敏 JSON 报告的 `match.fingerprint` 写入 `.betterleaksignore`，并由扫描显式传 `--ignore-file`）；AI 不得自行判定可接受或添加忽略/改配置/删除文件。
12. 不变量：核对 `state/verify.md` 是否仍只作为检查提示/命令与 `AGENTS.md` 的链接（不重复维护项目不变量全文），并检查是否与 `AGENTS.md`、项目权威文档关键点明显偏差（只做明显偏差检查，不替代测试）。

## 可选阶段：Project Succession Drill（继任演练）

仅当用户明确要求，或 `$ARGUMENTS` 包含 `succession` / `继任演练` 时执行；不影响上述审计检查项。

- **执行者与独立性**：严格演练必须由**全新会话或未接触本会话上下文的独立 agent**执行，只能访问 Git 仓库、正式项目文档、`.memory/` 与正常开发环境，不得询问原始开发者/原会话。如果只能在当前已带上下文的会话中执行，只能标记为「文档走查（非严格继任测试）」，不能宣称通过 Succession Test 验收。
- **预算与记录**：用加载量为主、时间为辅的预算：记录实际读取的文件数、行数/字节数、耗时；默认上限建议 ≤20 个文件且 ≤4000 行相关文档（两项同时满足，可按项目规模由用户调整），禁止无界 dump 全部历史。按用户指定或默认 10–60 分钟记录实际耗时；不要修改文件。
- **任务**：只依靠仓库文件与检索回答以下 7 问，并完成一个代表性维护任务的只读方案/验证命令说明（证明能安全继续开发），每题给出结论、引用权威文件路径/行号、读取量/耗时，以及找不到/过期/冲突项：
  1. 项目设计被用于解决什么问题？能力和责任边界是什么？→ 正式文档 + `AGENTS.md`
  2. 为什么采用当前架构而不是其他方案？→ `decisions/`
  3. 哪些设计不能随意修改？为什么？→ `AGENTS.md` 不变量 + `state/verify.md`
  4. 当前项目处于什么阶段？有哪些未解决问题？→ `state/current.md`、`state/open-issues.md`、活动 handoff
  5. 过去有哪些失败尝试？为什么失败？项目组做了什么？→ `rules.md`、`incidents/`、`devlog/`
  6. 如何构建、测试、发布和维护？→ `AGENTS.md`、`ENVIRONMENT_CHECKLIST.md`、环境与依赖基线
  7. 如果需要改变架构，应该从哪里开始调查？→ 仓库地图、文档导航、`index.md` 与检索入口
- **评分标准**：
  - `PASS`：7 问均给出正确结论并引用权威文件；无过期关键事实/未解决冲突；只读继续开发方案完整；读取量在预算内。
  - `PARTIAL`：多数问题可答但依据不完整/部分条目过期或需超出预算/少数问题无权威落点；或当前会话非独立执行（标注文档走查）。
  - `FAIL`：关键问题无法在不询问原作者下回答，或引用错误/冲突/过期记忆，或无法说明如何安全继续开发。
- **输出**：表格列出每题 `PASS`/`PARTIAL`/`FAIL`（整体取最低档）、证据路径、加载量/耗时、缺口；最后给出最小补全建议（哪些记忆/文档/元数据缺失），不直接修改文件；如用户要求修复再按权限与确认流程执行。

输出按严重度列出：问题、证据（文件/行/命令）、建议动作；说明已自动修正了哪些明显小问题。若一切正常，简短说明通过。
