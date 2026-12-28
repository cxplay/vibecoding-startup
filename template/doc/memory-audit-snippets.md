# 可选只读审计片段（memory-audit-snippets）

本文件为 `/memory-audit` 提供**可选、只读、机械检查**片段：用于减少各项目重复实现检查脚本的成本，协助发现结构、版本、索引、frontmatter、预算、归档与敏感内容位置问题。它**不替代 `/memory-audit` 的语义审查**（冲突、过期、重复、结论合理性、权限与风险判断仍由 agent/人完成），也不要求特定运行时或额外依赖；缺少 Python/工具时跳过对应片段即可，不影响模板核心闭环。

> 所有片段只读，不修改文件；不要在输出中打印疑似秘密值，只报告文件与行号。
>
> **输出语义**：`ERROR` 需处理/确认；预算软预警 `WARN` 属提示（未登记例外），`state/verify.md`「已知预算例外（INFO）」中已登记的超限输出 `INFO` 并带原因；疑似敏感模式只报告位置，不打印内容。片段只做机械辅助，不替代 `/memory-audit` 语义审查。

## 0. 最短快速检查（必需文件 + 预算 + 忽略规则）

```powershell
$required = @('.memory/VERSION','.memory/README.md','.memory/index.md','.memory/rules.md',
  '.memory/handoffs/README.md','.memory/handoffs/TEMPLATE.md',
  '.memory/incidents/README.md','.memory/incidents/TEMPLATE.md',
  '.memory/archive/README.md','.memory/archive/INDEX.md',
  '.memory/state/current.md','.memory/state/verify.md',
  '.memory/state/open-issues.md','.memory/state/pending.md')
foreach ($f in $required) { if (-not (Test-Path $f)) { "ERROR MISSING: $f" } }
if (Test-Path '.memory/VERSION') { Get-Content '.memory/VERSION' }
foreach ($p in @(@('AGENTS.md',200),@('.memory/state/current.md',40),@('.memory/state/verify.md',80),@('.memory/state/open-issues.md',60),@('.memory/state/pending.md',60),@('.memory/index.md',200),@('.memory/archive/INDEX.md',200))) {
  if ((Test-Path $p[0]) -and ((Get-Content $p[0] | Where-Object { $_ -match '\S' }).Count -gt $p[1])) { "OVER-CHECK: $($p[0]) 超过 $($p[1]) 非空行（完整 INFO/WARN 判定见第 2 节或 Python 片段）" }
}
git check-ignore -v .memory
if ($LASTEXITCODE -eq 1) { 'OK: .memory not ignored' }
```

## 1. 必需文件与版本标记（PowerShell）

```powershell
$required = @(
  '.memory/VERSION','.memory/README.md','.memory/index.md','.memory/rules.md',
  '.memory/decisions/TEMPLATE.md','.memory/devlog/TEMPLATE.md',
  '.memory/handoffs/README.md','.memory/handoffs/TEMPLATE.md',
  '.memory/incidents/README.md','.memory/incidents/TEMPLATE.md',
  '.memory/archive/README.md','.memory/archive/INDEX.md',
  '.memory/state/current.md','.memory/state/verify.md',
  '.memory/state/open-issues.md','.memory/state/pending.md'
)
foreach ($f in $required) { if (-not (Test-Path $f)) { "MISSING: $f" } }
if (Test-Path '.memory/VERSION') { Get-Content '.memory/VERSION' }
```

检查 `VERSION` 至少含合法 `memory_schema`/`template_release`（SemVer）；若两者在模板仓库自举场景同时存在，核对根 `.memory/VERSION` 与 `template/.memory/VERSION` 一致。

## 2. 索引链接、当前焦点与预算（PowerShell / rg）

