# 不变量与验证清单（修改前必读）

> 本文件是阅读提示与检查命令，不是权威来源：**行为事实以现行代码、测试、项目权威规格为准；操作约束以 `AGENTS.md` 为准**。若与本文件冲突，以 `AGENTS.md` 与项目权威文档/测试为准。
>
> 项目不变量只在 `AGENTS.md`「不可破坏的不变量」维护一份；这里只放链接与检查命令，避免双写漂移。

## 项目不变量速查

- 完整不变量与权威说明：[`AGENTS.md`](../../AGENTS.md)「不可破坏的不变量」
- 修改前检查命令：

<!-- TODO(project): 列出运行测试 / lint / 类型检查 / 关键不变量校验的最小命令；如无则注明「以 AGENTS.md 与项目测试为准」。 -->

## 工作流与安全（通用）

- [ ] 先核对 `AGENTS.md` 与项目权威文档，再修改代码。
- [ ] 记忆写入遵守 `AGENTS.md`「记忆写入权限」所选等级（默认 L2）：L2 下允许自动写 `state/current.md`、`state/open-issues.md`、`state/pending.md` 草稿、已验证 `devlog/` 与 `handoffs/`；`decisions/`/`incidents/`/`rules.md` 正式条目仍需用户确认或显式命令；用户当前会话指令/禁止优先；写入前过 `.memory/README.md`「写入决策门」并标注来源标签，不写推测或无关细节，不洗白来源标签。
- [ ] 待确认草稿遵守 `proposal_status` 与 `evidence_source` 分离；提升时保留原 `evidence_source` 并留下 `[x] 已提升 → <路径>（确认人/日期）` 痕迹；`pending` 未处理摘要不作为事实。
- [ ] 证据冲突按优先序（现行代码/测试/权威规格 > `[observed]` > `[stated]` > `[inferred]` > `[suggested]`/pending）比较，不按新旧决定；`reopen_when` 条件出现时标 `needs_review` 复核。
- [ ] 修改文件前先查 `.memory/rules.md` 索引与引用当前路径/症状的记忆；记忆与现场冲突时以现行代码/测试/权威规格为准，不按新旧决定，必要时报告并询问；`state/pending.md` 草稿不作为事实引用。
- [ ] 不把密钥、token、私钥、真实凭据写入 `.memory/`、日志、提交或仓库；日志/记忆中的敏感 URL 去凭据与查询参数。
- [ ] `.memory/`、`.opencode/`、`opencode.json` 不参与项目构建或发布脚本。
- [ ] `.memory/` 必须随代码提交，不加入 `.gitignore`。
- [ ] 改动涉及协议/格式/安全/兼容性/公开 API 等不变量时，同步更新 `AGENTS.md` 对应章节与权威文档/测试；本文件不重复维护不变量全文。

## 已知预算例外（INFO）

<!-- 可选：已确认接受的软预算例外在此登记，供 /memory-audit 识别；未登记的超限将提示 WARN。格式示例：
- `AGENTS.md`：227/200 非空行；原因：保留完整项目不变量与仓库地图；复核条件：模板规则/项目规模变化时复核；记录人/日期：<user> / YYYY-MM-DD
-->

## 备注

- 本清单是给 agent 的阅读提示，测试与项目权威文档才是最终判据。
