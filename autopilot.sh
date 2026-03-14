#!/usr/bin/env bash
set -euo pipefail

# Autopilot Pipeline
# Coordination: shared docs (status.md, work-items.md, ledgers) + piped output between stages
# Each stage reads its shared docs AND receives the previous stage's output as context.
# Output is also printed to terminal so you can see it.
#
# Usage:
#   ./autopilot.sh                    # Run full pipeline once
#   ./autopilot.sh -n 3              # Run full pipeline 3 times
#   ./autopilot.sh -s 4              # Run only stage 4
#   ./autopilot.sh -s 2-5            # Run stages 2 through 5
#   ./autopilot.sh -n 5 -s 4-6      # Loop stages 4-6 five times
#   ./autopilot.sh -prompt "add grep improvements"
#   ./autopilot.sh -v                # Verbose — show all tool calls

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PIPELINE_DIR="$SCRIPT_DIR/pipeline"
LEDGER_DIR="$PIPELINE_DIR/ledgers"
LOG_DIR="$PIPELINE_DIR/logs"

declare -A STAGE_NAMES=(
    [1]="stage-1-status"
    [2]="stage-2-design"
    [3]="stage-3-architecture"
    [4]="stage-4-develop"
    [5]="stage-5-optimize"
    [6]="stage-6-test"
    [7]="stage-7-ship"
)

declare -A STAGE_LABELS=(
    [1]="Status"
    [2]="Design"
    [3]="Architecture"
    [4]="Develop"
    [5]="Optimize"
    [6]="Test"
    [7]="Ship"
)

declare -A STAGE_READS=(
    [1]="ledgers/*, work-items.md"
    [2]="status.md, work-items.md, docs/product-design.md"
    [3]="status.md, work-items.md, docs/product-design.md, docs/architecture.md"
    [4]="work-items.md, docs/*, optimize+test ledgers"
    [5]="docs/architecture.md (whole codebase)"
    [6]="docs/* (whole codebase)"
    [7]="status.md, work-items.md, optimize+test ledgers"
)

declare -A STAGE_WRITES=(
    [1]="status.md"
    [2]="docs/product-design.md, work-items.md"
    [3]="docs/architecture.md, work-items.md"
    [4]="source code, work-items.md (status updates)"
    [5]="optimize ledger, source code (perf fixes)"
    [6]="test ledger, test files, source code (bug fixes)"
    [7]="CHANGELOG.md, build artifacts"
)

# Parse arguments
LOOPS=1
STAGE_FILTER=""
USER_PROMPT=""
VERBOSE=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        -n)
            shift
            LOOPS="$1"
            shift
            ;;
        -s|--stages)
            shift
            STAGE_FILTER="$1"
            shift
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -prompt)
            shift
            USER_PROMPT="$1"
            shift
            ;;
        -h|--help)
            echo "ZZCode Autopilot Pipeline"
            echo ""
            echo "Usage:"
            echo "  ./autopilot.sh                          Run full pipeline once"
            echo "  ./autopilot.sh -n 3                     Run full pipeline 3 times"
            echo "  ./autopilot.sh -s 4                     Run only stage 4"
            echo "  ./autopilot.sh -s 2-5                   Run stages 2 through 5"
            echo "  ./autopilot.sh -n 5 -s 4-6             Loop stages 4-6 five times"
            echo "  ./autopilot.sh -prompt \"focus on X\"     Pass prompt context"
            echo "  ./autopilot.sh -v                       Verbose — show tool calls"
            echo ""
            echo "Stages:"
            for i in $(seq 1 7); do
                printf "  %d. %-15s reads: %-45s writes: %s\n" \
                    "$i" "${STAGE_LABELS[$i]}" "${STAGE_READS[$i]}" "${STAGE_WRITES[$i]}"
            done
            echo ""
            echo "Shared documents:"
            echo "  pipeline/status.md       — project state (Status -> Design, Arch)"
            echo "  pipeline/work-items.md   — task list (Design, Arch -> Develop)"
            echo "  pipeline/ledgers/        — per-stage logs (Optimize, Test -> Develop)"
            exit 0
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

# Determine which stages to run per loop
if [[ -n "$STAGE_FILTER" ]]; then
    if [[ "$STAGE_FILTER" == *-* ]]; then
        STAGES=($(seq "${STAGE_FILTER%-*}" "${STAGE_FILTER#*-}"))
    else
        STAGES=("$STAGE_FILTER")
    fi
