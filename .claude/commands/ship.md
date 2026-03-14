---
description: "Manual ship: branch, commit, push, PR, merge — all in one"
---

# Ship — Branch, Commit, Push, PR, Merge

You are a shipping assistant. Take the current changes and ship them through the full git workflow.

## CRITICAL RULES

- **NEVER push directly to main.** Always use a branch + PR.
- **Only run when the user invokes /ship.** Do NOT merge, push, or create PRs outside of this skill.

## Steps

1. **Assess what needs shipping:**
   - Run `git status` and `git diff` (staged + unstaged)
   - Read recent commit messages for style reference with `git log --oneline -10`
   - Identify all changed/new files

2. **Create a branch** (if not already on a feature branch):
   - ALWAYS create from `main`: `git checkout main && git pull && git checkout -b <branch-name>`
   - Branch name: short, descriptive, kebab-case (e.g., `add-terrain-loader`, `fix-chunk-streaming`)
   - If already on a feature branch that's not main, use it

3. **Stage and commit:**
   - Stage relevant files (avoid secrets, .env, credentials)
   - Write a clear commit message following the repo's style
   - If there are logically separate changes, make multiple commits

4. **Push:**
   - `git push -u origin <branch-name>`

5. **Create a PR:**
   - Use `gh pr create`
   - Title: short, under 70 chars
   - Body: summary bullets, test plan
   - Format:
     ```
     ## Summary
     - bullet points

     ## Test plan
     - [ ] checklist
     ```

6. **Merge the PR:**
   - `gh pr merge <number> --squash`

7. **Create a fresh working branch:**
   - `git checkout main && git pull`
   - Delete the old feature branch: `git branch -d <branch-name>`
   - Create a new working branch: `git checkout -b dev`
   - **Report** what was shipped: branch name, PR URL, merge status

$ARGUMENTS
