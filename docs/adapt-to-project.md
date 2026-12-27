# 目标项目适配提示词

把下面整段内容交给目标项目的 OpenCode agent（或人）执行。前提：模板文件已按根目录 `README.md` 复制/合并到目标项目。

---

请把本仓库适配到已复制的手动记忆工作流：先只读分析仓库，再填写模板中的占位内容，不要凭空编造。

约束：

- 只修改以下模板/文档文件：`AGENTS.md`、`.memory/**`（记忆文件）、`doc/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md`、`.markdownlint-cli2.jsonc`；不要修改业务代码、项目配置或依赖，不要提交 git。
- 只写有证据的事实（来自文件、命令或测试）；不确定的写「待验证」；无法确认的保留占位并记录到 `.memory/state/open-issues.md`。
- 不把密钥、token、私钥或真实凭据写入任何文件。
- 保留 `AGENTS.md` 中的「Agent 记忆（`.memory/`）」与「提交规范（`/commit`）」通用章节（除非项目已有明确约定需要补充）。

步骤：

1. 阅读 `AGENTS.md`、`.memory/README.md`、`.memory/state/*`、`.memory/index.md`、`doc/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md`，了解占位符分布（搜索「待填写」「待项目」）。
2. 只读分析仓库，收集以下事实：项目定位与目标、目录结构、核心组件与数据流/架构、技术栈与运行时版本、构建/测试/lint/发布命令、关键不变量/安全边界/兼容性约束、权威文档与代码/测试的优先级、常见改动入口与需要同步修改的文件。
3. 填写 `AGENTS.md` 的项目特定章节：项目速览、不可破坏的不变量、环境与常用命令、仓库地图、文档导航与权威顺序、常见任务入口、测试与编码约定。
4. 填写 `.memory/state/verify.md` 的「项目不变量（待填写）」；填写 `.memory/state/current.md` 的「项目现状（待填写）」；填写 `.memory/index.md` 的「相关仓库文档（待填写）」；把适配期发现的未知项记录到 `.memory/state/open-issues.md`。
5. 如有需要，补充 `doc/ai-development-workflow.md` 的项目权威文档顺序与工具链说明；填写 `ENVIRONMENT_CHECKLIST.md` 的项目特定检查与项目工具链。
6. 更新 `.markdownlint-cli2.jsonc` 的 `ignores`（以及必要时规则）以适配项目，同时保留 `.memory/**/*.md` 与 `.opencode/commands/*.md` 的 globs。
7. 验证并汇报：
   - 运行 `markdownlint-cli2`；
   - 运行 `lychee --offline --no-progress doc/ai-development-workflow.md .memory/README.md`；
   - 用 `rg --hidden -n "待填写|待项目" AGENTS.md .memory doc ENVIRONMENT_CHECKLIST.md` 检查是否还有未处理占位（保留的需说明原因并记录）；
   - 汇报修改的文件、验证结果与仍需用户确认的点。
