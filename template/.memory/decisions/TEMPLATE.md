---
id: YYYYMMDD-slug
date: YYYY-MM-DD
title: <决策标题>
status: accepted        # accepted | needs_review | superseded
scope:                  # 建议格式：目录/glob 列表 + 条件/环境（如 ["src/api/**"]；Node 20；条件 ...）
supersedes:
superseded-by:
task:
last_verified: YYYY-MM-DD
reopen_when:            # 必填：什么条件变化后需标记 needs_review / 重新评估
cues: []
refs: []
---

## 背景

<!-- 要解决的问题、约束与事实依据（文件/commit/文档链接）。 -->

## 决策

<!-- 采用什么方案，为什么。 -->

## 被否决的方案

<!-- 方案 + 否决理由。 -->

## 适用范围与例外

<!-- 何时适用、何时不适用；与旧决策部分冲突时保留仍有效的范围。 -->

## 影响

<!-- 受影响文件/模块、兼容性、迁移或后续约束。 -->

## 证据

<!-- 相关文件、commit、测试命令与结果、权威文档章节；标注来源标签 [stated] / [observed] / [inferred] / [suggested]。 -->
