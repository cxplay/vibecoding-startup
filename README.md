# vibecoding-startup

面向 OpenCode（V2）的通用 agent 工作流启动模板：把**仓库内手动 agent 记忆**（`.memory/`）、项目命令（`.opencode/commands/`）、提交规范与环境检查清单做成可复制到任意项目的模板。核心目标是**手动、可审查、可版本管理**的上下文管理，替代不可控的会话自动压缩。

> 这是**模板仓库**：`template/` 下的内容按目标项目根目录布局组织，供手动复制/合并；本仓库自身不是目标项目。模板不绑定语言、框架或项目架构，项目特定内容以「待填写」占位，由目标项目的 agent 或人分析仓库后补全。

## 包含什么

```text
vibecoding-startup/
├── README.md                          本文件：使用说明与复制清单
├── docs/
│   └── adapt-to-project.md            目标项目适配提示词（交给 agent 填写占位）
└── template/                          复制到目标项目根目录的内容
    ├── opencode.json                  OpenCode 项目配置（禁用自动 compaction）
    ├── AGENTS.md                      agent 指南模板（通用工作流 + 项目待填写章节）
    ├── .markdownlint-cli2.jsonc       Markdown lint 配置（覆盖 .memory 与命令模板）
    ├── ENVIRONMENT_CHECKLIST.md       只读环境检查清单模板
    ├── doc/
    │   └── ai-development-workflow.md 人类开发者操作指南（手动记忆工作流）
    ├── .opencode/
    │   └── commands/
    │       ├── recap.md              /recap：固化会话为交接文档
    │       ├── resume.md             /resume：读取交接与状态后继续
    │       ├── remember.md           /remember：随手固化结论
    │       ├── checkpoint.md         /checkpoint：中途轻量快照
    │       ├── memory-audit.md       /memory-audit：审计记忆库
    │       └── commit.md             /commit：原子拆分提交（先探测仓库约定）
    └── .memory/
        ├── README.md                 记忆约定、命令、写入路由、为何禁用自动压缩
        ├── index.md                  决策 / devlog / handoff 索引
        ├── decisions/                决策记录（ADR，一决策一文件）
        ├── devlog/                   按日期追加的开发流水
        ├── handoffs/
        │   └── README.md             交接文档规范
        └── state/
            ├── current.md            当前状态（项目现状待填写，其余为结构模板）
            ├── verify.md             修改前必读的不变量清单（项目不变量待填写）
            └── open-issues.md        未决问题与已知漂移
```

## 目标项目的适配步骤（手动复制）

1. **合并 `opencode.json`**：若目标项目没有该文件，直接复制；若已有 `opencode.json`/`opencode.jsonc`，**不要覆盖**，只合并：

   ```json
   "compaction": { "auto": false }
   ```

   该设置禁用 OpenCode 自动压缩。
2. **复制 `.opencode/commands/`**：6 个命令模板。若目标项目已有同名命令（例如已有 `/recap`），说明其已有自己的模式，请按需保留或手工合并，不要盲目覆盖。
3. **复制 `.memory/`** 到项目根目录。`.memory/` **必须随代码提交**，不要加入 `.gitignore`；`decisions/`、`devlog/` 中的 `.gitkeep` 可在产生首条记录后删除。
4. **复制 `.markdownlint-cli2.jsonc`**：若目标项目已有配置，合并 globs（确保包含 `.memory/**/*.md` 与 `.opencode/commands/*.md`）与规则，并按项目调整 `ignores`。
5. **复制 `doc/ai-development-workflow.md` 与 `ENVIRONMENT_CHECKLIST.md`**：通用指南与检查清单，其中的项目特定部分同样以占位标注。
6. **复制 `AGENTS.md`**：
   - 目标项目没有 `AGENTS.md`：直接复制；
   - 已有 `AGENTS.md`：**不要覆盖**，把模板中的「Agent 记忆（`.memory/`）」与「提交规范（`/commit`）」两节合并进去，并保留项目原有内容。
7. **让 agent 分析仓库并填写占位**：把 [`docs/adapt-to-project.md`](docs/adapt-to-project.md) 中的提示词交给目标项目的 agent，完成 `AGENTS.md`、`.memory/state/*`、`.memory/index.md`、`doc/ai-development-workflow.md`、`ENVIRONMENT_CHECKLIST.md`、`.markdownlint-cli2.jsonc` 中「待填写」内容。
8. **验证**：
   - 在 OpenCode TUI 执行 `/reload`，确认 `/` 列表包含 `recap`、`resume`、`remember`、`checkpoint`、`memory-audit`、`commit`；
   - 运行 `/memory-audit`；
   - 运行 `markdownlint-cli2` 与 `lychee --offline --no-progress doc/ai-development-workflow.md .memory/README.md`；
   - 可按 `ENVIRONMENT_CHECKLIST.md` 做一次只读环境检查。

> **隐藏目录提醒**：`.memory/` 与 `.opencode/` 以点开头，`template/` 下的这两个目录在文件管理器中可能默认隐藏。复制时请显示隐藏文件；PowerShell 用 `Get-ChildItem -Force`，检索记忆用 `rg --hidden .memory` 或显式路径。

## 通用设计约定

- **禁用自动 compaction**：`opencode.json` 设置 `"compaction": {"auto": false}`；上下文接近上限时由人/agent 显式 `/recap` 固化记忆后新开会话，手动 compaction 仅作应急。
- **记忆写入路由**：
  - 技术决策/取舍 → `.memory/decisions/NNNN-<slug>.md` + 更新 `.memory/index.md`
  - 进度/修复/踩坑/验证 → 追加当天 `.memory/devlog/YYYY-MM-DD.md`
  - 未决问题/文档漂移 → `.memory/state/open-issues.md`
  - 当前方向/阻塞/下一步 → 覆写 `.memory/state/current.md`
  - 只写事实，不确定标「待验证」；不写密钥、token、凭据、大段日志或完整代码。
- **6 个项目命令**（均 `subagent: false`，不使用 shell 块）：`/recap`、`/resume`、`/remember`、`/checkpoint`、`/memory-audit`、`/commit`。高频命令（`/remember`、`/checkpoint`、`/commit`）只保留触发句，详细规则在 `AGENTS.md`；低频流程命令保留详细步骤，避免长提示词反复进入对话历史。
- **`/commit` 自动探测仓库约定**：先检查当前仓库的最近提交历史、提交说明与项目文档，沿用最一致的既有约定；若仓库没有提交（新仓库）或无法判断，默认使用 Conventional Commits 英文类型前缀 + 简体中文主题/正文。详细规则见模板 `AGENTS.md`「提交规范（`/commit`）」。
- **项目特定内容只给占位**：`AGENTS.md` 的项目速览/不变量/仓库地图/任务入口等、`.memory/state/verify.md` 的不变量、`.memory/state/current.md` 的项目现状、指南与检查清单中的项目工具链，均标注「待填写」，由适配步骤中的 agent 分析后填写。
- **范围之外**：不做全局命令安装/命名空间（若项目已有同名命令，按项目自身模式处理）、不做插件、不做上下文比例自动提醒；核心是手动管理。
