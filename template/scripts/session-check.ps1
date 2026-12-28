<#
.SYNOPSIS
项目本地化的会话启动/收尾一键检查脚本（模板参考，默认 PowerShell 7+）。

.DESCRIPTION
模板基线参考脚本：复制到目标项目的 scripts/session-check.ps1 后，按项目实际文档路径、
工具链（测试/构建/lint）与可用工具增删检查项。默认只读检查，不 commit/push、不自动修复。
缺失的可选工具（betterleaks、markdownlint-cli2、lychee）记 SKIP；可在项目本地化时去掉 -Optional
把它们改为必需项。

可选开关：
  -SkipBetterleaks  跳过 Betterleaks 记忆/命令与暂存区扫描
  -SkipGit          跳过 git status 与 git diff --check
  -StagedOnly       仅运行暂存区 Betterleaks 门禁（用于分批原子提交；不运行其他全量检查）
  -SummaryOnly      汇总模式：只输出 PASS/FAIL/SKIP 与失败项输出末尾；完整输出写入临时日志并给出路径

退出码：0 = 无 FAIL（可有 SKIP）；1 = 存在 FAIL。
默认放在 scripts/ 下运行；若更换位置请调整 $repoRoot。
#>
[CmdletBinding()]
param(
    [switch]$SkipBetterleaks,
    [switch]$SkipGit,
    [switch]$StagedOnly,
    [switch]$SummaryOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$script:Passed = 0
$script:Failed = 0
$script:Skipped = 0
$script:SummaryOnly = [bool]$SummaryOnly
$script:LogPath = ""
if ($script:SummaryOnly) {
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
    $script:LogPath = Join-Path ([System.IO.Path]::GetTempPath()) ("session-check-{0}.log" -f $stamp)
    Set-Content -Path $script:LogPath -Value "" -Encoding UTF8
}

function Write-Result {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$Status,
        [string]$Detail = ""
    )
    $line = "[{0}] {1}" -f $Status, $Name
    if ($Detail) { $line += " - $Detail" }
    $color = switch ($Status) {
        "PASS" { "Green" }
        "FAIL" { "Red" }
        "SKIP" { "Yellow" }
        default { "Gray" }
    }
    Write-Host $line -ForegroundColor $color
}

function Write-CommandHeader {
    param([Parameter(Mandatory = $true)][string]$Text)
    if (-not $script:SummaryOnly) {
        Write-Host ("> " + $Text) -ForegroundColor DarkGray
    }
}

function Add-ToLog {
    param(
        [Parameter(Mandatory = $true)][string]$Label,
        $Output
    )
    if (-not $script:SummaryOnly -or $null -eq $Output) { return }
    $text = ($Output | ForEach-Object { (($_ | Out-String).TrimEnd()) }) -join "`n"
    Add-Content -Path $script:LogPath -Value ("`n=== [{0}] {1} ===`n{2}" -f (Get-Date -Format 'HH:mm:ss'), $Label, $text) -Encoding UTF8
}

function Write-CommandOutput {
    param(
        [Parameter(Mandatory = $true)][string]$Label,
        $Output,
        [bool]$Failed = $false
    )
    if ($null -eq $Output) { return }
    if ($script:SummaryOnly) {
        Add-ToLog -Label $Label -Output $Output
        if ($Failed) {
            $lines = @($Output | ForEach-Object { (($_ | Out-String).TrimEnd()) })
            $tailCount = 40
            $tail = if ($lines.Count -gt $tailCount) { $lines[($lines.Count - $tailCount)..($lines.Count - 1)] } else { $lines }
            Write-Host ("--- {0} 失败输出末尾（最多 {1} 行；完整日志见汇总下方路径）---" -f $Label, $tailCount) -ForegroundColor DarkYellow
            $tail | ForEach-Object { Write-Host $_ }
        }
        return
    }
    $Output | ForEach-Object { Write-Host (($_ | Out-String).TrimEnd()) }
}

function Complete-SessionCheck {
    if ($script:SummaryOnly -and $script:LogPath) {
        Write-Host ("完整日志: {0}（临时文件，含命令原始输出，勿提交）" -f $script:LogPath) -ForegroundColor DarkGray
    }
    Write-Host ("=== Summary: PASS {0} / FAIL {1} / SKIP {2} ===" -f $script:Passed, $script:Failed, $script:Skipped) -ForegroundColor Cyan
    if ($script:Failed -gt 0) { exit 1 }
    exit 0
}

