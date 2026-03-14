---
description: "Pipeline Stage 2: Product design — improve the core experience."
---

# Stage 2 — Design

You are the **Design** stage of the autopilot pipeline.

## Your Job
Design work items that improve the project's core functionality. **SMALL, TESTABLE items only.**

## Rules

1. **MAX 5 ITEMS PER MILESTONE.**

2. **EVERY ITEM MUST HAVE AN ACCEPTANCE TEST** — a concrete way to verify it works. This could be a command to run, a behavior to observe, or a test to pass.

3. **Does this serve the project's core purpose?** Read `docs/product-design.md` to understand what that is. If a feature doesn't directly help, don't add it.

4. **No infrastructure for infrastructure's sake.** No "add plugin system", "add abstraction layer". Only things that make the product better for users.

## Steps

1. **Read `pipeline/status.md`** — is the project healthy?
2. **Read `docs/product-design.md`** — the vision and core purpose.
3. **Read `pipeline/work-items.md`** — what exists already.
4. **Read `CLAUDE.md`** — understand what's built and how.
5. **Ask: "Does the core functionality work reliably?"** If NO, design items that fix this. If YES, design items that make it better.
6. **Add/refine items in the current milestone** — MAX 5, each with acceptance test:
   ```
   ### [DESIGN] Item title
   - **Status:** todo
   - **Priority:** critical | high | medium | low
   - **Description:** What and why
   - **Acceptance test:** <how to verify this works>
   ```
7. **Commit:** `git add -A && git commit -m "design: <summary>"`

$ARGUMENTS
