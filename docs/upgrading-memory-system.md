# 记忆系统版本与升级指南

本文件供模板维护者与使用过 `vibecoding-startup` 模板的目标项目参考，说明版本标记、兼容性规则与升级操作。它属于模板仓库维护者/升级文档，**不随 `template/` 分发**；模板运行本身不需要读取本文。

## 1. 版本概念

| 版本 | 标记位置 | 含义 |
|---|---|---|
| 模板发布版本 | 本仓库 Git tag（如 `v1.0.0`）与 [`CHANGELOG.md`](../CHANGELOG.md) | 整个 `template/` 产物（文档、命令、配置、检查清单）的发布版本 |
| 记忆系统格式版本 | `.memory/VERSION` 的 `memory_schema` | `.memory/` 目录结构、frontmatter 字段、状态枚举、命名与升级规则的兼容版本 |
| 模板来源版本 | `.memory/VERSION` 的 `template_release` | 目标项目最初使用/最近升级所依据的模板发布版本，用于查发布说明 |
| 目标项目版本 | 目标项目自己的发布体系 | 与模板/记忆系统无关，不由模板管理 |

`template/.memory/VERSION` 与模板仓库根 `.memory/VERSION` 使用相同纯文本键值格式：

```text
memory_schema: 1.0.0
template_release: 1.0.0
```

- 它是元数据，不属于冷启动必读记忆；`/memory-audit` 与升级流程会读取它。
- 目标项目适配/升级后应保持该文件更新；不要把它当作业务项目版本号。

## 2. Schema 版本规则（SemVer）

- **Major**：破坏兼容的结构、字段、状态枚举、路径命名或命令语义变更；目标项目需要按迁移指南处理后再合并。
- **Minor**：向后兼容的新增可选字段、模板、命令增强、文档/规则补充；目标项目可合并对应文件或手工同步。
- **Patch**：文字修正、链接/检查修复、无结构影响的修正。

模板发布版本可以独立于 `memory_schema` 递增（例如模板 `1.1.0` 仍使用 `memory_schema: 1.0.0`）。

## 3. 通用升级流程（目标项目）

模板是手动复制产物，不是依赖包；升级必须由用户/维护者显式执行，**不得自动重写目标项目历史记忆**。

1. **确认版本**：读取目标项目 `.memory/VERSION` 的 `memory_schema`/`template_release`；对照本仓库 `CHANGELOG.md` 与本文判断兼容性。缺失 `VERSION`（旧原型）视为 `0.x`，先走迁移章节。
2. **准备工作**：提交/备份目标项目当前状态；在被保护的分支或可回滚工作区操作；保留目标项目已有的 `AGENTS.md` 定制、决策、日志、事故、归档与数据。
3. **按主要版本处理**：
   - 同一 major：按 changelog 合并模板文档/命令/配置/规则；保留目标项目自定义内容；不要覆盖已有历史记忆。
   - major 变化：按对应迁移指南逐项处理结构/字段/命名迁移，确认无误后再更新 `memory_schema`。
4. **手动合并**：`AGENTS.md`、`.memory/README.md`、`opencode.json`、命令与检查清单可能与目标项目已有定制冲突，需人工合并；不得盲目覆盖。
5. **更新版本标记**：将 `.memory/VERSION` 的 `template_release` 更新为目标模板版本；仅在完成结构迁移后更新 `memory_schema`。
6. **验证与记录**：运行 `/memory-audit`、`markdownlint-cli2`、`lychee --offline` 与占位检索（如有）；将升级决策写入 `.memory/decisions/`（或按项目规则记录 devlog/handoff）；旧历史/归档保持可追溯。
7. **回滚**：如升级失败，使用 git 回退未提交变更或恢复升级前提交；不要删除旧记忆规避问题。

## 4. 原型 `0.x` → 1.0.0 迁移说明

原型基线为初始提交 `94ddc34`（`template/.memory` 仅含 `README.md`、`index.md`、`decisions/`、`devlog/`、`handoffs/README.md`、`state/current.md`、`state/open-issues.md`、`state/verify.md`）。旧原型没有 `VERSION`、`rules.md`、`incidents/`、`pending.md`、`archive/`，路径为扁平命名。升级到 1.0.0 建议按以下步骤**手工迁移**：

