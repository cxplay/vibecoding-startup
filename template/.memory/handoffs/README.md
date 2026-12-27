# 会话交接文档（handoffs/）

由 `/recap`（用户显式触发，或在 L2/L3 下由 agent 按 `AGENTS.md`「记忆写入权限」主动执行等效流程）生成、与任务模型绑定的会话交接文档。结构参考 [`TEMPLATE.md`](TEMPLATE.md)。**同一 `task` 的最新一份 `status: active` 交接文档就是该任务的当前状态**；轻任务一份短交接即可，重任务/并行任务按同一结构产生多份交接。

## 命名与路径

- 路径：`YYYY/MM/YYYYMMDD-<slug>.md`（本地日期；`slug` 为简短小写英文 kebab-case，建议与 `task` 对应）。
- **不覆写旧交接**：目标文件已存在时追加 `-2`、`-3` 等后缀。
- 旧交接**不删除**；被取代时只改 frontmatter。

## frontmatter

```yaml
status: active        # active | superseded
date: YYYY-MM-DD
task: task-slug       # 同一任务跨会话保持一致
branch: branch-name
head: short-hash
supersedes:           # 可选：被本交接取代的旧 handoff 路径
refs: []              # 可选：commit / issue / PR / 文件
```

- **每个 `task` 最多只有一份 `status: active` 的 handoff**。同一 `task` 再次 `/recap` 时，新 handoff 标 `active`，该任务旧的 active handoff 改为 `status: superseded` 并添加 `superseded-by: <新交接路径>`。
- 「合法交接」= 位于本目录、非 `README.md`/`TEMPLATE.md`、frontmatter 为 `status: active` 的交接文档。`status: superseded` 的文档不再作为当前任务状态。

## 内容、登记与选择

- 内容自包含、可被新会话直接 `@` 或经 `/resume <路径或 task>` 读取；建议不超过 150 行。包含：目标、当前状态（附证据）、已做决策与影响、改动与未提交内容、验证情况（HEAD 变化标「需复验」）、排障证据（如需要）、未决问题/风险、下一步、重载清单、踩坑；结构见 `TEMPLATE.md`。
- 排障交接保留最小证据切片（复现命令、退出码、关键报错 ≤20 行且已脱敏、原始日志路径、当前假设、已排除方案）。
- 登记：生成后更新 `.memory/index.md` 的「会话交接（handoffs/）」活动表（含 `task` 列）；同一 `task` 旧行移除；同步 `state/current.md` 的「当前焦点」指针。
- `/resume <task>` 选择该 `task` 的 active handoff；无参数时仅在能明确判定唯一最新 active 交接时使用，有多个活动交接或无法判断时列出候选并询问用户。
- 安全：不得包含密钥、token、私钥、凭据或大段日志。