```powershell
# 非空行预算（软预算：超限提示，不自动删除内容）
$budgets = @{
  'AGENTS.md' = 200; '.memory/README.md' = 200; '.memory/index.md' = 200;
  '.memory/archive/INDEX.md' = 200; '.memory/state/current.md' = 40;
  '.memory/state/verify.md' = 80; '.memory/state/open-issues.md' = 60;
  '.memory/state/pending.md' = 60
}
# 解析 .memory/state/verify.md「已知预算例外（INFO）」：先剥离 HTML 注释示例，再按列表项精确提取文件名
$verifyPath = '.memory/state/verify.md'
$known = @()
if (Test-Path $verifyPath) {
  $verifyText = Get-Content -Raw -Encoding UTF8 $verifyPath
  $m = [regex]::Match($verifyText, '(?s)## 已知预算例外[^\n]*\n(.*?)(?=\r?\n## |\z)')
  if ($m.Success) {
    $section = [regex]::Replace($m.Groups[1].Value, '(?s)<!--.*?-->', '')
    $known = [regex]::Matches($section, '(?m)^\s*-\s*`?([^`\s：:]+)`?\s*[：:]') | ForEach-Object { $_.Groups[1].Value }
  }
}
foreach ($f in $budgets.Keys) {
  if (Test-Path $f) {
    $n = (Get-Content $f | Where-Object { $_ -match '\S' }).Count
    if ($n -gt $budgets[$f]) {
      $leaf = Split-Path $f -Leaf
      if (($known -contains $f) -or ($known -contains $leaf)) { "INFO: $f $n/$($budgets[$f]) 非空行（已登记预算例外）" }
      else { "WARN: $f $n/$($budgets[$f]) 非空行（未登记预算例外）" }
    }
  }
}
Get-Content .memory/state/current.md | Select-String '活动交接'
git check-ignore -v .memory
if ($LASTEXITCODE -eq 1) { 'OK: .memory not ignored' }
```

`AGENTS.md` 超过 200 非空行是软预警：优先 `/agents-md-slice` 无损按需拆分、精简/摘要化/归档，不删除项目不变量与仓库地图；确有必要的例外请登记到 `.memory/state/verify.md`「已知预算例外（INFO）」（文件/当前非空行/上限/原因/复核条件），已登记为 `INFO`，未登记提示 `WARN`。**HTML 注释里的格式示例不会被识别为真实例外**；例外列表采用精确文件名匹配，避免原因文本中提及的其它文件名误判。按需切片不设强制预算；存在切片目录时另见第 6 节只读检查并报告根+切片总指标（单切片 >200/总量增长仅输出 `INFO` 提示，不作为 `ERROR`）；`/template-localization` 可选基线小节为 `state/verify.md`「模板本地化基线（可选）」（≤12 非空行），基线与 `.memory/VERSION` 不一致仅输出 `INFO`。

## 3. 结构 / frontmatter / 索引覆盖只读脚本（可选 Python 3 标准库）

> **路径命名规则**：日期类文件 `YYYY/MM/YYYYMMDD-<slug>.md` 的 slug 仅允许小写英文字母、数字、连字符（`[a-z0-9-]`），**不含点号**；版本号请用 `1-0-1` 而非 `1.0.1`。日期分片为 `YYYY/MM`（非 `YYYY-MM-DD` 目录）。

以下脚本不需要第三方包，默认只读当前仓库；**不是强制依赖**。保存为临时文件后运行：`python memory_audit.py .`（Windows 或 Unix 均可）。

```python
#!/usr/bin/env python3
"""可选只读 .memory 机械审计；不修改任何文件。用法: python memory_audit.py [仓库根]"""
import re
import shutil
import subprocess
import sys
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
mem = root / ".memory"
errors, warnings, infos = [], [], []


def read_front(path):
    text = path.read_text(encoding="utf-8", errors="replace")
    if not text.startswith("---"):
        return {}, text
    parts = text.split("---", 2)
    if len(parts) < 3:
        return {}, text
    fields = {}
    for line in parts[1].splitlines():
        if ":" in line and not line.lstrip().startswith("#"):
            k, v = line.split(":", 1)
            fields[k.strip()] = v.split("#", 1)[0].strip()
    return fields, parts[2]


required = [
    "VERSION", "README.md", "index.md", "rules.md",
    "decisions/TEMPLATE.md", "devlog/TEMPLATE.md",
    "handoffs/README.md", "handoffs/TEMPLATE.md",
    "incidents/README.md", "incidents/TEMPLATE.md",
    "archive/README.md", "archive/INDEX.md",
    "state/current.md", "state/verify.md",
    "state/open-issues.md", "state/pending.md",
]
for rel in required:
    if not (mem / rel).exists():
        errors.append(f"MISSING: .memory/{rel}")

version_file = mem / "VERSION"
if version_file.exists():
    fields = {}
    for line in version_file.read_text(encoding="utf-8", errors="replace").splitlines():
        if ":" in line:
            k, v = line.split(":", 1)
            fields[k.strip()] = v.strip()
    for key in ("memory_schema", "template_release"):
        if not re.fullmatch(r"\d+\.\d+\.\d+", fields.get(key, "")):
            errors.append(f".memory/VERSION: {key} 缺失或不是 SemVer")
    if fields.get("memory_schema") and not fields["memory_schema"].startswith("1."):
        errors.append(".memory/VERSION: memory_schema 主版本不在当前支持范围（1.x）")

