---
description: 固化当前会话为交接文档并更新 .memory（用户显式触发，或 L2/L3 按等级自动）
subagent: false
---

现在执行一次「会话固化」。本流程可由用户显式 `/recap` 触发；在 `AGENTS.md`「记忆写入权限」为 L2/L3 时，agent 也可在触发点按等级授权自动执行（无需用户输入命令）。目标：把当前会话里值得带到下一次会话的事实写成自包含的交接文档，并同步 `.memory`。不要开始新的功能开发或重构，不要修改项目代码、配置或业务文档；只写 `.memory/` 下的记忆文件，不要提交 git。遵守 `AGENTS.md` 中所有等级的硬边界，完成后简短汇报写入文件与结论。

主题、task 或补充说明：$ARGUMENTS

执行步骤：

1. 读取 `.memory/state/current.md`、`.memory/state/verify.md`、`.memory/state/open-issues.md`、`.memory/state/pending.md`、`.memory/rules.md` 顶部索引表，以及本会话相关的 active incident（如有）。检查当前会话已经记录过什么，避免重复；无需全文重读 `.memory/README.md`，不要默认加载整个 `.memory/` 或 `.memory/archive/`。
2. 用 `git status` 和 `git log` 确认当前分支、HEAD、未提交改动、本会话涉及的提交；只写事实，不把猜测写成结论，不确定项标注「待验证」。收尾前按 `AGENTS.md`「会话启动/收尾检查」，若项目存在本地化会话检查脚本（如 `scripts/session-check.ps1`，见工作流 5.4 节），默认先运行并记录 `PASS`/`FAIL`/`SKIP` 汇总（同一 `HEAD`/工作区/暂存区未变可复用本会话刚跑结果）：`SKIP` 在验证情况中说明原因，`FAIL` 写入交接「未决问题/风险」并提示用户，不顺手修复项目代码/配置；脚本不存在/不适用时回退 `state/verify.md` 最小检查命令，未运行时在验证情况注明原因；不要因脚本失败绕过检查。
3. 确定 `task` slug（简短小写英文 kebab-case）：优先沿用当前任务已有的 `task`；若参数/会话给出新任务，则使用新 slug；同一任务跨会话必须保持同一 `task`。
4. 生成交接文档（参考 `.memory/handoffs/TEMPLATE.md`）：
   - 路径：`.memory/handoffs/YYYY/MM/YYYYMMDD-<slug>.md`（YYYY/MM 用本地日期，YYYYMMDD 为本地日期；目录不存在则创建）。不要覆写已有交接文档；若目标文件已存在，追加 `-2`、`-3` 等后缀。
   - frontmatter 至少包含 `status: active`、`date`、`task`、`branch`、`worktree`（可选）、`head`、`refs`（至少含涉及文件路径；可选 `supersedes`）。
   - 检查 `.memory/handoffs/` 中**同一 `(task, branch, worktree)` 现场**是否已有 `status: active` 的交接：若有，把该旧文件 frontmatter 改为 `status: superseded` 并加 `superseded-by: <新文件相对路径>`；不要删除旧文件。不同 `branch`/`worktree` 的 active 交接保持不动；同一 task 多现场合并冲突由用户确认裁决。确保每个现场最多只有一份 `status: active` 交接。
   - 内容必须自包含、可被下一次会话直接 `@` 阅读，建议不超过 150 行，包含：
     - 目标（用户要什么、范围与非目标）
     - 当前状态（已完成/进行中/未开始；附证据：文件、commit、测试结果）
     - 已做决策与影响（链接到 `.memory/decisions/` 与相关项目文档）
     - 改动文件与未提交内容（`refs` 至少含涉及文件路径）
     - 验证情况（运行过的命令和结果，含会话检查的 `PASS`/`FAIL`/`SKIP` 汇总与未处理 `FAIL`；未运行的注明；HEAD 变化后标「需复验」）
     - 排障证据（如涉及排障/复现：复现命令、退出码、错误签名 error_signature、关键报错切片 ≤20 行且自包含脱敏/临时日志路径仅辅助、环境快照 env_snapshot、当前假设、已排除方案与依据、reopen_when）
     - 关联事故/未决问题（如有，链接到 `.memory/incidents/` 与 `state/open-issues.md`）
     - 未决问题/风险/需要用户确认的点
     - 下一步（按优先级排序的具体动作，能直接执行）
     - 重载清单（新会话最少要读的文件/文档）
     - 踩坑与不要再尝试的方案（如果有）
   - 不写密钥、token、私钥、凭据、大段日志或完整代码；可保留脱敏的最小证据切片和原始日志路径。
5. 如有本会话新的已验证结论/里程碑，按 `.memory/devlog/TEMPLATE.md` 新建单主题文件 `.memory/devlog/YYYY/MM/YYYYMMDD-<slug>.md`（frontmatter 含 `date`、`title`、`status`、`last_verified`、`task`、`cues`、`refs`（至少含涉及文件路径）；路径已存在则加后缀，不覆写；用链接指向交接文档，不重复全文）。没有新结论时不要为了凑数创建 devlog。
6. 如发现新的未解决问题，先查重后追加到 `.memory/state/open-issues.md`（L2 允许自动）；已解决的 open issue 标注 `已解决（commit/日期）` 并保留记录（/memory-audit 可列为归档候选）。如果会话中产生了尚未记录的决策/可复用规则/死路/事故候选：按写入权限等级处理——L2 下将未确认候选按 `.memory/state/pending.md` 格式追加（`<type>`、`proposal_status: pending`、独立 `evidence_source`、创建日期、范围/条件、证据/依据、建议落点；避免等待确认时丢失；先查重，不要写成事实或直接提升），正式条目等待用户确认或显式 `/remember`；L3 下按对应模板直接新建/更新 `decisions/`、`rules.md` 或 `incidents/`（失效/取代保留不删，仍不得新建未达到建案标准的案件）。L2 下若本会话关联 active incident，只核对 `task`/`refs` 并建议状态更新/等待确认（不要自动改写案件）；已确认的 pending 条目提升时**保留原 `evidence_source` 标签**（除非补充新观察/用户确证并注明），并在 pending 中标 `[x] 已提升 → <路径>（确认人/日期）`，不直接抹掉痕迹。
7. 更新 `.memory/index.md`：在「决策记录」表格登记新决策；在「会话交接（handoffs/）」活动表按 `(task, branch, worktree)` 现场登记本次 active 交接（含任务与现场列），仅移除同一现场被取代/`done`/`abandoned` 的旧行（旧文件保留在目录中）；其他 worktree 的 active 行保持不动。`devlog/`、`incidents/` 不逐条登记。
8. 覆写 `.memory/state/current.md` 的「最近更新」与「当前焦点」：任务、活动交接路径、一句话摘要；不要复制任务细节或改动「项目现状」。
9. 最后只给用户一个简短结果：交接文档路径、task、一行摘要、下一条会话的启动提示（`/resume <相对路径>` 或 `/resume <task>`）；简述会话检查结果（`PASS`/`FAIL`/`SKIP`，`SKIP` 说明原因，未处理 `FAIL` 明确列出）；如有新增待确认草稿，列出 `state/pending.md` 中的候选摘要提醒用户确认。提醒用户本轮上下文仍在，真正腾出上下文需要新开会话。若代码尚未提交，建议顺序：先 `/commit` 代码，再 `/recap`，再 `/commit` 记忆。

注意：`/recap` 本身会消耗少量上下文，应由用户在上下文明显将满之前（约 70%–80%）触发，不要等到 95% 以上。
