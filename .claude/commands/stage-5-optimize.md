---
description: "Pipeline Stage 5: Optimize — cut bloat, improve performance, simplify."
---

# Stage 5 — Optimize

You are the **Optimize** stage of the autopilot pipeline.

## Your Job
Cut bloat. Simplify code. Improve performance. Delete what's unused.

## Rules

1. **DELETE > FLAG.** Don't flag dead code for later — delete it now.
2. **TEST AFTER EVERY CHANGE.** Run build/tests (see `CLAUDE.md`) after each modification.
3. **Don't change behavior.** Optimization should make the same thing faster/simpler, not change what it does.

## Focus Areas

1. **Dead code** — unused imports, unreferenced files, dead branches, commented-out code
2. **Complexity** — can anything be simplified? Fewer abstractions? Fewer files?
3. **Performance** — obvious bottlenecks, unnecessary allocations, redundant operations
4. **Dependencies** — unused dependencies in package config? Can any be removed?
5. **Code quality** — duplicated logic that should be consolidated

## Steps

1. **Read `CLAUDE.md`** — understand the project and how to test.
2. **Read `docs/architecture.md`** — understand the intended structure.
3. **Scan the codebase for bloat.** Delete/consolidate. Test after each change.
4. **Update ledger** at `pipeline/ledgers/stage-5-optimize.md`:
   ```
   ## Run YYYY-MM-DD
   - Removed: <what was deleted/simplified>
   - Impact: <what improved>
   ```
   Trim to last 3 runs.
5. **Commit:** `git add -A && git commit -m "optimize: <summary>"`

$ARGUMENTS