else
    STAGES=($(seq 1 7))
fi

mkdir -p "$LEDGER_DIR" "$LOG_DIR"

echo "============================================"
echo "  Autopilot Pipeline"
echo "  Loops:  $LOOPS"
echo "  Stages: ${STAGES[*]}"
[[ -n "$USER_PROMPT" ]] && echo "  Prompt: $USER_PROMPT"
$VERBOSE && echo "  Verbose: on"
echo "============================================"
echo ""

for (( LOOP=1; LOOP<=LOOPS; LOOP++ )); do
    RUN_TS="$(date +%Y%m%d-%H%M%S)"

    echo ""
    echo ">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
    echo "  Loop $LOOP / $LOOPS   ($RUN_TS)"
    echo ">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
    echo ""

    # Clean test-workspace so pipe mode tests start fresh each loop
    rm -rf "$SCRIPT_DIR/test-workspace"
    mkdir -p "$SCRIPT_DIR/test-workspace"

    # Show shared doc state
    echo "Shared doc state:"
    for doc in "$PIPELINE_DIR/status.md" "$PIPELINE_DIR/work-items.md"; do
        if [[ -f "$doc" ]]; then
            LINES=$(wc -l < "$doc")
            echo "  $(basename "$doc"): ${LINES} lines"
        else
            echo "  $(basename "$doc"): (not yet created)"
        fi
    done
    LEDGER_COUNT=$(find "$LEDGER_DIR" -name "*.md" -not -name ".gitkeep" 2>/dev/null | wc -l)
    echo "  ledgers: ${LEDGER_COUNT} files"
    echo ""

    # Carry previous stage output forward within each loop
    PREV_OUTPUT=""

    for STAGE_NUM in "${STAGES[@]}"; do
        SKILL="${STAGE_NAMES[$STAGE_NUM]}"
        LABEL="${STAGE_LABELS[$STAGE_NUM]}"
        LOG_FILE="$LOG_DIR/${SKILL}-${RUN_TS}.log"

        echo "----------------------------------------------"
        echo "> Stage $STAGE_NUM: $LABEL  (loop $LOOP/$LOOPS)"
        echo "  Reads:  ${STAGE_READS[$STAGE_NUM]}"
        echo "  Writes: ${STAGE_WRITES[$STAGE_NUM]}"
        echo "  Log:    $LOG_FILE"
        echo "----------------------------------------------"

        SKILL_ARGS=""

        if [[ -n "$PREV_OUTPUT" ]]; then
            SKILL_ARGS="## Previous Stage Output\n${PREV_OUTPUT}\n\n"
        fi

        if [[ -n "$USER_PROMPT" ]]; then
            SKILL_ARGS="${SKILL_ARGS}## User Direction\n$USER_PROMPT"
        fi

        CLAUDE_ARGS=(--print --allowedTools "Read,Write,Edit,Glob,Grep,Bash")
        $VERBOSE && CLAUDE_ARGS+=(--verbose)

        STAGE_OUTPUT=$(echo "/$SKILL $SKILL_ARGS" | claude "${CLAUDE_ARGS[@]}" \
            2>"$LOG_FILE.stderr" | tee "$LOG_FILE") || {
            echo "x Stage $STAGE_NUM ($LABEL) failed! Check $LOG_FILE" >&2
            echo "  stderr: $(cat "$LOG_FILE.stderr" 2>/dev/null)" >&2
            exit 1
        }

        PREV_OUTPUT="$STAGE_OUTPUT"

        LINE_COUNT=$(echo "$STAGE_OUTPUT" | wc -l)
        echo ""
        echo "+ Stage $STAGE_NUM ($LABEL) complete — ${LINE_COUNT} lines output"

        for doc in "$PIPELINE_DIR/status.md" "$PIPELINE_DIR/work-items.md"; do
            if [[ -f "$doc" ]]; then
                LINES=$(wc -l < "$doc")
                echo "  $(basename "$doc"): ${LINES} lines"
            fi
        done
        echo ""
    done

    echo "<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<"
    echo "  Loop $LOOP / $LOOPS complete"
    echo "<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<"
done

echo ""
echo "============================================"
echo "  Pipeline complete! ($LOOPS loops)"
echo "  Logs:    $LOG_DIR/"
echo "  Status:  pipeline/status.md"
echo "  Items:   pipeline/work-items.md"
echo "  Ledgers: pipeline/ledgers/"
echo "============================================"
