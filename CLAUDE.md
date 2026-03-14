# Project

> This file is a placeholder. Run `/init-design` to populate it with your project's details.

## Overview
<!-- Project name, one-liner, what it does -->

## Tech Stack
<!-- Language, framework, key dependencies -->

## Development
<!-- How to install, build, run, test -->

## Project Structure
<!-- Directory layout and key files -->

## MANDATORY READING
**Read `docs/how-to-not-be-a-moron.md` before making ANY changes.**

## Pipeline
The project uses a 7-stage autopilot pipeline for development.

Run with: `./autopilot.sh` or `./autopilot.ps1`
- `-s <stage>` — run only stage N (1-7), or `-s 2-5` for a range
- `-n <count>` — loop the pipeline N times
- `-prompt "..."` — inject user direction passed to each stage

### Stages
1. **Status** — assess project health
2. **Design** — plan work items (max 5 per milestone)
3. **Architecture** — break designs into technical tasks
4. **Develop** — implement and test
5. **Optimize** — cut bloat, simplify
6. **Test** — verify everything works, fix what doesn't
7. **Ship** — final quality gate, version bump, release

### Data Flow
```
  Status ──writes──▸ pipeline/status.md
                          │
              ┌───reads───┤
              ▼           ▼
          Design    Architecture
              │           │
              └──write──▸ pipeline/work-items.md
                              │
                    ┌─reads───┘
                    ▼
                 Develop ◂──reads── optimize ledger
                    │       ◂──reads── test ledger
                    ▼
                Optimize ──writes──▸ pipeline/ledgers/stage-5-optimize.md
                    ▼
                  Test   ──writes──▸ pipeline/ledgers/stage-6-test.md
                    ▼
                  Ship   ──reads all shared docs──▸ build artifacts
```

### Shared Documents
| Document | Owner | Readers |
|----------|-------|---------|
| `pipeline/status.md` | Status | Design, Architecture |
| `pipeline/work-items.md` | Design + Architecture (add items) | Develop (implements, updates status) |
| `pipeline/ledgers/stage-5-optimize.md` | Optimize | Develop (avoids conflicts) |
| `pipeline/ledgers/stage-6-test.md` | Test | Develop (avoids re-introducing bugs) |
| `docs/product-design.md` | Design | Architecture, Test |
| `docs/architecture.md` | Architecture | Develop, Optimize, Test |

### Milestone Discipline
**All stages are locked to the current milestone.** The current milestone is the lowest-numbered milestone in `pipeline/work-items.md` that still has `todo` items.

- **Status** determines the current milestone and reports completion %
- **Design/Architecture** may ONLY add/refine items in the current milestone
- **Develop** may ONLY implement items from the current milestone
- **Ship** may ONLY ship when the current milestone is 100% done

No stage may skip ahead to future milestones. Finish what's started first.

### Stage Independence
- **Optimize** and **Test** are independent — they scan the whole codebase, not just work-items
- **Develop** cross-references optimize + test ledgers before implementing to avoid duplicate work
- **Ship** reads everything to verify readiness
