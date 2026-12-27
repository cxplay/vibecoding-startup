# AGENTS.md

> 本文件是项目级 agent 指南。标有「待填写」的章节需在项目适配时由 agent 或人分析仓库后补全；「Agent 记忆」与「提交规范」为通用工作流，可直接保留（若项目已有自己的约定，以项目约定为准并补充说明）。

## Agent 记忆（`.memory/`）

本项目使用仓库内的手动 agent 记忆，并在 `opencode.json`（或 `opencode.jsonc`）中设置 `"compaction": {"auto": false}` 禁用 OpenCode 自动压缩（已有配置时只合并该字段，不覆盖其他设置）。约定：

- **指令加载**：OpenCode 会自动发现并加载根目录 `AGENTS.md`；不要在 `opencode.json` 的 `instructions` 中重复列出它，也不要复制到 agent 的 `system`（非空 `system` 会替换基础提示词）。
- **可用命令**（`.opencode/commands/`）：`/recap`（固化当前会话为 `handoffs/` 交接文档）、`/resume`（读取交接/状态并核对仓库后继续）、`/remember`（随手固化一条结论）、`/checkpoint`（中途轻量快照）、`/memory-audit`（审计记忆库）、`/commit`（原子拆分提交，不 push）。
- **隐藏目录**：`.memory/` 与 `.opencode/` 以点开头，属于隐藏目录。`rg` 默认跳过隐藏目录，搜索记忆必须显式给路径或加 `--hidden`（如 `rg --hidden -n "关键字" .memory`）；PowerShell 列目录用 `Get-ChildItem -Force`；内置 `glob` 需开启 `hidden`。不要因为普通搜索没有结果就判定记忆或命令不存在。
- **工具链**：`opencode-cli`（或标准安装的 `opencode`）、`rg`、`markdownlint-cli2`、`lychee`、`yq`、`glow`、`delta`、`fzf` 等 AI/记忆工作流工具的用途、恢复与配置要点见 `doc/ai-development-workflow.md`「工具链与环境恢复」；环境验收按根目录 `ENVIRONMENT_CHECKLIST.md`（只检查、不修复；先读执行规则并只执行当前操作系统章节）。
- **会话开始**：先读 `.memory/state/current.md` 与 `.memory/state/verify.md`；需要背景时再按 `.memory/index.md` 查 `decisions/` 与相关文档；有对应交接文档时用 `/resume <路径>` 或直接 `@` 该文件。
- **会话结束或切换任务前**：运行 `/recap` 固化交接文档；至少更新当天 devlog 与 `.memory/state/current.md`，重大决策与未决问题按下方写入路由记录。
- **记忆写入路由**：先读相关文件避免重复；技术决策/取舍 → 新建 `.memory/decisions/NNNN-<slug>.md` 并更新 `.memory/index.md`；进度/修复/踩坑/验证 → 追加当天 `.memory/devlog/YYYY-MM-DD.md`；未决问题/文档漂移 → `.memory/state/open-issues.md`；当前方向/阻塞/下一步 → 覆写 `.memory/state/current.md`。只写事实和有依据的判断，不确定项标注「待验证」。
- **不写什么**：密钥、token、私钥、真实凭据、带查询参数的敏感 URL、大段日志或完整代码；`.memory/` 不能覆盖项目权威规格/代码事实。
- 自动压缩被禁用后，接近上下文上限时应固化记忆并新开会话；应急可用手动 compaction。详见 `.memory/README.md`。

## 提交规范（`/commit`）

**优先级：当前仓库可观察到的既有约定 / 项目文档明确规定 > 下方默认约定。**

- **先探测当前仓库的提交约定**：开始提交前检查最近提交历史（如 `git log --oneline -20`，必要时查看提交正文/文件改动）、`CONTRIBUTING.md` 等项目文档以及 merge/release 提交，识别类型前缀、语言、scope、大小写、主题与正文风格、是否引用 issue，并沿用最一致的既有约定。
- **新仓库或无法判断时默认**：Conventional Commits 英文类型前缀 `feat:`/`fix:`/`docs:`/`chore:`/`refactor:`/`test:`/`build:`/`ci:`/`perf:`（可选 `(scope)`）+ 简体中文主题与正文。主题简练（建议 ≤72 字符）、用动宾/祈使短语、结尾不加句号；一句话能说清则不写正文；需要时正文说明「为什么/影响面/注意事项」，不复述 diff。不加署名、生成器水印或无关 emoji，不伪造作者信息。
- **原子拆分**：按逻辑主题拆分提交，每个提交完整且可独立说明；同主题多文件合并，无关主题分开。
- **暂存前检查**：只显式 `git add <明确路径>`，禁用 `git add -A`/`git add .`；不触碰用户未要求提交的改动，无法区分先询问；同一文件混有多个无关主题且无法安全拆分时不要交互式 `git add -p`，保留在同一提交并在正文说明或先询问。
- **不提交**：密钥、token、私钥、真实凭据、构建产物、临时文件、生成的大体积无关文件；暂存后检查 `git diff --cached --stat` 与 `git diff --cached`，发现敏感内容停止并报告，不要打印敏感内容。
- **提交前验证**：本次改动尚未验证时运行项目最小相关检查（测试/lint/构建，以项目约定为准）；失败则停止并报告，不使用 `--no-verify` 绕过 hooks。
- **Git 边界**：只提交当前任务相关改动，不 `git push`、不 `git commit --amend`、不 `reset`/`restore`/`checkout`/`rebase`、不改写历史；没有可提交内容时直接说明并停止。
- **提交后核对**：用 `git log -1 --stat`（多个提交逐个列出）与 `git status --short` 核对，报告每个提交的短 hash、主题、涉及文件数量及仍未提交的改动。

## 项目速览（待填写）

<!-- 由项目分析后填写：项目目标、核心组件、主要数据流/架构、关键目录与运行方式。 -->

## 不可破坏的不变量（待填写）

<!-- 由项目分析后填写：协议/格式/安全/性能/兼容性/数据迁移/公开 API 等不可破坏的约束；速查版同步到 .memory/state/verify.md。 -->

## 环境与常用命令（待填写）

<!-- 由项目分析后填写：语言/运行时版本、依赖安装、构建、测试、lint、发布等常用命令。 -->

## 仓库地图（待填写）

<!-- 由项目分析后填写：关键路径 → 作用 → 修改时注意事项（建议用表格）。 -->

## 文档导航与权威顺序（待填写）

<!-- 由项目分析后填写：规格/接口文档、设计文档、README、代码与测试的权威顺序；`.memory/` 与历史设计文档不能覆盖当前权威规格。 -->

## 常见任务入口（待填写）

<!-- 由项目分析后填写：常见改动类型 → 需要修改/同步的文件与测试。 -->

## 测试与编码约定（待填写）

<!-- 由项目分析后填写：测试框架与命令、代码注释/标识符语言、文档语言、提交前最小验证要求、额外工具要求。 -->
