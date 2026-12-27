# 目标项目适配提示词

把下面整段内容交给目标项目的 OpenCode agent（或人）执行。前提：模板文件已按根目录 `README.md` 复制/合并到目标项目。

---

请把本仓库适配到已复制的手动记忆工作流：先只读分析仓库，再填写模板中的占位内容，不要凭空编造。

约束：

- 只修改以下模板/文档文件：`AGENTS.md`、`.memory/**`（记忆文件）、`doc/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md`、`.markdownlint-cli2.jsonc`、`.betterleaksignore`、`scripts/**`（本地化会话脚本）；不要修改业务代码、项目配置或依赖，不要提交 git。
- 只写有证据的事实（来自文件、命令或测试）；不确定的写「待验证」；无法确认的保留占位并记录到 `.memory/state/open-issues.md`。
- 不把密钥、token、私钥或真实凭据写入任何文件；泄露扫描命中时只报告位置，疑似真实凭据停止并提示用户安全处理，可接受字串必须由用户确认后按 `doc/ai-development-workflow.md` 第 10.4 节最小范围放行，不得自行添加忽略标记或改写历史。
- 保留 `AGENTS.md` 中的「记忆写入权限」「Agent 记忆（`.memory/`）」与「提交规范（`/commit`）」通用章节（除非项目已有明确约定需要补充）。
- **记忆写入权限等级必须由用户亲自选择**（见步骤 1），agent 不得擅自提高等级或替用户决定。

步骤：

1. 先询问用户选择本项目的**记忆写入权限等级**（`L0` 严格手动 / `L1` 确认后写入 / `L2` 低风险自动（默认）/ `L3` 全面主动，含义见 `.memory/README.md`「写入权限等级」），提醒用户可以按自己的习惯调整；把用户的选择写入 `AGENTS.md`「记忆写入权限」的当前等级行。若用户未明确选择，保留默认 `L2` 并明确告知用户如何修改。不得替用户提高等级。
2. 阅读 `AGENTS.md`、`.memory/README.md`、`.memory/state/*`、`.memory/rules.md`、`.memory/index.md`、`.memory/handoffs/README.md`、`.memory/incidents/README.md`、`.memory/archive/README.md`、`doc/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md`，了解占位符分布（搜索 `TODO(project)` 项目占位注释；命令行中写 `rg -n 'TODO\(project\)'`）。
3. 只读分析仓库，收集以下事实：项目定位与目标、目录结构、核心组件与数据流/架构、技术栈与运行时版本、构建/测试/lint/发布命令、关键不变量/安全边界/兼容性约束、权威文档与代码/测试的优先级、常见改动入口与需要同步修改的文件；同时一次性确认项目已有提交约定（最近提交历史/`CONTRIBUTING.md`/项目文档，必要时询问用户）。
4. 填写 `AGENTS.md` 的项目特定章节：项目速览、不可破坏的不变量、环境与常用命令、仓库地图、文档导航与权威顺序、常见任务入口、测试与编码约定（不要改步骤 1 中用户选择的写入权限等级）；把步骤 3 确认的提交约定一次性写入 `AGENTS.md`「提交规范（`/commit`）」的项目约定（运行期直接执行，不再探测历史提交风格）；若 `AGENTS.md` 已有较大篇幅（非空行接近/超过 150），优先参考 `doc/ai-development-workflow.md` 的精简版 AGENTS 记忆章节片段并链接 `.memory/README.md`。
5. 填写 `.memory/state/current.md` 的「项目现状」；填写 `.memory/state/verify.md`「项目不变量速查」中的修改前检查命令（若不计划安装 `betterleaks` 则不写入其命令，仅保留通用清单；如安装可把第 10.4 节泄露扫描放在 `markdownlint` 之前，不变量全文只保留在 `AGENTS.md`，这里用链接指向）；填写 `.memory/index.md` 的「相关仓库文档」；把适配期发现的未知项记录到 `.memory/state/open-issues.md`。
6. 如有需要，补充 `doc/ai-development-workflow.md` 的项目权威文档顺序与工具链说明；填写 `ENVIRONMENT_CHECKLIST.md` 的项目特定工具检查（W07/L07/M07）与工具链说明。
7. 本地化高频会话启动/收尾脚本（可选但推荐，默认 PowerShell 7+）：基于模板参考 `scripts/session-check.ps1`，保留只读的 git 状态/`git diff --check`、可选 Betterleaks 记忆/命令与暂存区扫描（暂存区用 `git diff --cached ... | betterleaks stdin --git-diff ...` 直接管道，不要先把 diff 捕获为变量或给 git diff 加 `2>&1`；统一 `--redact --no-banner --log-level warn --validate=false --analyze=false` 与 `.betterleaksignore`）、`markdownlint-cli2`、`lychee`（活动文档 + 排除 `.memory/archive` 全仓库，可按项目增补活动记忆文件）与 `TODO(project)` 占位检查（排除 `.memory/archive`）；按项目补充测试/构建/lint/发布等高频命令，并把 `doc/`、项目文档路径与占位检索路径改为实际值。缺失的可选工具应 `SKIP`，脚本不自动 commit/push/修复；若项目不使用 PowerShell，可编写等价本地化脚本并在汇报中说明，不以缺少脚本阻塞核心闭环。
8. 更新 `.markdownlint-cli2.jsonc` 的 `ignores`（以及必要时规则）以适配项目，同时保留 `.memory/**/*.md` 与 `.opencode/commands/*.md` 的 globs，并按项目裁剪构建/缓存目录忽略项；保留并合入 `.betterleaksignore` 已有条目，不要移除模板注释基线或写入真实凭据。
9. 验证并汇报：
   - 若已安装 `betterleaks`（可选），按 `doc/ai-development-workflow.md` 第 10.4 节先运行泄露扫描（0 通过；1 停止并只报告位置，按 10.4 节提示用户确认可接受字串或处理真实凭据；2 报告工具错误）；未安装说明并跳过；
   - 若已本地化会话脚本，运行 `pwsh -NoProfile -File scripts/session-check.ps1`（或等价项目命令）确认退出码（`0` 无 FAIL/`1` 有 FAIL；缺失可选工具 `SKIP` 可接受），按 FAIL 提示处理；
   - 运行 `markdownlint-cli2`（若工具缺失说明并跳过）；
   - 运行 `lychee --offline --no-progress doc/ai-development-workflow.md .memory/README.md`（若工具缺失说明并跳过）；
   - 用 `rg --hidden --no-ignore -n --glob '!.memory/archive/**' 'TODO\(project\)' AGENTS.md .memory doc ENVIRONMENT_CHECKLIST.md` 检查是否还有未处理占位（归档已排除；保留的需说明原因并记录）；
   - 汇报修改的文件、验证结果与仍需用户确认的点。
