---
name: update-docs
description: Audit and update README.md files and the repo's docs/ folder to reflect recent code, schema, route, script, and infrastructure changes. Triggered automatically before opening or finalizing any Pull Request (via the start-work skill), or whenever documentation needs syncing with the codebase.
---

# Update Docs (Pre-PR Documentation Check)

Ensure project documentation stays accurate and in sync with the code before opening or handing off a PR.

## When to Run

- Always run as part of `start-work` Phase 3 **before pushing and opening a PR** (and after significant follow-up commits on a PR).
- Run on demand whenever Harrison asks to refresh `README.md` or `docs/`.

## Workflow

1. **Inspect what changed on the branch**:
   - Run `git diff --stat main...HEAD` (or inspect recent commits) to list changed/added routes, APIs, DB schemas/migrations, env vars/bindings, CLI scripts, and dependencies.
2. **Locate all repo documentation**:
   - Check root `README.md`, any subdirectory `README.md` files touched by the change, and the repo's `docs/` directory (if present).
   - If the repo has no `docs/` folder yet and a PR introduces major architecture (auth, database schema, API surface, storage conventions), create concise, structured reference docs under `docs/` (e.g. `docs/architecture.md`) and link to them from `README.md`.
3. **Audit and update**:
   - **README.md**:
     - Architecture / how-it-works summary matches actual behavior
     - Setup & local dev instructions, scripts (`package.json`), and required env vars / secrets / bindings (`wrangler.jsonc`, `.env.example`) are accurate
     - Project structure tree reflects current filenames and directories (no stale renamed/deleted paths)
     - Roadmap / status checkboxes match completed issues
   - **`docs/` files**:
     - Update any architecture, schema, API, security, or workflow docs affected by the PR
     - Remove or fix broken links and stale references (e.g. deleted folders, old route names, superseded designs)
4. **Keep it concise & truthful**:
   - Document only what actually exists in the repo (never document unbuilt features as live).
   - Do not modify unrelated repositories automatically — if a sibling repo's docs also reference changed behavior, note it clearly for Harrison.
5. **Commit cleanly**:
   - Commit doc updates on the PR branch using a Conventional Commit (e.g. `docs: update README and docs/architecture.md for D1 analytics`).
