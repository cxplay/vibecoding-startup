---
date: 2026-12-28
title: 提高 session-check 显著性并发布模板 1.3.0
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [1.3.0, session-check, 显著性, 默认触发, AGENTS.md, SKIP, FAIL, /recap, /resume]
refs:
  - template/AGENTS.md
  - AGENTS.md
  - template/doc/ai-development-workflow.md
  - docs/ai-development-workflow.md
  - template/.memory/README.md
  - .memory/README.md
  - template/.opencode/commands/recap.md
  - .opencode/commands/recap.md
  - template/.opencode/commands/resume.md
  - .opencode/commands/resume.md
  - template/.memory/state/verify.md
  - .memory/state/verify.md
  - README.md
  - docs/adapt-to-project.md
  - CHANGELOG.md
  - docs/upgrading-memory-system.md
  - template/.memory/VERSION
  - .memory/VERSION
  - .memory/state/current.md
---

## 结论

吸收下游反馈：模板已提供本地化 `scripts/session-check.ps1`，但显著性不足，agent 仍倾向零散运行多个检查命令；据此发布模板 `1.3.0`（`memory_schema` 保持 `1.0.0`）：

- **AGENTS.md 独立小节**：根/模板顶部新增「会话启动/收尾检查（项目本地化脚本）」，明确默认触发时机（冷启动读取后、阶段收尾/切换任务/准备 `/recap` 前、提交前验证）、默认建议与局部迭代边界、`SKIP` 需说明原因与 `FAIL` 必须处理或在汇报/交接中明确、无脚本/不适用兜底与只读边界；工具链、冷启动、提交规范与常见任务表同步引用，不再只埋在长 bullet 中。
- **工作流节点整合**：工作流文档与 `/recap`、`/resume` 命令模板加入默认运行会话脚本并记录/汇报 `PASS`/`FAIL`/`SKIP` 的步骤；`/commit` 命令参考明确默认先运行会话检查脚本；5.1/5.3/5.4/8/9/10.6 同步新的显著性与结果处理约定，保留“局部快速迭代可跑必要子集，最终收尾/提交前统一核对”的灵活性。
- **记忆系统同步**：`.memory/README.md` 冷启动读取顺序、命令表、触发点表与记忆生命周期加入默认会话检查；`state/verify.md` 与 README/适配提示词同步默认建议、兜底与结果处理；脚本仍为可选参考，不强制安装可选工具、不阻塞核心闭环。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.3.0`；CHANGELOG 新增 `1.3.0` 与 `1.2.1 → 1.3.0` 合并矩阵；README/升级指南同步。

## 改动 / 证据

- `[stated]` 反馈来源：下游使用反馈（用户 2026-12-28 转述）指出现有 `session-check` 在 AGENTS/记忆模板显著性不足、措辞过于可选、缺少目标说明/触发边界/结果处理约定、未整合进 `/recap`/提交前等工作流节点；建议增加独立小节并保持局部迭代灵活性。
- `[observed]` 复核现有模板：确实仅在 `AGENTS.md` 工具链长 bullet 与 `state/verify.md` 等以“可选/可运行”表述；`/recap`、`/resume` 命令模板未提及默认运行会话脚本。已按反馈修改并保持脚本逻辑不变。
- `[observed]` 随后经 4 份子代理评审（reviewer/general/worker/Gemini）收敛后补充：明确提交前须在 `git add` 暂存后运行并确认暂存区 Betterleaks `PASS`、门禁 `FAIL` 停止、脚本存在/退出 0 不代表覆盖所有必需门禁、`-Skip*`/`no staged changes` 不可作为提交依据；补充同一 `HEAD`/工作区/暂存区未变复用结果、`/recap` 先跑脚本且不顺手修代码、精简版 AGENTS 片段与 handoff 模板同步、验证步骤去重、无脚本/只读副作用边界；`.memory/README.md` 控制回预算内（根 200/200、模板 198/200）。变更最终仍随 1.3.0 发布。
- `[observed]` 变更文件见 refs；验证 `markdownlint-cli2`、`lychee --offline`、`git diff --check` 与根自举会话脚本通过；根占位检索无命中、模板保留预期占位且无设计哲学路径。

## 踩坑 / 已排除方案

- 不把脚本使用写成僵硬强制规则或禁止局部命令：保留“局部快速迭代可跑必要子集，最终收尾/切换任务/提交前统一运行核对”的边界。
- 不改变脚本只读、缺失可选工具 `SKIP`、退出码 `0`/`1` 与本地化扩展契约；不把项目测试/构建命令硬编码进模板。
- 不只在单个文件加一句提示，而是同步 AGENTS 独立小节、工作流节点、记忆 README、命令模板与验证清单，避免再次退回零散命令循环。
