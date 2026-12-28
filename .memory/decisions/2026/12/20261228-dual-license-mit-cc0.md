---
id: 20261228-dual-license-mit-cc0
date: 2026-12-28
title: 模板仓库采用 MIT OR CC0-1.0 整仓库双许可
status: accepted        # accepted | needs_review | superseded
scope: ["LICENSE", "LICENSE-MIT", "LICENSE-CC0", "README.md", "CHANGELOG.md", "docs/upgrading-memory-system.md", "仓库全部公开内容（含 template/、docs/、scripts/）"]
supersedes:
superseded-by:
task: template-maintenance
last_verified: 2026-12-28
reopen_when: 仓库引入无法以 MIT+CC0 双许可发布的第三方代码/素材、加入外部贡献但未获双许可 inbound 授权，或需要显式专利授权/改变开源策略时
cues: [license, 许可, MIT, CC0, dual-license, 双许可, 公开仓库, 安装, 升级]
refs: [LICENSE, LICENSE-MIT, LICENSE-CC0, README.md, CHANGELOG.md, docs/upgrading-memory-system.md]
---

## 背景

模板仓库即将公开，定位为可复制的文档/模板/配置与 PowerShell 脚本集合；用户希望以最宽松方式允许复用，同时为未来新增脚本保留企业合规可接受的许可选项，因此讨论整仓库单 CC0 与多许可方案。仓库当前无图片/二进制/vendored 第三方代码，提交历史为单一作者；引用的 Betterleaks 等外部工具不随仓库分发。

## 决策

- 整仓库（含 `template/`、`docs/`、脚本、配置）采用 **`MIT OR CC0-1.0` 双许可，使用者任选其一**，无需同时满足两套义务。
- 根目录提供 `LICENSE`（双许可说明与 SPDX 标识）、`LICENSE-MIT`（完整 MIT 文本，版权人 `cxplay`，2026）与 `LICENSE-CC0`（CC0 1.0 Universal 官方全文）；`README.md` 增加 `License` 小节说明范围、模板复制 notice、第三方工具排除与外部贡献 terms。
- 不将 `LICENSE` 文件放入 `template/`（避免与目标项目自身许可证冲突）；若使用者选择 MIT 并将模板复制到目标项目，README 提醒在项目许可证/第三方声明中保留本仓库版权与 MIT 声明；选择 CC0 无署名要求。
- 外部贡献按 inbound = outbound：提交 PR/补丁即视为同意贡献以 `MIT OR CC0-1.0` 双许可提供；不同意者不应提交。
- `memory_schema` 保持 `1.0.0`；本次仓库级许可与说明改动记入 `CHANGELOG.md` `[Unreleased]`，暂不升级 `template_release`（根/模板保持 `1.4.0`；`v1.4.0` 公开 tag 已存在且不含本次许可/README 文档，保留不动；不改模板运行逻辑），待后续统一决定发布版本与 tag。

## 被否决的方案

- **整仓库仅 CC0**：最大的开放自由度，但 CC0 非 OSI 认可软件许可证、部分企业合规不接受用于代码，且不含显式专利/商标许可；对预计未来加入更多脚本的仓库不够兼顾企业采用。
- **文档 CC0 + 脚本 MIT/其他拆分许可证**：会增加“复制到项目里哪部分适用哪个许可”的认知与合规负担，不如整仓库 `MIT OR CC0-1.0` 任选清晰。
- **MIT 或 Apache-2.0 单许可**：能提供标准软件许可证与合规认可，但会强制署名/notice（Apache 还更重）；双许可让需要零负担的使用者可选 CC0。

## 适用范围与例外

- 适用于本仓库全部原创内容及其修改；基于模板创建的目标项目新增内容与记忆归目标项目作者，不自动适用本仓库双许可。
- 第三方工具（OpenCode、Betterleaks、markdownlint-cli2、lychee、ripgrep、Git 等）及其链接内容不包含在仓库内，遵循各自许可；仓库未授予商标权，MIT/CC0 也均无显式专利授权条款（README 已说明，不承诺“完全消除专利/担保阻碍”）。
- 未来若要纳入外部贡献或第三方素材，须确保其许可允许以 `MIT OR CC0-1.0` 双许可发布；否则按 `reopen_when` 重新评估。

## 影响

- 新增根 `LICENSE`、`LICENSE-MIT`、`LICENSE-CC0`；`README.md` 目录树、`License` 小节、面向 agent 的「安装（推荐交给 agent）」「升级（推荐交给 agent）」提示与 `CHANGELOG.md` `[Unreleased]` 说明、`docs/upgrading-memory-system.md` AI 辅助升级说明及 `.github/workflows/release.yml` 发布工作流同步更新。
- 根/模板 `.memory/VERSION` 保持 `template_release: 1.4.0`、未改动 `template/` 文件与模板运行行为；外部贡献者需按 README 贡献条款提供双许可授权，未来接受外部 PR 前建议增加 PR 模板/DCO 检查以强化同意识别。

## 证据

- `[stated]` 用户确认希望以最宽松许可公开模板仓库；讨论后明确同意“整仓库 `MIT OR CC0-1.0` 双许可任选”方案（2026-12-28）。
- `[observed]` 仓库文件清点：原 91 个 tracked 文件均为文本（无图片/二进制/vendored 第三方代码），git 作者唯一为 `cxplay`；根目录原先无 LICENSE/版权声明。已新增 `LICENSE`/`LICENSE-MIT`/`LICENSE-CC0`（CC0 文本取自 creativecommons.org 官方 legalcode.txt）并更新 README；`markdownlint-cli2`、`lychee --offline` 与 Betterleaks 扫描 `.memory`、`.opencode/commands` 及许可/README 相关变更文件通过（未直接扫描 `.git`）。
