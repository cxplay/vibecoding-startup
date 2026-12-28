---
description: 读取交接文档与 .memory 状态，核对仓库后汇报（默认只读，不自动改代码）
subagent: false
---

现在执行「会话恢复/继续」。用 `.memory` 重建上下文，不要凭猜测继续。默认只读核对并向用户汇报；未经用户明确确认，不要修改代码、不要写 `.memory/`（需要更新记忆时提醒用户用 `/remember`、`/checkpoint` 或 `/recap`）。

输入（交接文档路径、task、主题关键词或附件）：$ARGUMENTS

执行步骤：

1. 选择交接文档：
   - 如果输入是 `.memory/handoffs/...md` 路径，或本轮消息附带了交接文档附件，以指定的文档为准。
   - 如果输入是 `task` slug：在 `.memory/handoffs/` 中查找 `task` 匹配且 `status: active` 的交接；若该 task 在不同 `branch`/`worktree` 有多份 active，列出候选现场并询问用户。
   - 如果只给了主题关键词：在 `status: active` 的交接中按 task/title/正文匹配最新的一份。
   - 如果输入为空：仅在存在唯一/可明确判定的最新 `status: active` 交接时使用它；若存在多个活动交接（并行任务/现场）或无法判断，列出候选并询问用户，不要臆测。
   - 忽略 `README.md`、`TEMPLATE.md` 与 `status: superseded`、`done`、`abandoned` 的文档；找不到时列出可选交接文档并询问用户。
2. 读取该交接文档、`.memory/state/current.md`、`.memory/state/verify.md`、`.memory/state/open-issues.md`、`.memory/state/pending.md` 的未处理条目摘要（不得当作事实，相关任务才展开详情）、`.memory/index.md` 与 `.memory/rules.md` 顶部「索引」表（相关时再读详情条目），以及交接文档「重载清单」里点名的必要文件；若交接关联 active incident（`.memory/incidents/` 中 `status: investigating` 或 `mitigated` 且 `task`/`refs` 匹配），读取该事故文件。**不要一次性读取整个 `.memory/` 或 `.memory/archive/`**；每次最多加载 1–3 条相关详细记录（复杂调查可按 scope 适度放宽），并注明来源文件；Cold 归档按需通过 `.memory/archive/INDEX.md` 或 `rg .memory/archive` 查找，命中 `archive/` 或 `invalidated`/`superseded` 的条目只作历史参考；`status: needs_review` 的规则/决策不得直接当作现行约束，先标注「需复验」并复核/询问。修改文件前先用 `rg --hidden --no-ignore -n "<路径>" .memory` 检索引用该路径的规则/决策/事故；`state/pending.md` 草稿不得当作事实，须区分 `proposal_status` 与 `evidence_source`。
3. 用 `git status --short --branch` 与最近几次 `git log --oneline` 核对当前分支/HEAD/未提交改动是否与交接文档一致：
   - 区分「交接后被后续正常提交推进」（预期情况，不算异常）与分叉、未提交改动、丢失改动等真实差异；
   - 如果交接记录的 HEAD 或相关依赖/配置已变化，把交接中的旧验证结果标注为「需复验」，不要直接当作当前有效证据。
   - 按 `AGENTS.md`「会话启动/收尾检查」，默认运行项目本地化会话检查脚本（如 `scripts/session-check.ps1`，见工作流 5.4 节）：`SKIP` 说明原因，`FAIL` 处理或明确报告且不自动修复/提交；脚本不存在/不适用时回退 `state/verify.md` 最小检查命令（旧交接验证不能替代本次检查，无法运行则报告未验证）。
4. 如果任务涉及排障/事故/复现，按项目需要补充核对运行态差异（依赖/锁文件版本、服务、端口、环境变量名称、未跟踪临时文件；不要打印敏感值），并对照 incident 的环境指纹/时间线/未决假设。
5. 用简短中文向用户汇报：task、目标、当前已验证状态（含需复验项）、会话检查汇总（`PASS`/`FAIL`/`SKIP`、未处理 `FAIL` 与 `SKIP` 原因、`FAIL` 处理或明确报告）、关键决策/约束、相关规则/死路、未决问题/关联事故状态、发现的任何差异或待确认项（包括 `state/pending.md` 中需用户确认的草稿摘要）、下一步；注明读取的权威来源。若记忆之间或记忆与代码冲突，列出冲突与证据，不要按新旧直接采信。
6. 默认到此停止，等待用户确认。只有当用户在消息中明确要求继续/执行（例如「继续」「执行下一步」），且仓库状态一致、下一步明确、无破坏性时，才执行下一步第一项，并在开始前用一两句话说明将做什么。如果存在不一致、阻塞、需要用户选择或下一步不明确：只汇报并提问，不要动手改代码。
7. 恢复完成后不要重写交接文档，也不要写入 `.memory/`；如确认交接内容过期，提醒用户用 `/recap` 更新或按需 `/remember` / `/checkpoint`。