specs = {
    "decisions": (
        ["id", "date", "title", "status", "scope", "last_verified", "reopen_when", "cues", "refs"],
        {"accepted", "needs_review", "superseded"},
    ),
    "devlog": (["date", "title", "status", "last_verified", "refs"], {"active", "superseded"}),
    "handoffs": (
        ["status", "date", "task", "branch", "head", "refs"],
        {"active", "superseded", "done", "abandoned"},
    ),
    "incidents": (
        ["id", "title", "status", "severity", "opened", "scope", "task", "last_verified", "cues", "refs"],
        {"investigating", "mitigated", "resolved", "closed"},
    ),
}
path_re = re.compile(r"^\d{4}/\d{2}/\d{8}-[a-z0-9][a-z0-9-]*\.md$")
active_handoffs = []
for kind, (keys, statuses) in specs.items():
    base = mem / kind
    if not base.exists():
        continue
    for p in sorted(base.rglob("*.md")):
        if p.name in ("README.md", "TEMPLATE.md"):
            continue
        rel = p.relative_to(base).as_posix()
        if not path_re.fullmatch(rel):
            errors.append(f"{p.relative_to(root)}: 路径不符合 YYYY/MM/YYYYMMDD-<slug>.md（slug 仅允许小写字母、数字、连字符，不含点号；如版本用 1-0-1）")
        fields, _ = read_front(p)
        for key in keys:
            if key not in fields or fields[key] == "" and key not in ("scope", "worktree", "refs", "task"):
                errors.append(f"{p.relative_to(root)}: frontmatter 缺少或空值 {key}")
        status = fields.get("status", "")
        if status and status not in statuses:
            errors.append(f"{p.relative_to(root)}: 非法 status={status}")
        if kind == "handoffs" and status == "active":
            active_handoffs.append(p.relative_to(mem).as_posix())

index_path = mem / "index.md"
index_text = index_path.read_text(encoding="utf-8", errors="replace") if index_path.exists() else ""
if index_text:
    for link in re.findall(r"\]\(([^)#]+)(?:#[^)]*)?\)", index_text):
        if link.startswith(("http://", "https://", "mailto:")):
            continue
        target = (index_path.parent / link).resolve()
        if not target.exists():
            errors.append(f".memory/index.md: 断链 {link}")
    for rel in active_handoffs:
        if rel not in index_text:
            warnings.append(f".memory/index.md: 未登记活动 handoff {rel}")
current_path = mem / "state/current.md"
if current_path.exists():
    current_text = current_path.read_text(encoding="utf-8", errors="replace")
    m = re.search(r"活动交接：\s*`?(\.memory/handoffs/[^\s`]+)`?", current_text)
    if m:
        hp = root / m.group(1)
        if not hp.exists():
            errors.append(f".memory/state/current.md: 当前焦点交接不存在 {m.group(1)}")
        else:
            fields, _ = read_front(hp)
            if fields.get("status") != "active":
                errors.append(".memory/state/current.md: 当前焦点交接不是 active")

budgets = {
    "AGENTS.md": 200,
    ".memory/README.md": 200,
    ".memory/index.md": 200,
    ".memory/archive/INDEX.md": 200,
    ".memory/state/current.md": 40,
    ".memory/state/verify.md": 80,
    ".memory/state/open-issues.md": 60,
    ".memory/state/pending.md": 60,
}
verify_path = mem / "state/verify.md"
verify_text = verify_path.read_text(encoding="utf-8", errors="replace") if verify_path.exists() else ""
m_exc = re.search(r"## 已知预算例外[^\n]*\n(.*?)(?=\n## |\Z)", verify_text, re.S)
known_exceptions = set()
if m_exc:
    section = re.sub(r"<!--.*?-->", "", m_exc.group(1), flags=re.S)
    known_exceptions = set(
        re.findall(r"^\s*-\s*`?([^`\s：:]+)`?\s*[：:]", section, re.M)
    )
for rel, limit in budgets.items():
    p = root / rel
    if p.exists():
        n = sum(1 for line in p.read_text(encoding="utf-8", errors="replace").splitlines() if line.strip())
        if n > limit:
            if rel in known_exceptions or p.name in known_exceptions:
                infos.append(f"{rel}: {n}/{limit} 非空行（已登记预算例外，原因见 .memory/state/verify.md）")
            else:
                warnings.append(f"{rel}: {n}/{limit} 非空行（软预算未登记例外，建议精简/归档或登记到 state/verify.md）")
