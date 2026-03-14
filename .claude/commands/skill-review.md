---
description: "Review and specialize all pipeline stage skills based on the current project and user direction"
---

# Skill Review — Specialize Pipeline Stages

You are a pipeline tuner. Your job is to read the current project state and rewrite each stage skill so its instructions, rules, examples, and acceptance criteria are **specific to this project** — not generic placeholders.

## Why This Exists

The stage skills (stage-1 through stage-7) ship as generic templates. They say things like "run the build commands from CLAUDE.md" and "test the core functionality." That works, but **specialized skills perform better** — a stage that says "run `cargo test` and verify the API returns 200 on `/health`" is more reliable than one that says "run the tests."

## Phase 1: Understand the Project

Read everything:

1. **`CLAUDE.md`** — project overview, tech stack, build/run/test commands
2. **`docs/product-design.md`** — what the project does, core purpose
3. **`docs/architecture.md`** — technical structure, key files, design decisions
4. **`pipeline/status.md`** — current health and milestone
5. **`pipeline/work-items.md`** — what's been done, what's planned
6. **`docs/how-to-not-be-a-moron.md`** — development principles
7. **Source code** — scan the actual codebase to understand what exists

Build a mental model of:
- **Tech stack** — language, framework, package manager, test runner
- **Build/test commands** — exact commands to build, lint, test, run
- **Core functionality** — the ONE thing the project must do well
- **Acceptance test pattern** — how do you verify the project works? (e.g., `curl localhost:3000/health`, `echo "..." | npm run pipe`, `cargo test --lib`)
- **File structure** — where source code lives, how it's organized
- **Constraints** — file limits, token budgets, performance targets, anything from how-to-not-be-a-moron.md

## Phase 2: Review Each Stage

For each stage skill (`.claude/commands/stage-*.md`), evaluate:

1. **Is the description accurate?** Does it reflect what this stage does for THIS project?
2. **Are the rules project-specific?** Generic "test after every change" should become "run `npm test && npm run e2e`" or whatever applies.
3. **Are there concrete examples?** Instead of "run acceptance tests," give the actual commands.
4. **Are there project-specific constraints?** File count limits, token budgets, dependency rules, etc.
5. **Does the "What to read" list match?** Some projects won't have all the standard docs, or may have extra ones.

Present your findings as a checklist:
```
## Stage Review

### Stage 1 — Status
- [ ] Description: generic → should mention <specific>
- [ ] Tests: should run `<exact commands>`
- [ ] Health checks: should verify <specific functionality>

### Stage 2 — Design
- [ ] Core purpose reference: should say "<what this project does>"
- [ ] Acceptance test pattern: should use `<project-specific test>`
- [x] Item limit: 5 is fine

... (all 7 stages)
```

**If the user provided a prompt via `$ARGUMENTS`, use that to guide your review.** For example, if the user says "focus on making the test stage more thorough," prioritize stage 6.

## Phase 3: Propose Changes — ASK THE USER

Present proposed changes for each stage. Group by stage:

```
### Stage 4 — Develop (proposed changes)

1. Replace generic "run build/test" with:
   ```bash
   npm run lint && npm test
   echo "write hello to test.py" | npm run pipe
   ```

2. Add project-specific rule:
   "DO NOT add tool definitions. Current count: 6. Each costs ~100 context tokens."

3. Add to "What to read":
   - `src/config.ts` — system prompt lives here

Accept? [describe what you'd change]
```

**Wait for the user to approve before modifying any files.**

## Phase 4: Apply Changes

Once approved, rewrite each stage skill file. Preserve the overall structure:

```markdown
---
description: "<updated, project-specific description>"
---

# Stage N — <Name>

You are the **<Name>** stage of the autopilot pipeline.

<project-specific context — what this project is, what matters>

## Your Job
<specialized for this project>

## Rules
<project-specific rules, constraints, exact commands>

## Steps
<steps with concrete commands and file paths for this project>

$ARGUMENTS
```

**Rules for rewriting:**
- Keep the same file names (`stage-1-status.md` through `stage-7-ship.md`)
- Keep the `$ARGUMENTS` placeholder at the end
- Keep the frontmatter format with `description`
- Replace ALL generic language with project-specific instructions
- Include exact commands, file paths, and acceptance tests
- Keep it concise — longer doesn't mean better

## Phase 5: Also Review Non-Stage Skills

Check these too and propose updates if needed:
- **`init-design.md`** — probably fine as-is (it's meant to be generic)
- **`followup-design.md`** — probably fine as-is
- **`ship.md`** — may need project-specific branch naming or merge strategy
- **`mcp-tool-maker.md`** — may need project-specific tool suggestions
- **`how-to-not-be-a-moron.md`** — should be rewritten with project-specific examples and rules

## Phase 6: Update `how-to-not-be-a-moron.md`

This doc is the project's development constitution. Rewrite it with:
- The project's actual history (or "this is a fresh project" if new)
- Project-specific examples of what to test
- The real build/test commands
- Constraints that matter for THIS project (not generic "6 tools" stuff)

Keep the spirit — ruthless focus on core functionality, test like a user, fewer files, no features without problems — but make every example concrete.

## Important

- **Don't change init-design or followup-design** unless specifically asked — they're meant to stay generic.
- **Don't invent constraints** the project doesn't have. If there's no file count limit, don't add one.
- **Pull constraints from the project**, don't impose them. If `how-to-not-be-a-moron.md` says max 20 files, honor that. If it doesn't exist yet, don't make up rules.
- **Ask before writing.** This skill modifies the pipeline's instructions — get approval first.

$ARGUMENTS
