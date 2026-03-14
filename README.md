# ZZBuilder

A self-developing project scaffold for Claude Code. Define what you want to build, and a 7-stage autopilot pipeline handles status checks, design, architecture, implementation, optimization, testing, and shipping — all driven by Claude.

## Quick Start

1. **Clone this repo** into your project directory
2. **Run `/init-design`** in Claude Code to bootstrap your project — it will ask you questions, understand what you want to build, and set up the pipeline
3. **Run the autopilot** to start building:
   ```bash
   ./autopilot.sh        # bash
   .\autopilot.ps1       # powershell
   ```

That's it. The pipeline reads your project docs, implements work items, tests them, and ships when ready.

## Skills (Slash Commands)

Use these in Claude Code by typing `/<skill-name>`.

### Project Setup
| Skill | What it does |
|-------|-------------|
| `/init-design` | Bootstrap a new project — asks questions, creates design docs, sets up the first milestone |
| `/followup-design` | Iterate after a milestone — review what worked, plan the next iteration |
| `/skill-review` | Specialize the pipeline stages for your specific project (replaces generic instructions with exact commands, file paths, and rules) |

### Pipeline Stages
| Skill | What it does |
|-------|-------------|
| `/stage-1-status` | Assess project health — does the core functionality work? |
| `/stage-2-design` | Design work items (max 5 per milestone, each with acceptance tests) |
| `/stage-3-architecture` | Break designs into technical tasks mapped to specific files |
| `/stage-4-develop` | Implement work items, test after every change |
| `/stage-5-optimize` | Cut bloat, delete dead code, simplify |
| `/stage-6-test` | Verify everything works — fix bugs, don't just report them |
| `/stage-7-ship` | Final quality gate — only ships if everything passes |

### Utilities
| Skill | What it does |
|-------|-------------|
| `/ship` | Manual git workflow — branch, commit, push, PR, merge |
| `/mcp-tool-maker` | Analyze your project and create MCP tools to accelerate development |

## Autopilot

The autopilot script runs pipeline stages sequentially, passing output from each stage to the next.

```bash
./autopilot.sh                    # Run all 7 stages once
./autopilot.sh -s 4               # Run only stage 4 (develop)
./autopilot.sh -s 2-5             # Run stages 2 through 5
./autopilot.sh -n 3               # Run the full pipeline 3 times
./autopilot.sh -n 5 -s 4-6       # Loop stages 4-6 five times
./autopilot.sh -prompt "focus on auth"   # Inject direction into every stage
./autopilot.sh -v                 # Verbose — show tool calls
```

### How Stages Communicate

Stages don't talk to each other directly. They communicate through shared documents:

```
pipeline/
  status.md              # Project health (written by Stage 1)
  work-items.md          # Task list with milestones (written by Stages 2-3, updated by 4)
  ledgers/
    stage-5-optimize.md  # Optimization log
    stage-6-test.md      # Test results log
  logs/                  # Raw output logs per run

docs/
  product-design.md      # Product vision and features
  architecture.md        # Technical architecture
  how-to-not-be-a-moron.md  # Development principles and rules
```

### Milestone Discipline

All stages are locked to the **current milestone** — the lowest-numbered milestone in `work-items.md` that still has `todo` items. No stage skips ahead. Finish what's started first.

## Typical Workflow

### Starting a new project
```
/init-design            → answer questions, scaffold pipeline docs
./autopilot.sh          → run the full pipeline to build v0.1
```

### Iterating
```
/followup-design        → plan the next milestone
./autopilot.sh          → build it
```

### Specializing the pipeline
```
/skill-review           → after init-design, tailor stage skills to your project
```

### Quick development loop
```
./autopilot.sh -s 4-6   → develop, optimize, test (skip planning stages)
./autopilot.sh -s 4 -n 3  → implement 3 rounds of work items
```

### Shipping
```
./autopilot.sh -s 7     → run the ship stage (only ships if everything passes)
/ship                   → manual git workflow (branch, PR, merge)
```

## File Structure

```
.claude/commands/        # Claude Code skills (slash commands)
  init-design.md         # Project bootstrap
  followup-design.md     # Iteration planning
  skill-review.md        # Pipeline specialization
  stage-1-status.md      # → stage-7-ship.md (pipeline stages)
  ship.md                # Git shipping workflow
  mcp-tool-maker.md      # MCP tool creation

autopilot.sh             # Pipeline runner (bash)
autopilot.ps1            # Pipeline runner (powershell)

CLAUDE.md                # Project overview (populated by /init-design)
docs/                    # Design and architecture docs
pipeline/                # Pipeline state (status, work items, ledgers, logs)
```

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI installed and authenticated
- bash (for `autopilot.sh`) or PowerShell (for `autopilot.ps1`)
