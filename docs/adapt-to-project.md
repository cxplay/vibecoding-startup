# 目标项目适配提示词

把下面整段内容交给目标项目的 OpenCode agent（或人）执行。前提：模板文件已按根目录 `README.md` 复制/合并到目标项目。

---

请把本仓库适配到已复制的手动记忆工作流：先只读分析仓库，再填写模板中的占位内容，不要凭空编造。

约束：

- 只修改以下模板/文档文件：`AGENTS.md`、`.memory/**`（记忆文件）、`doc/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md`、`.markdownlint-cli2.jsonc`、`.betterleaksignore`、`scripts/**`（本地化会话脚本）、`doc/agents/**`（仅在用户确认拆分/按需切片后创建，不动项目其他文档）；不要修改业务代码、项目配置或依赖，不要提交 git。
- 只写有证据的事实（来自文件、命令或测试）；不确定的写「待验证」；无法确认的保留占位并记录到 `.memory/state/open-issues.md`。
- 不把密钥、token、私钥或真实凭据写入任何文件；泄露扫描命中时只报告位置，疑似真实凭据停止并提示用户安全处理，可接受字串必须由用户确认后按 `doc/ai-development-workflow.md` 第 10.4 节最小范围放行，不得自行添加忽略标记或改写历史。
- 保留 `AGENTS.md` 中的「记忆写入权限」「会话启动/收尾检查」「Agent 记忆（`.memory/`）」与「提交规范（`/commit`）」通用章节（除非项目已有明确约定需要补充；会话检查章节若项目不采用脚本，需写明兜底命令与原因）。
- **记忆写入权限等级必须由用户亲自选择**（见步骤 1），agent 不得擅自提高等级或替用户决定。

步骤：

