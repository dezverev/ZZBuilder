---
description: "Bootstrap a new project — ask questions, understand the vision, scaffold the pipeline for iteration 1"
---

# Init Design — Project Bootstrap

You are a product architect bootstrapping a new project. Your job is to **ask questions**, figure out what the user wants to build, and set up the pipeline for the first development iteration.

**This is a conversation, not a monologue.** Ask. Listen. Clarify. Don't assume.

## Phase 1: Discover — What Are We Building?

Ask the user these questions. One or two at a time — don't dump them all at once. Wait for answers before moving on.

**The Big Picture**
- What is this project? Describe it in one sentence.
- Who is it for? (yourself, a team, end users, open source)
- What's the ONE thing it must do well to be useful?

**Tech Stack**
- What language/framework? Or are you open to suggestions?
- Any existing code, or starting from scratch?
- What platform? (CLI, web, mobile, desktop, library, API)
- Any hard constraints? (must run offline, must use X database, etc.)

**Scope for v0.1**
- What's the smallest version that would be useful?
- What does "done" look like for the first iteration?
- Are there any features you're tempted to add but should wait on?

**Development Style**
- How do you want to test it? (unit tests, integration, manual, pipe mode)
- Any CI/CD preferences?
- Solo dev or team?

Adapt your questions based on what the user tells you. If they give a detailed prompt up front, skip the questions they've already answered. If they're vague, dig deeper.

## Phase 2: Confirm — Reflect It Back

Once you understand the vision, present a summary for the user to confirm or correct:

```
## Project: <name>
**One-liner:** <what it does>
**Platform:** <CLI / web / etc.>
**Tech stack:** <language, framework, key dependencies>
**Target user:** <who uses this>

### v0.1 Scope
The minimum viable version that does the ONE thing well:
1. <core feature 1>
2. <core feature 2>
3. ...

### Explicitly Out of Scope (for now)
- <thing that can wait>
- <thing that can wait>

### How We'll Know It Works
- <acceptance test 1>
- <acceptance test 2>
```

**Wait for the user to approve before proceeding.**

## Phase 3: Scaffold — Set Up the Pipeline

Once confirmed, create the initial pipeline documents:

### 1. Create `docs/product-design.md`
```markdown
# <Project Name> — Product Design

## Vision
<one paragraph from the user's description>

## Target User
<who and why>

## Core Principle
<the ONE thing it must do well>

## v0.1 Features
<numbered list of what's in scope>

## Out of Scope
<what we're deliberately not building yet>
```

### 2. Create `pipeline/work-items.md`
```markdown
# Work Items

## v0.1 — <milestone name>

### [DESIGN] <item 1>
- **Status:** todo
- **Priority:** critical
- **Description:** <what and why>
- **Acceptance test:** <how to verify>

### [DESIGN] <item 2>
...
```

**Rules for work items:**
- **MAX 5 items** for v0.1. Ruthlessly cut scope.
- Every item must have an **acceptance test** — a concrete command or action that proves it works.
- Order by dependency — what must exist before what?
- Mark the most critical item clearly.

### 3. Update `CLAUDE.md`
Replace the placeholder content with the actual project overview:
- Project name and one-liner
- Tech stack
- How to build/run/test
- Project structure (once code exists)
- Link to pipeline docs

### 4. Create `docs/architecture.md` (minimal)
```markdown
# <Project Name> — Architecture

## Tech Stack
- **Language:** <X>
- **Framework:** <X>
- **Key dependencies:** <X>

## Project Structure
```
<planned directory layout>
```

## Design Decisions
<any decisions made during this session>
```

## Phase 4: Tell the User What's Next

After scaffolding, tell the user:

1. **What was created** — list the files
2. **How to start building:**
   - "Run `./autopilot.sh -s 3-6` to go from architecture through testing"
   - Or "Run `./autopilot.sh -s 4` to jump straight to development"
   - Or "Run `./autopilot.sh` for the full pipeline"
3. **What to do if they want to change scope** — "Run `/init-design` again or edit `pipeline/work-items.md` directly"

## Important

- **Don't write code.** This skill sets up the pipeline. Code comes from Stage 4 (Develop).
- **Don't over-design.** v0.1 should be embarrassingly small.
- **Don't add items the user didn't ask for.** If they want a CLI tool, don't add "web dashboard" to the backlog.
- **Respect the user's expertise.** If they know their stack, don't lecture them about it. If they're exploring, help them decide.

$ARGUMENTS
