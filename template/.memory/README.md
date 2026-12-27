# `.memory` — 手动 Agent 记忆

本目录记录项目开发过程中的**决策、坑、状态与下一步**，供人阅读，也供 OpenCode 等 agent 在会话开始时读取。设计目标是**手动、可审查、可版本管理**的记忆管理，替代不可控的会话自动压缩。面向人类开发者的完整操作指南见 [`doc/ai-development-workflow.md`](../doc/ai-development-workflow.md)。

> 适配提示：标注「待填写」的占位内容需在项目适配时由 agent 分析仓库后补全（见 `AGENTS.md` 与 `doc/ai-development-workflow.md`）。
>
> 本项目在 `opencode.json`（或 `opencode.jsonc`）中设置了 `"compaction": {"auto": false}`，禁用 OpenCode 内置自动压缩；上下文接近上限时应由人/agent 显式执行「固化记忆 → 新会话」（流程见下文）。手动 `/compact` 仍可用作应急手段，不推荐作为常态。

## 目录结构

```text
.memory/
├── README.md          本文件：约定、流程、禁用自动压缩的原因
├── index.md           入口：按时间与主题索引全部记忆条目
├── decisions/         决策记录（ADR 风格，一决策一文件，基本不改写；被推翻时追加状态）
├── devlog/            按日期的开发流水（追加式，只记录新增/变更/坑）
├── handoffs/          会话交接文档（由 `/recap` 生成，新会话用 `/resume` 或 `@` 读取）
└── state/             当前状态快照（会被覆写，始终反映最新现实）
    ├── current.md     正在进行的工作、阻塞、下一步
    ├── verify.md      规范/安全/性能不变量清单（agent 修改前必读）
    └── open-issues.md 未决问题与文档/脚本漂移
```

## OpenCode 手动命令

命令定义在 `.opencode/commands/*.md`（与 `opencode.json` 的 `commands` 同一注册表，项目级生效）：

| 命令 | 用途 |
|---|---|
| `/recap [主题]` | 上下文将满/结束前：把本轮会话写成 `handoffs/` 交接文档，更新 devlog/state/index |
| `/resume [交接路径或主题]` | 新会话开始：读交接文档与状态、核对 git 后继续开发；无参数取最新交接 |
| `/remember [内容]` | 随手固化一条结论（决策/进度/坑/未决问题）；无参数则提取本轮未记录要点 |
| `/checkpoint [备注]` | 长任务中途或高风险操作前的轻量快照，只更新 devlog + `state/current.md` |
| `/memory-audit` | 审计 `.memory/`：断链、索引漏项、过期状态、重复、泄密 |
| `/commit [范围或备注]` | 先探测仓库提交约定（新仓库默认中文约定），按主题拆分为原子提交，不 push |

> **隐藏目录提醒**：`.memory/` 与 `.opencode/` 以点开头，shell 里 `rg pattern` 默认跳过它们。检索记忆请用 `rg --hidden .memory` 或显式路径；PowerShell 列目录用 `Get-ChildItem -Force`。不要因为普通搜索没结果就认为记忆不存在。详见 [`doc/ai-development-workflow.md`](../doc/ai-development-workflow.md) 第 10.4 节。

## 何时写记忆

| 时机 | 写到哪里 |
|---|---|
| 完成一个用户可感知的功能/修复，或有值得保留的踩坑 | `devlog/YYYY-MM-DD.md` 追加一条 |
| 做出难以逆转的技术选择（算法、格式、边界、取舍） | `decisions/NNNN-slug.md` 新增，并更新 `index.md` |
| 工作方向、阻塞、下一步变化 | 覆写 `state/current.md` |
| 发现且暂未修复的问题/漂移 | 追加到 `state/open-issues.md` |
| 改动了协议/格式/安全/兼容性/公开 API 等不变量 | 同步 `state/verify.md`（以及 `AGENTS.md` 与项目权威文档） |

**写什么**：结论与理由（why）、被否决的方案、关键 commit、受影响文件/模块、验证方式。

**不写什么**：密钥、token、私钥、真实凭据、带查询参数的敏感 URL、大段日志/代码粘贴、与仓库现有文档重复的细节（用链接引用）。

**粒度**：一条 devlog 对应一个主题（通常一个 commit 或一次连续工作），不按提交逐条抄写 `git log`；历史提交的追溯直接看 `git log`。`devlog/` 只记录「当时做了什么、为什么」，事后不重写历史条目，纠正放在新条目。

## 记忆生命周期（替代 compaction）

当上下文接近模型上限（建议约 70%–80%）、准备切换任务、或会话结束前：

1. **固化**：运行 `/recap [主题]`（或手动）把本次会话写成 `handoffs/` 下的交接文档，同时更新 `devlog/`、`decisions/`、`state/current.md` 与 `index.md`。中途可用 `/checkpoint`、`/remember` 随时保存关键信息。
2. **验证**：确认写下的结论与当前代码/测试一致（不把猜测写成事实；不确定的标注 `待验证`）。
3. **切换**：新开会话，第一轮运行 `/resume <交接路径>`（或直接 `@` 该交接文档）→ `state/current.md` → `state/verify.md` → 交接文档列出的重载文件；需要时再按 `index.md` 查 `decisions/`。从 `.memory` 重建上下文，而不是依赖上次会话的摘要。

这是**有损但可控**的：损失的是未固化的中间过程（推理、试错），保留的是结论、依据与状态。

## 为什么禁用自动压缩

- OpenCode compaction 是**有损且不可审查**的：接近上下文上限时自动重写整个会话，保留约 15k tokens 的最近对话；早期细节（为什么否决某个方案、某些关键取舍的理由）可能被摘要丢弃，且用户看不到摘要替换了什么。
- 压缩摘要只存在于会话存储里，不进入仓库、不随 PR/分支走、多会话不一致、无法评审。
- 关键决策与项目不变量需要**可追溯（commit/ADR）**，而不是会话内 ephemeral 摘要。
- 需要「写完整摘要 + 保留最近细节」时，仍可手动 compaction（`opencode api post /api/session/<ses_id>/compact --data '{}'`；`auto:false` 不影响手动 compaction）。
- 背景总结（`compaction.background`）在禁用后台自动压缩后不会产生无用的预摘要开销。

代价：人工/agent 需要在阈值前主动固化记忆，否则新会话从旧状态起步。缓解：本目录作为强制入口写进 `AGENTS.md`，并使用 `state/current.md` 作为单一「当前状态」来源。