function Invoke-NativeCheck {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$Command,
        [string[]]$Arguments = @(),
        [switch]$Optional
    )
    $resolved = Get-Command $Command -ErrorAction SilentlyContinue
    if (-not $resolved) {
        if ($Optional) {
            Write-Result -Name $Name -Status "SKIP" -Detail "not installed (optional)"
            $script:Skipped++
        } else {
            Write-Result -Name $Name -Status "FAIL" -Detail "command not found: $Command"
            $script:Failed++
        }
        return
    }
    Write-CommandHeader ("{0} {1}" -f $Command, ($Arguments -join " "))
    $output = & $Command @Arguments 2>&1
    $code = $LASTEXITCODE
    Write-CommandOutput -Label $Name -Output $output -Failed ($code -ne 0)
    if ($code -eq 0) {
        Write-Result -Name $Name -Status "PASS"
        $script:Passed++
    } else {
        Write-Result -Name $Name -Status "FAIL" -Detail "exit code $code"
        $script:Failed++
    }
}

function Invoke-PlaceholderCheck {
    $resolved = Get-Command rg -ErrorAction SilentlyContinue
    if (-not $resolved) {
        Write-Result -Name "placeholders" -Status "FAIL" -Detail "command not found: rg"
        $script:Failed++
        return
    }
    $pattern = '<!-- TODO\(project\):'
    $targets = @("AGENTS.md", ".memory", "doc", "ENVIRONMENT_CHECKLIST.md")
    $rgArgs = @("--hidden", "--no-ignore", "-n", $pattern, "--glob", "!.memory/archive/**") + $targets
    Write-CommandHeader ("rg --hidden --no-ignore -n '{0}' --glob '!.memory/archive/**' {1}" -f $pattern, ($targets -join " "))
    $output = & rg @rgArgs 2>&1
    $code = $LASTEXITCODE
    if ($code -eq 1) {
        Write-Result -Name "placeholders" -Status "PASS" -Detail "none"
        $script:Passed++
    } elseif ($code -eq 0) {
        Write-CommandOutput -Label "placeholders" -Output $output -Failed $true
        Write-Result -Name "placeholders" -Status "FAIL" -Detail "unfilled project placeholders"
        $script:Failed++
    } else {
        Write-CommandOutput -Label "placeholders" -Output $output -Failed $true
        Write-Result -Name "placeholders" -Status "FAIL" -Detail "rg error (exit code $code)"
        $script:Failed++
    }
}

function Invoke-BetterleaksStagedCheck {
    param([switch]$RequireGit)
    if ($SkipBetterleaks) {
        Write-Result -Name "betterleaks (staged)" -Status "SKIP" -Detail "-SkipBetterleaks"
        $script:Skipped++
        return
    }
    if (-not (Get-Command betterleaks -ErrorAction SilentlyContinue)) {
        Write-Result -Name "betterleaks (staged)" -Status "SKIP" -Detail "not installed (optional)"
        $script:Skipped++
        return
    }
    $git = Get-Command git -ErrorAction SilentlyContinue
    if (-not $git) {
        if ($RequireGit) {
            Write-Result -Name "betterleaks (staged)" -Status "FAIL" -Detail "command not found: git"
            $script:Failed++
        } else {
            Write-Result -Name "betterleaks (staged)" -Status "SKIP" -Detail "git not available"
            $script:Skipped++
        }
        return
    }
    & git diff --cached --quiet 2>$null
    $stagedCode = $LASTEXITCODE
    if ($stagedCode -eq 0) {
        Write-Result -Name "betterleaks (staged)" -Status "SKIP" -Detail "no staged changes"
        $script:Skipped++
        return
    }
    if ($stagedCode -ne 1) {
        Write-Result -Name "betterleaks (staged)" -Status "FAIL" -Detail "git diff --cached --quiet exit code $stagedCode"
        $script:Failed++
        return
    }
    $stagedArgs = @("stdin", "--git-diff", "--redact", "--no-banner", "--log-level", "warn", "--validate=false", "--analyze=false")
    if (Test-Path ".betterleaksignore") {
        $stagedArgs += @("--ignore-file", ".betterleaksignore")
    }
    Write-CommandHeader ("git diff --cached ... | betterleaks {0}" -f ($stagedArgs -join " "))
    # 直接管道传递；不要给 git diff 加 2>&1（PowerShell 会改写对象流导致 diff 头部语法异常），也不要先捕获到变量再重放
    $scanOutput = & git diff --cached --no-ext-diff --no-textconv --no-color --src-prefix=a/ --dst-prefix=b/ | & betterleaks @stagedArgs 2>&1
    $scanCode = $LASTEXITCODE
    Write-CommandOutput -Label "betterleaks (staged)" -Output $scanOutput -Failed ($scanCode -ne 0)
    if ($scanCode -eq 0) {
        Write-Result -Name "betterleaks (staged)" -Status "PASS"
        $script:Passed++
    } else {
        Write-Result -Name "betterleaks (staged)" -Status "FAIL" -Detail "exit code $scanCode (see workflow 10.4 for acceptable strings)"
        $script:Failed++
    }
}

