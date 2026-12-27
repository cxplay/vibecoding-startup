# Changelog（模板仓库发布记录）

本文件记录 `vibecoding-startup` 模板仓库的发布版本与兼容性说明。记忆系统格式使用独立的 `memory_schema` 版本，与模板发布版本 `template_release` 分别演进；具体升级步骤见 [`docs/upgrading-memory-system.md`](docs/upgrading-memory-system.md)。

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
