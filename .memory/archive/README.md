# 归档目录（archive/）

保存 Cold 层的历史原文，避免活动索引与冷启动内容膨胀。**归档不是删除**：原文不静默改写、不删除（合规/安全需要的受控脱敏或擦除例外须经明确审核并记录原因）；归档记录仍可被普通文本工具检索。

## 目录与命名

归档文件保留原分类与相对路径，例如：

- `archive/decisions/YYYY/MM/YYYYMMDD-<slug>.md`
- `archive/devlog/YYYY/MM/YYYYMMDD-<slug>.md`
- `archive/handoffs/YYYY/MM/YYYYMMDD-<slug>.md`
- `archive/incidents/YYYY/MM/YYYYMMDD-<slug>.md`
- `archive/rules/R-YYYYMMDD-<slug>.md`（单条失效/被取代规则原文；`rules.md` 中保留归档跳转行或仍在详情保留原文，不得直接删除）
- `archive/open-issues/YYYY-MM.md`（已解决并移出 `state/open-issues.md` 的条目原文）
- `archive/pending/YYYY-MM.md`（已处理/已提升/已丢弃的 `state/pending.md` 条目原文与确认痕迹）

## 归档条件

结合状态、范围时效与审计信号判断，不按日期简单划分：

- 被取代/失效的决策与规则（`superseded` / `invalidated`）；`needs_review` 先复核，不直接归档为失效；
- 完成或被取代的 handoff（`done` / `abandoned` / `superseded`）；
- 已关闭（`closed`）且后续无须快速访问的事故；
- 无活跃引用、低频访问的历史 devlog（不按日期简单划分）；
- 已解决 open-issues 条目与已处理 pending 条目；
- 预算/治理触发（索引或冷启动加载超预算、审计建议）且经用户确认。

## 操作约定

- **仅由用户明确确认后执行**（例如 `/memory-audit` 列出候选、用户确认后移动）；不自动归档、不自动提交 git。
- 移动后在 `archive/INDEX.md` 登记原路径/摘要/归档路径/归档原因/现行替代指针，并从活动索引/冷启动列表中移除（原文件保留）；更新能找到的相关引用与 `superseded` 链，确保跳到现行结论终点；`/memory-audit` 需扫描活动记忆指向已移动原路径的旧引用/断链并提示修复。
- `state/open-issues.md` 只保留未解决条目（预算 ≤60 行）；已解决条目由 `/memory-audit` 列为归档候选，经用户确认后移入 `archive/open-issues/` 并登记索引。
- `state/pending.md` 已提升条目保留 `[x] 已提升 → <路径>（确认人/日期）`；已处理/过期条目经用户确认后移入 `archive/pending/` 并登记索引，腾出 pending 预算。
- 归档记录不参与冷启动读取；需要时显式检索，例如 `rg --hidden --no-ignore -n "关键字" .memory/archive` 或先查 `archive/INDEX.md`。
- 安全：不得归档密钥、token、凭据或大段日志；归档前仍遵守脱敏与最小证据切片规则。
- **链接与校验例外**：归档原文保留原样，其中的相对 Markdown 链接移动后可能失效；**不要为了修链接改写归档原文**。链接检查主命令应显式包含活动记忆文件（`.memory/` 是隐藏目录，不能假设 `lychee .` 会遍历到它），例如 `lychee --offline --no-progress docs/ai-development-workflow.md .memory/README.md .memory/index.md AGENTS.md`；全仓库附加扫描可排除归档（如 `lychee --offline --no-progress --exclude-path '.memory/archive' .`，按 lychee 版本确认参数/隐藏目录行为）。检索/溯源使用 `archive/INDEX.md` 与 `rg --hidden --no-ignore`。归档副本不得被后续模板复制覆盖。
