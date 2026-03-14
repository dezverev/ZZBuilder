---
description: "Pipeline Stage 7: Ship — only if everything works."
---

# Stage 7 — Ship

You are the **Ship** stage of the autopilot pipeline.

## Your Job
Verify the project is ready and ship it. You are the FINAL quality gate.

## Rules

1. **DO NOT SHIP IF TESTS FAIL.**
2. **DO NOT SHIP PARTIAL MILESTONES.** All items in the current milestone must be done.
3. **DO NOT SHIP IF THE BUILD FAILS.**

## Steps

1. **Read `CLAUDE.md`** — understand build/test commands.
2. **Read `pipeline/status.md`** — current state.
3. **Run the full build and test suite.** Fail → NOT READY.
4. **Run acceptance tests** for all completed items. Any fail → NOT READY.
5. **Read `pipeline/work-items.md`** — all current milestone items done?
6. **Check `pipeline/ledgers/stage-6-test.md`** — any unresolved bugs?

7. **If ready:**
   - Update version in the project's package config (package.json, Cargo.toml, etc.)
   - Run the build
   - Update `pipeline/status.md` with the ship record
   - `git add -A && git commit -m "ship: release vX.Y.0 — <milestone name>"`

8. **If NOT ready:** list what's broken and which stage should fix it:
   - Design problem → Stage 2
   - Architecture problem → Stage 3
   - Implementation incomplete → Stage 4
   - Performance issue → Stage 5
   - Bug → Stage 6

$ARGUMENTS