Push-Location $repoRoot
try {
    $modeSuffix = ""
    if ($StagedOnly) { $modeSuffix += " / staged only" }
    if ($SummaryOnly) { $modeSuffix += " / summary only" }
    Write-Host ("=== session check (template reference{0}) ===" -f $modeSuffix) -ForegroundColor Cyan

    if ($StagedOnly) {
        Invoke-BetterleaksStagedCheck -RequireGit
        Complete-SessionCheck
    }

    if ($SkipGit) {
        Write-Result -Name "git status" -Status "SKIP" -Detail "-SkipGit"
        Write-Result -Name "git diff --check" -Status "SKIP" -Detail "-SkipGit"
        $script:Skipped += 2
    } else {
        $git = Get-Command git -ErrorAction SilentlyContinue
        if (-not $git) {
            Write-Result -Name "git status" -Status "FAIL" -Detail "command not found: git"
            $script:Failed++
        } else {
            Write-CommandHeader "git status --short --branch"
            $statusOutput = & git status --short --branch 2>&1
            $statusCode = $LASTEXITCODE
            Write-CommandOutput -Label "git status" -Output $statusOutput -Failed ($statusCode -ne 0)
            if ($statusCode -eq 0) {
                Write-Result -Name "git status" -Status "PASS"
                $script:Passed++
            } else {
                Write-Result -Name "git status" -Status "FAIL" -Detail "exit code $statusCode"
                $script:Failed++
            }
            Write-CommandHeader "git diff --check"
            $diffCheckOutput = & git diff --check 2>&1
            $diffCheckCode = $LASTEXITCODE
            if ($null -ne $diffCheckOutput -and $diffCheckCode -ne 0) {
                Write-CommandOutput -Label "git diff --check" -Output $diffCheckOutput -Failed $true
            }
            if ($diffCheckCode -eq 0) {
                Write-Result -Name "git diff --check" -Status "PASS"
                $script:Passed++
            } else {
                Write-Result -Name "git diff --check" -Status "FAIL" -Detail "exit code $diffCheckCode"
                $script:Failed++
            }
        }
    }

    if ($SkipBetterleaks) {
        Write-Result -Name "betterleaks (memory/commands)" -Status "SKIP" -Detail "-SkipBetterleaks"
        $script:Skipped++
        Invoke-BetterleaksStagedCheck
    } elseif (-not (Get-Command betterleaks -ErrorAction SilentlyContinue)) {
        Write-Result -Name "betterleaks (memory/commands)" -Status "SKIP" -Detail "not installed (optional)"
        $script:Skipped++
        Invoke-BetterleaksStagedCheck
    } else {
        $scanArgs = @("fs", ".memory", ".opencode/commands")
        if (Test-Path "doc/agents") {
            foreach ($sliceFile in (Get-ChildItem -Path "doc/agents" -Filter "*.md" -File | Sort-Object Name)) {
                $scanArgs += (Join-Path "doc/agents" $sliceFile.Name)
            }
        }
        $scanArgs += @("--redact", "--no-banner", "--log-level", "warn", "--validate=false", "--analyze=false")
        if (Test-Path ".betterleaksignore") {
            $scanArgs += @("--ignore-file", ".betterleaksignore")
        }
        Invoke-NativeCheck -Name "betterleaks (memory/commands)" -Command "betterleaks" -Arguments $scanArgs
        Invoke-BetterleaksStagedCheck
    }

    Invoke-NativeCheck -Name "markdownlint-cli2" -Command "markdownlint-cli2" -Optional

    $lycheeActiveArgs = @(
        "--offline", "--no-progress",
        "doc/ai-development-workflow.md",
        ".memory/README.md",
        ".memory/index.md",
        ".memory/state/verify.md",
        "AGENTS.md",
        "ENVIRONMENT_CHECKLIST.md"
    )
    if (Test-Path "doc/agents") {
        $lycheeActiveArgs += @(Get-ChildItem -Path "doc/agents" -Filter "*.md" -File | Sort-Object Name | ForEach-Object { Join-Path "doc/agents" $_.Name })
    }
    Invoke-NativeCheck -Name "lychee (active docs and memory)" -Command "lychee" -Arguments $lycheeActiveArgs -Optional
    Invoke-NativeCheck -Name "lychee (repo, excluding archive)" -Command "lychee" -Arguments @("--offline", "--no-progress", "--exclude-path", ".memory/archive", ".") -Optional

    Invoke-PlaceholderCheck

    Complete-SessionCheck
} finally {
    Pop-Location
}