1. 先询问用户选择本项目的**记忆写入权限等级**（`L0` 严格手动 / `L1` 确认后写入 / `L2` 低风险自动（默认）/ `L3` 全面主动，含义见 `.memory/README.md`「写入权限等级」），提醒用户可以按自己的习惯调整；把用户的选择写入 `AGENTS.md`「记忆写入权限」的当前等级行。若用户未明确选择，保留默认 `L2` 并明确告知用户如何修改。不得替用户提高等级。
2. 阅读 `AGENTS.md`、`.memory/README.md`、`.memory/state/*`、`.memory/rules.md`、`.memory/index.md`、`.memory/handoffs/README.md`、`.memory/incidents/README.md`、`.memory/archive/README.md`、`doc/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md`，了解占位符分布（搜索 `TODO(project)` 项目占位注释；命令行中写 `rg -n 'TODO\(project\)'`）。
3. 只读分析仓库，收集以下事实：项目定位与目标、目录结构、核心组件与数据流/架构、技术栈与运行时版本、构建/测试/lint/发布命令、关键不变量/安全边界/兼容性约束、权威文档与代码/测试的优先级、常见改动入口与需要同步修改的文件；同时一次性确认项目已有提交约定（最近提交历史/`CONTRIBUTING.md`/项目文档，必要时询问用户）。
4. 填写 `AGENTS.md` 的项目特定章节：项目速览、不可破坏的不变量、环境与常用命令、仓库地图、文档导航与权威顺序、常见任务入口、测试与编码约定（不要改步骤 1 中用户选择的写入权限等级）；把步骤 3 确认的提交约定一次性写入 `AGENTS.md`「提交规范（`/commit`）」的项目约定（运行期直接执行，不再探测历史提交风格）。若 `AGENTS.md` 已有较大篇幅（非空行接近/超过 150）：先向用户提议无损按需拆分（`/agents-md-slice` 到 `doc/agents/`，保留常驻核心与索引，需用户确认后执行；详见 `doc/ai-development-workflow.md`「AGENTS.md 按需无损拆分」），用户明确接受有损摘要时才参考精简版 AGENTS 记忆章节片段并链接 `.memory/README.md`；也可在软预算例外下保留完整章节并说明原因。
5. 填写 `.memory/state/current.md` 的「项目现状」；填写 `.memory/state/verify.md`「项目不变量速查」中的修改前检查命令（若不计划安装 `betterleaks` 则不写入其命令，仅保留通用清单；如安装可把第 10.4 节泄露扫描放在 `markdownlint` 之前，不变量全文只保留在 `AGENTS.md`，这里用链接指向）；填写 `.memory/index.md` 的「相关仓库文档」；把适配期发现的未知项记录到 `.memory/state/open-issues.md`。
6. 如有需要，补充 `doc/ai-development-workflow.md` 的项目权威文档顺序与工具链说明；填写 `ENVIRONMENT_CHECKLIST.md` 的项目特定工具检查（W07/L07/M07）与工具链说明。
7. 本地化高频会话启动/收尾脚本（默认建议提供，模板以 PowerShell 7+ 为参考）：基于模板参考 `scripts/session-check.ps1`，保留只读的 git 状态/`git diff --check`、可选 Betterleaks 记忆/命令与暂存区扫描（暂存区用 `git diff --cached ... | betterleaks stdin --git-diff ...` 直接管道，不要先把 diff 捕获为变量或给 git diff 加 `2>&1`；统一 `--redact --no-banner --log-level warn --validate=false --analyze=false` 与 `.betterleaksignore`）、`markdownlint-cli2`、`lychee`（活动文档 + 排除 `.memory/archive` 全仓库，可按项目增补活动记忆文件）与 `TODO(project)` 占位检查（排除 `.memory/archive`）；按项目补充测试/构建/lint 等高频命令（发布/部署不纳入只读检查；有副作用命令需用户确认后单独运行且不得修改受跟踪文件），并把 `doc/`、项目文档路径与占位检索路径改为实际值。保留或按项目改写 `-StagedOnly`（分批原子提交仅重跑暂存区 Betterleaks 门禁）与 `-SummaryOnly`（完整输出写临时日志、仅打印汇总与失败末尾）；若项目将 `markdownlint-cli2`/`lychee` 等质量工具设为必需，需同步本地化 `SKIP` 示例并移除脚本对应 `-Optional`。缺失的可选工具应 `SKIP`，`SKIP`/`FAIL` 按 `AGENTS.md`「会话启动/收尾检查」处理（提交前须在 `git add` 暂存后运行并确认暂存区 Betterleaks `PASS`，门禁 `FAIL` 停止）；脚本不自动 commit/push/修复，同一 `HEAD`/工作区/暂存区未变可复用结果。确认 `AGENTS.md`「会话启动/收尾检查」、`/resume`、`/recap` 与提交前默认触发一致；若项目不使用 PowerShell，可编写等价本地化脚本；若项目选择不采用脚本，记录原因并确保 `state/verify.md` 最小命令可替代，不以缺少脚本阻塞核心闭环。
8. 更新 `.markdownlint-cli2.jsonc` 的 `ignores`（以及必要时规则）以适配项目，同时保留 `.memory/**/*.md` 与 `.opencode/commands/*.md` 的 globs，并按项目裁剪构建/缓存目录忽略项；保留并合入 `.betterleaksignore` 已有条目，不要移除模板注释基线或写入真实凭据。
9. 验证并汇报：
   - **默认先运行本地化会话脚本**：`pwsh -NoProfile -File scripts/session-check.ps1`（或等价项目命令；分批原子提交可用 `-StagedOnly` 仅重跑暂存区门禁，输出较长可用 `-SummaryOnly`）确认退出码（`0` 无 FAIL/`1` 有 FAIL；提交前须在 `git add` 暂存后运行并确认暂存区 Betterleaks `PASS`，门禁 `FAIL` 停止；缺失可选工具 `SKIP` 说明原因、`FAIL` 处理或明确报告）；若未采用脚本，改用 `state/verify.md` 最小命令并汇报原因；
   - 仅当脚本缺失、跳过或未覆盖对应项时再单独补跑（工具缺失说明并跳过）：Betterleaks（第 10.4 节，0 通过/1 停止并只报告位置/2 工具错误，可接受字串由用户确认后最小范围放行）、`markdownlint-cli2`、`lychee --offline --no-progress doc/ai-development-workflow.md .memory/README.md`（若已按需拆分，补充传入 `doc/agents/*.md`）、占位检索 `rg --hidden --no-ignore -n --glob '!.memory/archive/**' 'TODO\(project\)' AGENTS.md .memory doc ENVIRONMENT_CHECKLIST.md`（归档已排除，保留的需说明原因并记录）；
   - 汇报修改的文件、验证结果与仍需用户确认的点；适配完成后可提示用户按需运行 `/template-localization [<目标层级根目录绝对路径>]`（模板本地化：默认只具体化、删除/折叠逐项确认、维护本地化基线；不自动执行）。