if (mem / "rules.md").exists():
    text = (mem / "rules.md").read_text(encoding="utf-8", errors="replace")
    m = re.search(r"## 索引[^\n]*\n(.*?)(?=\n## |\Z)", text, re.S)
    if m:
        # 近似统计索引表非空行（含表头/分隔线）
        idx_lines = [line for line in m.group(1).splitlines() if line.strip()]
        if len(idx_lines) > 50:
            warnings.append(f".memory/rules.md: 顶部索引 {len(idx_lines)}/50 非空行")

if shutil.which("git") and (root / ".git").exists():
    proc = subprocess.run(["git", "-C", str(root), "check-ignore", "-v", ".memory"],
                          capture_output=True, text=True)
    if proc.returncode == 0:
        errors.append(".memory/ 被 .gitignore/.git/info/exclude 忽略")

secret_re = re.compile(
    r"(?i)(api[_-]?key|token|secret|password|authorization|bearer|private[ _-]?key)\s*[:=]\s*[\"']?[A-Za-z0-9_\-./+]{8,}"
)
for base in [mem, root / ".opencode/commands"]:
    if not base.exists():
        continue
    for p in base.rglob("*"):
        if p.is_file() and p.suffix in (".md", ".txt", ".yaml", ".yml", ".json", ".jsonl"):
            for i, line in enumerate(p.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
                if secret_re.search(line):
                    errors.append(f"{p.relative_to(root)}:{i}: 疑似敏感模式（仅报告位置，不打印内容）")

for msg in infos:
    print("INFO:", msg)
for msg in warnings:
    print("WARN:", msg)
for msg in errors:
    print("ERROR:", msg)
if not errors and not warnings and not infos:
    print("OK: 结构/索引/预算/敏感模式/忽略规则检查通过")
print(f"总结：errors={len(errors)} warnings={len(warnings)} infos={len(infos)}（只读机械检查，不替代 /memory-audit 语义审查）")
sys.exit(1 if errors else 0)
```

## 4. 敏感模式与忽略检查（无需脚本的快速版）

```powershell
# 若已安装 betterleaks v2+（可选；0 通过，1 疑似泄漏，2 工具/扫描错误；若 .betterleaksignore 不存在则省略该参数）
# 若存在按需切片目录 doc/agents/（根自举 docs/agents/），可将其加入下方扫描的路径列表（勿扫描 .）
betterleaks fs .memory .opencode/commands --redact --no-banner --log-level warn --validate=false --analyze=false --ignore-file .betterleaksignore
git check-ignore -v .memory
rg --hidden --no-ignore -n -i "(api[_-]?key|token|secret|password|authorization|bearer|private[ _-]?key)" .memory .opencode/commands
```

若命中疑似秘密：只报告文件与行号（及规则 ID），**不要在回复/日志中复述或打印秘密内容或匹配行**。并提示用户：疑似真实凭据建议立即轮换/撤销并移除；若为可接受字串，先由用户确认，再按 AI 开发工作流第 10.4 节用行内 `betterleaks:allow` 或 `.betterleaksignore` 精确值指纹最小范围放行，AI 不自行判定或添加忽略。

## 5. 使用说明

- 这些片段是 `/memory-audit` 的机械辅助，不改变 agent 的语义审查职责；发现 `ERROR` 时仍按警告/确认流程修复，涉及删除/归档/改变结论需用户确认。
- 若脚本误报（例如历史归档、模板文件、项目合理例外），在 `/memory-audit` 输出中说明证据，不要盲目删除内容。
- **维护者自检**：把模板原始 `.memory` 复制到临时目录、放入一个超过 200 非空行的 `AGENTS.md` 后运行脚本，应输出针对 `AGENTS.md` 的 `WARN`（而不是 `INFO`）；只有把例外列表项写在 `state/verify.md`「已知预算例外（INFO）」**HTML 注释之外**时，才应输出 `INFO`。这能防止模板注释示例被误判为真实例外。
- 需要固定使用脚本时，可按项目选择将其复制到受控工具目录并纳入项目约定；模板不强制绑定任何语言或运行时。

## 6. 可选：`AGENTS.md` 按需切片 / 模板本地化基线只读检查（PowerShell）

本片段只读，不修改文件；输出 `INFO`/`WARN` 提示，不替代 `/memory-audit` 语义审查，也不自动修复 `AGENTS.md`、存根或切片。

```powershell
# 预算与按需切片只读检查（不修改文件；切片不设强制预算，仅报告总量/复核提示）
$agents = 'AGENTS.md'
if (Test-Path $agents) {
  $rootNonEmpty = (Get-Content $agents | Where-Object { $_ -match '\S' }).Count
  $marker = Select-String -Path $agents -Pattern '<!-- agents-md-slice:index -->' -Quiet
  $hasIndex = $marker -or (Select-String -Path $agents -Pattern '^## 按需加载索引' -Quiet)
  "INFO: AGENTS.md 非空行=$rootNonEmpty；按需索引=$hasIndex"
  if ($rootNonEmpty -gt 200 -and -not $hasIndex) { "WARN: AGENTS.md 超 200 非空行且无按需索引（可运行 /agents-md-slice 或登记 INFO 例外）" }
  if ($hasIndex) {
    # 解析索引表中文档列的真实 Markdown 链接目标（排除可选 README），检查目标存在与切片覆盖；如有替代目录按索引路径解析
    $indexLinks = @(Select-String -Path $agents -Pattern '\]\(([^)]+\.md)\)' -AllMatches |
      ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } |
      Where-Object { $_ -notmatch 'README\.md$' } | Sort-Object -Unique)
    $missing = @($indexLinks | Where-Object { -not (Test-Path $_) })
    if ($missing.Count -gt 0) { "WARN: 索引链接缺失: $($missing -join ', ')" }
    $sliceDirs = @($indexLinks | ForEach-Object { Split-Path $_ -Parent } | Sort-Object -Unique)
    $slices = @()
    foreach ($d in $sliceDirs) { if (Test-Path $d) { $slices += @(Get-ChildItem -Path $d -Filter '*.md' -File | Where-Object { $_.Name -ne 'README.md' }) } }
    $unindexed = @($slices | Where-Object { $_.FullName.Substring((Get-Location).Path.Length + 1).Replace('\','/') -notin $indexLinks })
    if ($unindexed.Count -gt 0) { "INFO: 未被根索引覆盖的切片: $(($unindexed | ForEach-Object Name) -join ', ')" }
    $sliceNonEmpty = ($slices | ForEach-Object { (Get-Content $_.FullName | Where-Object { $_ -match '\S' }).Count } | Measure-Object -Sum).Sum
    "INFO: 切片总数=$($slices.Count)；切片总非空行=$sliceNonEmpty；根+切片总非空行=$($rootNonEmpty + $sliceNonEmpty)"
    foreach ($s in $slices) {
      $n = (Get-Content $s.FullName | Where-Object { $_ -match '\S' }).Count
      if ($n -gt 200) { "INFO: 单切片超过 200 非空行（提示复核，不自动再拆）: $($s.FullName.Substring((Get-Location).Path.Length + 1).Replace('\','/'))=$n" }
    }
  }
}
# 模板本地化基线漂移（只读 INFO；base_template_release: none/partial 属局部基线）
$verify = '.memory/state/verify.md'
if ((Test-Path $verify) -and (Test-Path '.memory/VERSION')) {
  $verifyText = Get-Content -Raw -Encoding UTF8 $verify
  $m = [regex]::Match($verifyText, '(?ms)^## 模板本地化基线[^\n]*\n(.*?)(?=^## |\z)')
  if ($m.Success) {
    $section = [regex]::Replace($m.Groups[1].Value, '(?s)<!--.*?-->', '')
    $base = [regex]::Match($section, '(?m)^\s*-?\s*`?base_template_release`?\s*[:：]\s*`?([^`\s]+)').Groups[1].Value
    $scope = [regex]::Match($section, '(?m)^\s*-?\s*`?localized_scope`?\s*[:：]\s*`?([^`\n]+)').Groups[1].Value.Trim()
    $ver = (Select-String -Path '.memory/VERSION' -Pattern '^\s*template_release\s*:\s*(.+)$').Matches.Groups[1].Value.Trim()
    "INFO: 本地化基线 base_template_release=$base；localized_scope=$scope；VERSION template_release=$ver"
    if ($base -ne 'none' -and $scope -notmatch '^partial' -and $base -and $ver -and $base -ne $ver) { "INFO: 本地化基线可能落后于 .memory/VERSION（可运行 /template-localization 做增量本地化）" }
  }
}
```
