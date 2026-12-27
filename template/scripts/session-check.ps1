<#
.SYNOPSIS
项目本地化的会话启动/收尾一键检查脚本（模板参考，默认 PowerShell 7+）。

.DESCRIPTION
模板基线参考脚本：复制到目标项目的 scripts/session-check.ps1 后，按项目实际文档路径、
工具链（测试/构建/lint/发布）与可用工具增删检查项。默认只读检查，不 commit/push、不自动修复。
缺失的可选工具（betterleaks、markdownlint-cli2、lychee）记 SKIP；可在项目本地化时去掉 -Optional
把它们改为必需项。

可选开关：
  -SkipBetterleaks  跳过 Betterleaks 记忆/命令与暂存区扫描
  -SkipGit          跳过 git status 与 git diff --check

退出码：0 = 无 FAIL（可有 SKIP）；1 = 存在 FAIL。
默认放在 scripts/ 下运行；若更换位置请调整 $repoRoot。
#>
[CmdletBinding()]
param(
    [switch]$SkipBetterleaks,
    [switch]$SkipGit
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$script:Passed = 0
$script:Failed = 0
$script:Skipped = 0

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
    Write-Host ("> {0} {1}" -f $Command, ($Arguments -join " ")) -ForegroundColor DarkGray
    $output = & $Command @Arguments 2>&1
    $code = $LASTEXITCODE
    if ($null -ne $output) {
        $output | ForEach-Object { Write-Host (($_ | Out-String).TrimEnd()) }
    }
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
    Write-Host ("> rg --hidden --no-ignore -n '$pattern' {0}" -f ($targets -join " ")) -ForegroundColor DarkGray
    $output = & rg --hidden --no-ignore -n $pattern @targets 2>&1
    $code = $LASTEXITCODE
    if ($code -eq 1) {
        Write-Result -Name "placeholders" -Status "PASS" -Detail "none"
        $script:Passed++
    } elseif ($code -eq 0) {
        if ($null -ne $output) {
            $output | ForEach-Object { Write-Host (($_ | Out-String).TrimEnd()) }
        }
        Write-Result -Name "placeholders" -Status "FAIL" -Detail "unfilled project placeholders"
        $script:Failed++
    } else {
        if ($null -ne $output) {
            $output | ForEach-Object { Write-Host (($_ | Out-String).TrimEnd()) }
        }
        Write-Result -Name "placeholders" -Status "FAIL" -Detail "rg error (exit code $code)"
        $script:Failed++
    }
}

Push-Location $repoRoot
try {
    Write-Host "=== session check (template reference) ===" -ForegroundColor Cyan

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
            Write-Host "> git status --short --branch" -ForegroundColor DarkGray
            $statusOutput = & git status --short --branch 2>&1
            $statusCode = $LASTEXITCODE
            if ($null -ne $statusOutput) {
                $statusOutput | ForEach-Object { Write-Host ([string]$_) }
            }
            if ($statusCode -eq 0) {
                Write-Result -Name "git status" -Status "PASS"
                $script:Passed++
            } else {
                Write-Result -Name "git status" -Status "FAIL" -Detail "exit code $statusCode"
                $script:Failed++
            }
            Write-Host "> git diff --check" -ForegroundColor DarkGray
            $diffCheckOutput = & git diff --check 2>&1
            $diffCheckCode = $LASTEXITCODE
            if ($null -ne $diffCheckOutput -and $diffCheckCode -ne 0) {
                $diffCheckOutput | ForEach-Object { Write-Host ([string]$_) }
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
        Write-Result -Name "betterleaks (staged)" -Status "SKIP" -Detail "-SkipBetterleaks"
        $script:Skipped += 2
    } elseif (-not (Get-Command betterleaks -ErrorAction SilentlyContinue)) {
        Write-Result -Name "betterleaks (memory/commands)" -Status "SKIP" -Detail "not installed (optional)"
        Write-Result -Name "betterleaks (staged)" -Status "SKIP" -Detail "not installed (optional)"
        $script:Skipped += 2
    } else {
        $scanArgs = @("fs", ".memory", ".opencode/commands", "--redact", "--no-banner", "--log-level", "warn", "--validate=false", "--analyze=false")
        if (Test-Path ".betterleaksignore") {
            $scanArgs += @("--ignore-file", ".betterleaksignore")
        }
        Invoke-NativeCheck -Name "betterleaks (memory/commands)" -Command "betterleaks" -Arguments $scanArgs

        $git = Get-Command git -ErrorAction SilentlyContinue
        if (-not $git) {
            Write-Result -Name "betterleaks (staged)" -Status "SKIP" -Detail "git not available"
            $script:Skipped++
        } else {
            & git diff --cached --quiet 2>$null
            $stagedCode = $LASTEXITCODE
            if ($stagedCode -eq 0) {
                Write-Result -Name "betterleaks (staged)" -Status "SKIP" -Detail "no staged changes"
                $script:Skipped++
            } elseif ($stagedCode -ne 1) {
                Write-Result -Name "betterleaks (staged)" -Status "FAIL" -Detail "git diff --cached --quiet exit code $stagedCode"
                $script:Failed++
            } else {
                $stagedArgs = @("stdin", "--git-diff", "--redact", "--no-banner", "--log-level", "warn", "--validate=false", "--analyze=false")
                if (Test-Path ".betterleaksignore") {
                    $stagedArgs += @("--ignore-file", ".betterleaksignore")
                }
                Write-Host ("> git diff --cached ... | betterleaks {0}" -f ($stagedArgs -join " ")) -ForegroundColor DarkGray
                $diffOutput = & git diff --cached --no-ext-diff --no-textconv --no-color --src-prefix=a/ --dst-prefix=b/ 2>&1
                $diffCode = $LASTEXITCODE
                if ($diffCode -ne 0) {
                    Write-Result -Name "betterleaks (staged)" -Status "FAIL" -Detail "git diff --cached exit code $diffCode"
                    $script:Failed++
                } else {
                    $scanOutput = $diffOutput | & betterleaks @stagedArgs 2>&1
                    $scanCode = $LASTEXITCODE
                    if ($null -ne $scanOutput) {
                        $scanOutput | ForEach-Object { Write-Host (($_ | Out-String).TrimEnd()) }
                    }
                    if ($scanCode -eq 0) {
                        Write-Result -Name "betterleaks (staged)" -Status "PASS"
                        $script:Passed++
                    } else {
                        Write-Result -Name "betterleaks (staged)" -Status "FAIL" -Detail "exit code $scanCode (see workflow 10.4 for acceptable strings)"
                        $script:Failed++
                    }
                }
            }
        }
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
    Invoke-NativeCheck -Name "lychee (active docs and memory)" -Command "lychee" -Arguments $lycheeActiveArgs -Optional
    Invoke-NativeCheck -Name "lychee (repo, excluding archive)" -Command "lychee" -Arguments @("--offline", "--no-progress", "--exclude-path", ".memory/archive", ".") -Optional

    Invoke-PlaceholderCheck

    Write-Host ("=== Summary: PASS {0} / FAIL {1} / SKIP {2} ===" -f $script:Passed, $script:Failed, $script:Skipped) -ForegroundColor Cyan
    if ($script:Failed -gt 0) { exit 1 }
    exit 0
} finally {
    Pop-Location
}
