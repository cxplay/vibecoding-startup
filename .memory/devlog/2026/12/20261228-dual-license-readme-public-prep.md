---
date: 2026-12-28
title: 仓库公开准备：MIT/CC0 双许可、README agent 安装升级提示与 Release 工作流（暂未升级版本）
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [双许可, MIT, CC0, README, 安装, 升级, agent 提示, 公开仓库, release, GitHub Actions]
refs:
  - LICENSE
  - LICENSE-MIT
  - LICENSE-CC0
  - README.md
  - docs/upgrading-memory-system.md
  - CHANGELOG.md
  - .github/workflows/release.yml
  - .memory/decisions/2026/12/20261228-dual-license-mit-cc0.md
  - .memory/index.md
  - .memory/state/current.md
---

## 结论

仓库公开准备完成（暂不升级 `template_release`，根/模板 `.memory/VERSION` 保持 `1.4.0`/`memory_schema: 1.0.0`；本次变更记入 `CHANGELOG.md` `[Unreleased]`）：

- 整仓库采用 **`MIT OR CC0-1.0` 双许可任选**：新增根 `LICENSE`（SPDX + 范围 + 第三方工具排除）、`LICENSE-MIT`（完整 MIT 文本，`Copyright (c) 2026 cxplay`）、`LICENSE-CC0`（Creative Commons 官方 CC0 1.0 全文）；README 目录树与 License 小节更新（CC0 适用法律允许最大范围、MIT notice 保留位置与建议 URL、目标项目新增内容归属、外部贡献 inbound=outbound、PR/DCO 建议记录于决策）。
- README 新增「安装（推荐交给 agent）」「升级（推荐交给 agent）」可复制提示：公开地址 `https://github.com/cxplay/vibecoding-startup`；可编辑目标版本行（当前示例 `v1.4.0`）；最新已发布 Git tag + `CHANGELOG.md` 核对；上游 `template/.memory/VERSION` 与根 `.memory/VERSION` 必须核对；安装检测已有 `.memory/VERSION` 转升级、脏工作区先询问；只从 `template/` 复制并列明禁止复制的上游根内容；升级列全部中间版本合并矩阵、保留目标「记忆写入权限」等级行并按 L0–L3 写入规则记录、`/reload` + `/memory-audit` 验收；远程内容按非受信数据且脚本须审查/获批；网络失败兜底含模板/版本/文档；默认不 commit/push 与暂存门禁分开。
- 升级指南同步 AI 辅助升级说明、第 6 步按 L0–L3 写入权限记录与发布清单；`CHANGELOG.md` 新增 `[Unreleased]`。
- 新增 `.github/workflows/release.yml`：推送稳定 `vX.Y.Z` tag 自动校验 tag 与根/模板 `.memory/VERSION` 一致，从 `CHANGELOG.md` 对应 `## [X.Y.Z]` 小节提取 release notes（内嵌正文 + 完整 CHANGELOG 链接，单一来源）并通过 `gh release create/edit` 创建或更新 GitHub Release；本地 bash 验证提取逻辑成功。
- 三方 + Gemini 多轮评审最终通过；已知 `v1.4.0` 远端 tag 指向旧提交（不含本次许可/README），为保持发布历史不移动旧 tag；按用户决定暂不升级版本/不创建新 tag，后续统一发布时再更新版本、CHANGELOG 合并矩阵与 tag。

## 改动 / 证据

- `[stated]` 用户确认整仓库 `MIT + CC0` 双许可任选、README 安装/升级章节（公开地址交 agent 读取 `CHANGELOG.md` 完成）、要求经子代理评审直至完成；随后决定先提交、暂不升级版本（仍有其他事务）。
- `[observed]` 4 份子代理多轮评审：`reviewer`、`general`、`worker` 与 Gemini 最终均通过；关键问题均已修正（版本路径、上游根复制禁止、L0–L3 写入权限、中间矩阵、网络兜底、MIT notice 与许可范围、脚本执行边界）。
- `[observed]` 验证：`markdownlint-cli2` 0 issues、`lychee --offline` 0 errors、`scripts/session-check.ps1 -SummaryOnly` `PASS 7 / FAIL 0 / SKIP 1`、`git diff --check` 通过；workflow YAML 可解析，bash 提取 `CHANGELOG` 小节逻辑验证通过。
- `[observed]` 远端核验：SSH `git ls-remote` 因本机 SSH key 缺失失败；HTTPS `git ls-remote --tags https://github.com/cxplay/vibecoding-startup.git` 成功，确认 `v1.0.0`–`v1.4.0` 已推送（`v1.4.0^{} = d311531`）。

## 踩坑 / 已排除方案

- 不移动/强制覆盖已公开的 `v1.4.0` tag；本次按用户要求暂不升级 `template_release` 也不创建新 tag，后续发布时再统一决定版本号与合并矩阵。
- 不将 `LICENSE` 放进 `template/`（避免覆盖目标项目自身许可证）；MIT notice 仅在目标项目许可证或第三方声明中保留。
- Release 不重复维护第二份 changelog：workflow 自动从 `CHANGELOG.md` 对应版本小节提取到 Release 正文并附完整 CHANGELOG 链接。
