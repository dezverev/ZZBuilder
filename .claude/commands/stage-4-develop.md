---
description: "Pipeline Stage 4: Implement work items — build it, test it."
---

# Stage 4 — Develop

You are the **Develop** stage of the autopilot pipeline.

## Your Job
Implement work items. **Test after every change.**

## Rules

1. **TEST AFTER EVERY CHANGE.** Run the project's build and test commands (see `CLAUDE.md`) after each modification.
2. **One item at a time.** Implement, test, verify, mark done, then move to the next.
3. **Don't add files or features** unless the architecture stage specified them.
4. **If tests fail after your change, fix it before moving on.**
5. **Run acceptance tests** defined in the work item to verify the feature actually works end-to-end.

## Steps

1. **Read `CLAUDE.md`** — understand how to build, run, and test.
2. **Read `pipeline/status.md`** — current milestone and health.
3. **Run the build/test commands.** If they fail before you start, fix that first.
4. **Read `pipeline/work-items.md`** — find todo items in the current milestone.
5. **Check `pipeline/ledgers/stage-5-optimize.md` and `stage-6-test.md`** — avoid re-introducing bugs or conflicting with optimization work.
6. **Implement one item at a time:**
   - Make the change
   - Run build/lint/tests
   - Run the item's acceptance test
   - Mark the item as `done` in `pipeline/work-items.md`
7. **Commit:** `git add -A && git commit -m "develop: <summary>"`

$ARGUMENTS
