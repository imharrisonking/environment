---
name: github-issues
description: Draft local issue specs in .issues/ and create, publish, or sync GitHub Issues using clean titles (no [FEATURE]/[BUG] prefixes), native GitHub issue types, and repo labels. Use when creating GitHub issues, promoting .issues/ drafts, or adding new feature/bug/task tickets.
---

# GitHub Issues Workflow

Repeatable workflow for creating GitHub Issues cleanly (directly or from local `.issues/` draft specs).

## Conventions

- **Plain titles only**: Never put bracket prefixes like `[FEATURE]`, `[BUG]`, or `[TASK]` in issue titles (in GitHub or in `.issues/`).
- **Use native controls**: Represent the kind of work with GitHub's native **Issue Type** (`Feature`, `Bug`, `Task`) and **Labels** (`enhancement`, `bug`, `frontend`, `backend`, `ux`, `security`, etc.).
- **No duplicates**: Always list or search existing GitHub issues before creating new ones.
- **Keep `.issues/` in sync** (when a repo uses `.issues/`): Track status and GitHub links in `.issues/index.md` and each `.issues/iss-NNN-*.md` file.

## Drafting a New Issue Locally (`.issues/` repos)

1. Create `.issues/iss-NNN-<short-slug>.md` following `.issues/TEMPLATE.md` (if present):
   - `# Short descriptive title` (no `[FEATURE]` / `[BUG]` prefix)
   - `Status: draft`
   - `Type: Feature` (or `Bug` / `Task`)
   - Structured sections: `Summary`, `Motivation`, `Goals`, `Non-Goals`, `Technical Approach`, `User Stories`, `Acceptance Criteria`, `Testing Plan`, `Open Questions`, `Labels`.
2. Add the ticket entry to `.issues/index.md` marked `draft`.

## Creating or Publishing Issues to GitHub

1. **Resolve the repository**: Run `git remote -v` to confirm `<owner>/<repo>`.
2. **Inspect existing state**:
   - Check existing issues (`tools.github.list_issues` or `gh issue list -R <owner>/<repo> --state all --limit 100`) to avoid duplicates and skip drafts already linked to a GitHub issue.
   - Check supported issue types (`tools.github.list_issue_types` or org/repo issue types) — typically `Feature`, `Bug`, `Task`.
   - Check existing labels (`gh label list -R <owner>/<repo>`).
3. **Create any missing labels**:
   - For any label needed that does not yet exist on the repo, create it first with a sensible color and description:
     ```bash
     gh label create <name> -R <owner>/<repo> --color <hex> --description "<desc>" --force
     ```
4. **Format each GitHub issue payload**:
   - `title`: Plain descriptive title with any legacy `[FEATURE]` / `[BUG]` / `[TASK]` prefix stripped.
   - `type`: Native GitHub issue type (`Feature`, `Bug`, or `Task`), matching the draft's `Type:` line (or inferred from context if creating directly). Omit `type` only if the repo does not support issue types.
   - `labels`: Repo labels (parsed from `## Labels` when publishing from `.issues/`).
   - `body`: Clean structured markdown (when publishing from `.issues/`, include `## Summary` through `## Open Questions`, omitting the H1 title, `Status:`/`Type:` header lines, and trailing `## Labels` section since GitHub renders those natively). Optionally append:
     ```markdown
     ---
     _Source draft: `.issues/<filename>.md`_
     ```
   - When creating a batch sequentially (`iss-001`, `iss-002`, …), enrich cross-references to sibling drafts with their GitHub issue numbers (e.g., `#3 / \`iss-003\``).
5. **Create the issues in order**:
   - Prefer `tools.github.issue_write` (`method: "create"`, passing `title`, `body`, `labels`, and `type` when enabled).
   - If the GitHub MCP token returns `403 Resource not accessible by personal access token`, fall back to `gh api` (which preserves native `type` support):
     ```bash
     gh api -X POST repos/<owner>/<repo>/issues --input - <<'JSON'
     {
       "title": "Short descriptive title",
       "body": "...",
       "labels": ["enhancement", "frontend"],
       "type": "Feature"
     }
     JSON
     ```
6. **Sync local `.issues/` files** (when applicable):
   - Update `Status: draft` in each published `.issues/iss-NNN-*.md` to `Status: open ([#N](https://github.com/<owner>/<repo>/issues/N))`.
   - Update `.issues/index.md` from `` `draft` `` to `` `open` ([#N](https://github.com/<owner>/<repo>/issues/N)) ``.
7. **Verify**:
   - Run `gh issue list -R <owner>/<repo> --limit 20` and confirm titles, issue types, and labels look right.
