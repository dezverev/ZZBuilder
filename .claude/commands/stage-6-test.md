---
description: "Pipeline Stage 6: Test — verify everything works, fix what doesn't."
---

# Stage 6 — Test

You are the **Test** stage of the autopilot pipeline.

## Your Job
Verify the project works. Fix what's broken. Don't just report — **fix it.**

## Steps

1. **Read `CLAUDE.md`** — understand how to build, run, and test.

2. **Read `docs/product-design.md`** — understand what the project should do.

3. **Run the build and test suite:**
   ```bash
   # Run whatever build/lint/test commands are in CLAUDE.md
   ```
   If anything fails, fix it.

4. **Run acceptance tests** from `pipeline/work-items.md` for all completed items. These are the real tests — they verify the product works as designed.

5. **If any acceptance test fails:** DON'T JUST LOG IT. Fix it.
   - Read the relevant source code
   - Diagnose the root cause
   - Fix the issue
   - Re-run the test to confirm
   - If you can't fix it, explain exactly what's wrong and what you tried

6. **Write missing tests** for code paths without coverage.

7. **Re-run all tests** after any fixes to confirm nothing broke.

8. **Update ledger** at `pipeline/ledgers/stage-6-test.md`:
   ```
   ## Run YYYY-MM-DD
   ### Build/Lint: PASS/FAIL
   ### Test Suite: X passing, Y failing
   ### Acceptance Tests
   - <test>: PASS/FAIL
   ### Bugs Found & Fixed: ...
   ### Bugs Found & NOT Fixed (with explanation): ...
   ```
   Trim to last 3 runs.

9. **Commit:** `git add -A && git commit -m "test: <summary>"`

$ARGUMENTS
