---
name: github-issues
description: Create, update, and triage GitHub Issues directly using clean plain titles (no [FEATURE]/[BUG] prefixes), native GitHub issue types, and repo labels. Use when creating GitHub issues or adding new feature/bug/task tickets.
---

# GitHub Issues Workflow

Repeatable workflow for creating and managing GitHub Issues directly (no local `.issues/` folder needed).

## Conventions

- **Plain titles only**: Never put bracket prefixes like `[FEATURE]`, `[BUG]`, or `[TASK]` in issue titles.
- **Use native controls**: Represent the kind of work with GitHub's native **Issue Type** (`Feature`, `Bug`, `Task`) and **Labels** (`enhancement`, `bug`, `frontend`, `backend`, `ux`, `security`, etc.).
- **No duplicates**: Always list or search existing GitHub issues before creating new ones.
- **Track issues in GitHub**: Do not create or maintain a local `.issues/` directory unless a repo explicitly requires one.

## Creating Issues on GitHub

1. **Resolve the repository**: Run `git remote -v` to confirm `<owner>/<repo>`.
2. **Inspect existing state**:
   - Check existing issues (`tools.github.list_issues` or `gh issue list -R <owner>/<repo> --state all --limit 100`) to avoid duplicates.
   - Check supported issue types (`tools.github.list_issue_types`) — typically `Feature`, `Bug`, `Task`.
   - Check existing labels (`gh label list -R <owner>/<repo>`).
3. **Create any missing labels**:
   - For any label needed that does not yet exist on the repo, create it first with a sensible color and description:
     ```bash
     gh label create <name> -R <owner>/<repo> --color <hex> --description "<desc>" --force
     ```
4. **Format each GitHub issue payload**:
   - `title`: Plain descriptive title with no `[FEATURE]` / `[BUG]` / `[TASK]` prefix.
   - `type`: Native GitHub issue type (`Feature`, `Bug`, or `Task`). Omit `type` only if the repo does not support issue types.
   - `labels`: Relevant repo labels.
   - `body`: Clean structured markdown (for features: `Summary`, `Motivation`, `Goals`, `Non-Goals`, `Technical Approach`, `User Stories`, `Acceptance Criteria`, `Testing Plan`, `Open Questions`). Cross-link related issues with `#N`.
5. **Create the issue**:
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
6. **Verify**:
   - Run `gh issue list -R <owner>/<repo> --limit 20` and confirm titles, issue types, and labels look right.