1. **不要覆盖旧历史**：先提交/备份现有 `.memory/`；保留旧文件内容作为原始证据，必要时先将旧文件移入临时备份目录。
2. **补齐 1.0.0 结构**：
   - 从新模板复制 `.memory/VERSION`、`.memory/README.md`、`index.md`、`rules.md`、`incidents/`、`archive/`、`state/pending.md`、`state/current.md`/`verify.md`/`open-issues.md` 骨架；
   - 保留并合入目标项目已有 `state/verify.md` 的项目检查命令与任何自定义规则；
   - 复制 1.0.0 的命令模板（`.opencode/commands/`）、`AGENTS.md` 通用章节、`opencode.json` 的 `compaction`/`permissions`、`ENVIRONMENT_CHECKLIST.md` 与 `.markdownlint-cli2.jsonc`，与目标项目已有内容手工合并。
3. **迁移旧记忆文件**（建议逐个手工移动/重命名，旧内容进入新结构并更新索引，不要静默丢失）：
   - `decisions/NNNN-slug.md` → `decisions/YYYY/MM/YYYYMMDD-<slug>.md`；按新模板补 `date`/`title`/`scope`/`last_verified`/`reopen_when`/`cues`/`refs` 等元数据；旧编号保留在正文/refs 中便于追溯。
   - `devlog/YYYY-MM-DD.md` → 按主题拆分为 `devlog/YYYY/MM/YYYYMMDD-<slug>.md`（单主题单文件），补 `date`/`title`/`status`/`last_verified`/`task`/`cues`/`refs`；内容保持原意，可标注迁移来源。
   - `handoffs/YYYY-MM-DD-<slug>.md` → `handoffs/YYYY/MM/YYYYMMDD-<slug>.md`，补 `task`/`branch`/`worktree`/`status`（历史交接可标 `done`/`superseded`）与 `refs`。
   - `state/current.md`：旧版「已完成/已知漂移」内容移入 devlog / `open-issues.md`/归档，只保留「项目现状」与「当前焦点」指针；旧内容不要丢失。
   - `index.md`：按 1.0.0 重新整理为当前状态入口 + 决策表 + 活动 handoff 表；历史项可按归档规则处理。
4. **保留与去重**：旧 `state/verify.md` 只保留检查命令/链接；旧决策/日志/交接的重复历史可保留在归档或原路径并在 `index.md`/归档索引登记，不静默删除；事故/规则如需新增按 1.0.0 模板补记。
5. **验证**：运行 `/memory-audit` 检查结构、链接、索引、版本标记与跨文件引用；人工审查新旧记忆对照；将迁移记录写为一条决策或 devlog，并把 `.memory/VERSION` 更新为 `memory_schema: 1.0.0` / `template_release: 1.0.0`。

## 5. `/memory-audit` 版本检查

`/memory-audit` 会检查 `.memory/VERSION` 是否存在、字段格式是否合法，并提示：

- 缺失 `VERSION`：疑似 `0.x` 原型或未完成适配，建议参考本文迁移；
- `memory_schema` 与当前模板/目录结构不一致：先按对应版本的升级/迁移文档处理；
- 不得自动修改版本号或自动迁移历史记忆，需用户确认。

## 6. 发布维护者清单（模板仓库）

1. 更新 `template/.memory/VERSION` 与根 `.memory/VERSION`（`memory_schema` 仅在格式兼容性变化时改）。
2. 更新 `CHANGELOG.md`（版本、日期、意义、兼容性）与必要的升级/迁移说明。
3. 按本仓库 `AGENTS.md` 与 `README.md` 同步根自举文件与 `template/` 对应文件。
4. 运行 `markdownlint-cli2`、`lychee --offline`、占位/边界检索与 `/memory-audit`。
5. 提交后创建带说明的 Git tag（如 `v1.0.0`）；不要自动 push。
