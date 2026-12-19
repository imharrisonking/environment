# Development Workflow

When Harrison asks to start work on an issue, feature, or fix (e.g. "let's start work"), load and follow the `start-work` skill (`~/.config/opencode/skills/start-work/SKILL.md`).

Key defaults:
- **Plan first**: Always inspect the issue and codebase, surface open questions, and agree on the plan before writing code.
- **Worktrees**: Do new feature/fix work in a dedicated git worktree on its own branch, and move the session into that worktree.
- **No `.issues/` directory**: Track issues directly in GitHub Issues (see the `github-issues` skill).
- **Keep docs in sync**: Before opening any PR, run the `update-docs` skill (`~/.config/opencode/skills/update-docs/SKILL.md`) to update relevant `README.md` files and `docs/`.
- **PR review gate**: Open a PR linked to the issue, verify all CI and preview build checks (`gh pr checks`) pass, and only then ask Harrison to review before merging or cleaning up.
- **Post-merge cleanup & sync**: After merge, return to `main`, pull latest, remove the merged worktree and branch, and fast-forward/update other clean, non-conflicting worktrees/branches where it clearly makes sense.
