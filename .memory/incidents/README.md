# 事故 / 故障案件记录（incidents/）

用于需要**独立保留证据链**的故障案件。事故记录是活文档：调查期间可更新状态与追加时间线，不逐条登记到 `index.md`。结构参考 [`TEMPLATE.md`](TEMPLATE.md)。

## 什么算 incident（建案标准）

满足任一条件才创建 incident（按 `AGENTS.md`「记忆写入权限」：L0/L1 需用户显式触发或确认；L2 需用户确认或显式命令；L3 可由 agent 在满足标准时自动创建/更新并汇报。agent 在 L0–L2 下只能建议或等待确认，不得擅自建案）：

- 线上故障、发布故障或用户可感知的功能失效；
- 数据丢失/损坏、安全问题或兼容性事故；
- 跨多个会话或多轮排查仍无根因，需要保留完整证据链；
- 需要正式复盘、根因记录或预防措施。

**debug 不自动等于 incident**：debug 是排查活动。短平快的普通排查不建 incident，只写 devlog 的「排障证据」或 handoff；只有达到上述标准时才建 incident。不确定时先不建，由用户决定。

## 命名、路径与 frontmatter

- 路径：`YYYY/MM/YYYYMMDD-<slug>.md`（本地日期；`slug` 为简短小写英文 kebab-case）。不覆写已有案件文件；不确定是否同一案件时先询问用户。
- frontmatter 至少包含：`id: INC-YYYYMMDD-<slug>`、`title`、`status`、`severity`、`opened`、`closed`、`scope`、`task`、`last_verified`、`cues`、`refs`，可选 `error_signature`、`reopen_when`；`refs` 至少包含涉及的项目内文件路径。
- `status` 枚举：
  - `investigating` — 调查中
  - `mitigated` — 已止血/已缓解，根因未明或未验证
  - `resolved` — 修复已合并且验证通过
  - `closed` — 已关闭（复盘/预防措施完成或确认不再跟进）
- `severity`：`SEV1`（严重）到 `SEV4`（轻微）；可先记录待确认。

## 维护约定

- 创建/更新按上述写入权限等级执行（L0/L1 用户触发或确认；L2 用户确认或显式命令；L3 满足标准时 agent 可自动创建/更新并汇报）；L0–L2 下 agent 可在满足标准时建议建案。
- 持续更新：状态变化、环境指纹、时间线（追加式）、假设与实验矩阵、已排除方案、根因、**临时止血（workaround）与根治修复分别记录**、预防措施；不要删除已写的时间线/排除依据。证据/结论标注来源标签 `[stated]`/`[observed]`/`[inferred]`/`[suggested]`，不把推断写成事实；临时日志路径仅作辅助，关键报错切片必须自包含且已脱敏。
- 关联 `task`（与 handoff/devlog 使用同一 slug）与 `refs`；在 handoff 的「关联事故 / 未决问题」中链接案件路径；关键词放在 `cues` 中便于检索。
- 查询活动案件：`rg --hidden --no-ignore -n '^status: (investigating|mitigated)' .memory/incidents`；`/resume` 涉及对应 `task` 时必须读取相关 active incident。
- 安全：允许脱敏最小证据切片与原始日志路径（原始日志放临时目录，不提交）；不得包含密钥、token、私钥、凭据或大段日志。
