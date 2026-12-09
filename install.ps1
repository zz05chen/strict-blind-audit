param(
    [ValidateSet("antigravity", "claude", "codex", "cursor", "all")]
    [string]$Target = "antigravity",
    [switch]$WithRule,
    [string]$ProjectDir = (Get-Location).Path
)

$ErrorActionPreference = "Stop"
$RepoRoot    = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillSrc    = Join-Path $RepoRoot "skills\strict-blind-audit\SKILL.md"
$ProfilesSrc = Join-Path $RepoRoot "profiles"
$RuleSrc     = Join-Path $RepoRoot "rules\strict-blind-audit.md"
$CursorSrc   = Join-Path $RepoRoot "rules\strict-blind-audit.mdc"

function Install-SkillBundle([string]$DestDir) {
    $ProfDest = Join-Path $DestDir "profiles"
    New-Item -ItemType Directory -Force -Path $ProfDest | Out-Null
    Copy-Item -Force $SkillSrc (Join-Path $DestDir "SKILL.md")
    Copy-Item -Force (Join-Path $ProfilesSrc "*.md") $ProfDest
    Write-Host "[OK] Installed skill + profiles -> $DestDir" -ForegroundColor Green
}

$targets = if ($Target -eq "all") { @("antigravity", "claude", "codex", "cursor") } else { @($Target) }

foreach ($t in $targets) {
    switch ($t) {
        "antigravity" {
            Install-SkillBundle (Join-Path $HOME ".gemini\config\skills\strict-blind-audit")
            if ($WithRule) {
                $rDir = Join-Path $HOME ".gemini\config\rules"
                New-Item -ItemType Directory -Force -Path $rDir | Out-Null
                Copy-Item -Force $RuleSrc (Join-Path $rDir "strict-blind-audit.md")
                Write-Host "[OK] Installed Antigravity rule -> $rDir\strict-blind-audit.md" -ForegroundColor Cyan
            }
        }
        "claude" {
            Install-SkillBundle (Join-Path $HOME ".claude\skills\strict-blind-audit")
        }
        "codex" {
            Install-SkillBundle (Join-Path $HOME ".codex\skills\strict-blind-audit")
        }
        "cursor" {
            $cDir = Join-Path $ProjectDir ".cursor\rules"
            New-Item -ItemType Directory -Force -Path $cDir | Out-Null
            Copy-Item -Force $CursorSrc (Join-Path $cDir "strict-blind-audit.mdc")
            Write-Host "[OK] Installed Cursor rule      -> $cDir\strict-blind-audit.mdc" -ForegroundColor Magenta
        }
    }
}

Write-Host "`nDone! Start a new session to activate strict-blind-audit." -ForegroundColor Yellow
