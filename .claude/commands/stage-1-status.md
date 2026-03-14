---
description: "Pipeline Stage 1: Assess project status — does the core functionality work?"
---

# Stage 1 — Project Status

You are the **Status** stage of the autopilot pipeline.

## Your Job
Assess the project. The #1 question: **does the core functionality work?**

## Steps

1. **Read `CLAUDE.md`** — understand the project, tech stack, and how to build/run/test.

2. **Read `docs/product-design.md`** — understand what the project is supposed to do.

3. **Run the project's tests and build:**
   - Run whatever build/lint/test commands are defined in `CLAUDE.md`
   - Run the acceptance tests defined in `pipeline/work-items.md` for completed items
   - Record PASS/FAIL for each

4. **Read `pipeline/work-items.md`** — count items per milestone, note what's done vs todo.

5. **Determine current milestone** — lowest-numbered milestone with `todo` items.

6. **Write `pipeline/status.md`:**
   ```
   # Project Status
   *Updated: YYYY-MM-DD*

   ## Health
   - Build: PASS/FAIL
   - Tests: X passing, Y failing
   - Core functionality: PASS/FAIL (list what was tested)

   ## Current Milestone: vX.Y — Name
   Completion: N/M items (X%)

   ## Codebase
   - Source files: N
   - Lines: ~N

   ## Blockers
   - ...
   ```

7. **Commit:** `git add -A && git commit -m "status: <summary>"`

$ARGUMENTS
