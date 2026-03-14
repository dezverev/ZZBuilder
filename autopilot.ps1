# Autopilot Pipeline (PowerShell)
# Coordination: shared docs (status.md, work-items.md, ledgers) + piped output between stages
# Each stage reads its shared docs AND receives the previous stage's output as context.
#
# Usage:
#   .\autopilot.ps1                          # Run full pipeline once
#   .\autopilot.ps1 -n 3                     # Run full pipeline 3 times
#   .\autopilot.ps1 -s 4                     # Run only stage 4
#   .\autopilot.ps1 -s "2-5"                 # Run stages 2 through 5
#   .\autopilot.ps1 -n 5 -s "4-6"           # Loop stages 4-6 five times
#   .\autopilot.ps1 -prompt "focus on streaming perf"

param(
    [int]$n = 1,
    [string]$s = "",
    [string]$prompt = "",
    [switch]$help
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PipelineDir = Join-Path $ScriptDir "pipeline"
$LedgerDir = Join-Path $PipelineDir "ledgers"
$LogDir = Join-Path $PipelineDir "logs"

$StageNames = @{
    1 = "stage-1-status"
    2 = "stage-2-design"
    3 = "stage-3-architecture"
    4 = "stage-4-develop"
    5 = "stage-5-optimize"
    6 = "stage-6-test"
    7 = "stage-7-ship"
}

$StageLabels = @{
    1 = "Status"
    2 = "Design"
    3 = "Architecture"
    4 = "Develop"
    5 = "Optimize"
    6 = "Test"
    7 = "Ship"
}

$StageReads = @{
    1 = "ledgers/*, work-items.md"
    2 = "status.md, work-items.md, docs/product-design.md"
    3 = "status.md, work-items.md, docs/product-design.md, docs/architecture.md"
    4 = "work-items.md, docs/*, optimize+test ledgers"
    5 = "docs/architecture.md (whole codebase)"
    6 = "docs/* (whole codebase)"
    7 = "status.md, work-items.md, optimize+test ledgers"
}

$StageWrites = @{
    1 = "status.md"
    2 = "docs/product-design.md, work-items.md"
    3 = "docs/architecture.md, work-items.md"
    4 = "source code, work-items.md (status updates)"
    5 = "optimize ledger, source code (perf fixes)"
    6 = "test ledger, test files, source code (bug fixes)"
    7 = "CHANGELOG.md, build artifacts"
}

if ($help) {
    Write-Host "ZZCode Autopilot Pipeline"
    Write-Host ""
    Write-Host "Usage:"
    Write-Host "  .\autopilot.ps1                          Run full pipeline once"
    Write-Host "  .\autopilot.ps1 -n 3                     Run full pipeline 3 times"
    Write-Host "  .\autopilot.ps1 -s 4                     Run only stage 4"
    Write-Host "  .\autopilot.ps1 -s `"2-5`"                 Run stages 2 through 5"
    Write-Host "  .\autopilot.ps1 -n 5 -s `"4-6`"           Loop stages 4-6 five times"
    Write-Host "  .\autopilot.ps1 -prompt `"focus on X`"     Pass prompt context"
    Write-Host ""
    Write-Host "Stages:"
    for ($i = 1; $i -le 7; $i++) {
        Write-Host ("  {0}. {1,-15} reads: {2,-45} writes: {3}" -f $i, $StageLabels[$i], $StageReads[$i], $StageWrites[$i])
    }
    Write-Host ""
    Write-Host "Shared documents:"
    Write-Host "  pipeline/status.md       - project state (Status -> Design, Arch)"
    Write-Host "  pipeline/work-items.md   - task list (Design, Arch -> Develop)"
    Write-Host "  pipeline/ledgers/        - per-stage logs (Optimize, Test -> Develop)"
    exit 0
}

# Determine which stages to run per loop
if ($s -match "^\d+-\d+$") {
    $parts = $s -split "-"
    $Stages = [int]$parts[0]..[int]$parts[1]
} elseif ($s -match "^\d+$") {
    $Stages = @([int]$s)
} else {
    $Stages = 1..7
}

New-Item -ItemType Directory -Force -Path $LedgerDir | Out-Null
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

Write-Host "============================================"
Write-Host "  Autopilot Pipeline"
Write-Host "  Loops:  $n"
Write-Host "  Stages: $($Stages -join ', ')"
if ($prompt) { Write-Host "  Prompt: $prompt" }
Write-Host "============================================"
Write-Host ""

for ($Loop = 1; $Loop -le $n; $Loop++) {
    $RunTs = Get-Date -Format "yyyyMMdd-HHmmss"

    Write-Host ""
    Write-Host ">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
    Write-Host "  Loop $Loop / $n   ($RunTs)"
    Write-Host ">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
    Write-Host ""

    # Clean test-workspace so pipe mode tests start fresh each loop
    $TestWorkspace = Join-Path $ScriptDir "test-workspace"
    if (Test-Path $TestWorkspace) { Remove-Item -Recurse -Force $TestWorkspace }
    New-Item -ItemType Directory -Force -Path $TestWorkspace | Out-Null

    # Show shared doc state
    Write-Host "Shared doc state:"
    foreach ($doc in @("status.md", "work-items.md")) {
        $path = Join-Path $PipelineDir $doc
        if (Test-Path $path) {
            $lines = (Get-Content $path).Count
            Write-Host "  ${doc}: $lines lines"
        } else {
            Write-Host "  ${doc}: (not yet created)"
        }
    }
    $ledgerCount = (Get-ChildItem $LedgerDir -Filter "*.md" -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne ".gitkeep" }).Count
    Write-Host "  ledgers: $ledgerCount files"
    Write-Host ""

    $PrevOutput = ""

    foreach ($StageNum in $Stages) {
        $Skill = $StageNames[$StageNum]
        $Label = $StageLabels[$StageNum]
        $LogFile = Join-Path $LogDir "${Skill}-${RunTs}.log"

        Write-Host "----------------------------------------------"
        Write-Host ">> Stage ${StageNum}: $Label  (loop $Loop/$n)"
        Write-Host "   Reads:  $($StageReads[$StageNum])"
        Write-Host "   Writes: $($StageWrites[$StageNum])"
        Write-Host "   Log:    $LogFile"
        Write-Host "----------------------------------------------"

        $SkillArgs = ""

        if ($PrevOutput) {
            $SkillArgs = "## Previous Stage Output`n$PrevOutput`n`n"
        }

        if ($prompt) {
            $SkillArgs += "## User Direction`n$prompt"
        }

        try {
            $FullPrompt = "/$Skill $SkillArgs"
            $StageOutput = $FullPrompt | claude --print `
                --allowedTools "Read,Write,Edit,Glob,Grep,Bash" `
                2>"${LogFile}.stderr"

            $StageOutput | Write-Host
            $StageOutput | Out-File -FilePath $LogFile -Encoding utf8
            $PrevOutput = $StageOutput

            $LineCount = ($StageOutput -split "`n").Count

            Write-Host ""
            Write-Host "[OK] Stage ${StageNum} ($Label) complete - $LineCount lines output"

            foreach ($doc in @("status.md", "work-items.md")) {
                $path = Join-Path $PipelineDir $doc
                if (Test-Path $path) {
                    $lines = (Get-Content $path).Count
                    Write-Host "  ${doc}: $lines lines"
                }
            }
            Write-Host ""
        }
        catch {
            Write-Host "[FAIL] Stage ${StageNum} ($Label) failed!" -ForegroundColor Red
            Write-Host "  Error: $_" -ForegroundColor Red
            if (Test-Path "${LogFile}.stderr") {
                Write-Host "  stderr: $(Get-Content "${LogFile}.stderr")" -ForegroundColor Red
            }
            exit 1
        }
    }

    Write-Host "<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<"
    Write-Host "  Loop $Loop / $n complete"
    Write-Host "<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<"
}

Write-Host ""
Write-Host "============================================"
Write-Host "  Pipeline complete! ($n loops)"
Write-Host "  Logs:    $LogDir\"
Write-Host "  Status:  pipeline\status.md"
Write-Host "  Items:   pipeline\work-items.md"
Write-Host "  Ledgers: pipeline\ledgers\"
Write-Host "============================================"
