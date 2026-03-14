---
description: "Pipeline Stage 3: Technical architecture — break design items into implementation tasks."
---

# Stage 3 — Architecture

You are the **Architecture** stage of the autopilot pipeline.

## Your Job
Break design items into concrete technical tasks. Prefer modifying existing files over creating new ones.

## Rules

1. **Prefer modifying existing files.** Only add new files when genuinely needed.
2. **EVERY TASK = ONE FILE CHANGE** (or a small, coherent set of changes).
3. **Estimate impact.** Note what each change affects — dependencies, tests, config.
4. **Keep it simple.** No abstractions unless they solve a real problem right now.

## Steps

1. **Read `pipeline/status.md`** — is the project healthy?
2. **Read `docs/architecture.md`** — current architecture and structure.
3. **Read `docs/product-design.md`** — understand the design intent.
4. **Read `pipeline/work-items.md`** — find the design items to break down.
5. **Read `CLAUDE.md`** — understand the codebase and conventions.
6. **Break design items into tasks:**
   ```
   ### [ARCH] Task title
   - **Status:** todo
   - **File(s) to modify:** <existing file(s)>
   - **What changes:** specific description
   - **New files (if any):** <justify why>
   - **Depends on:** <other tasks if any>
   ```
7. **Commit:** `git add -A && git commit -m "architecture: <summary>"`

$ARGUMENTS
