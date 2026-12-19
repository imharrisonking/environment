---
name: start-work
description: End-to-end workflow for starting, implementing, reviewing, and cleaning up feature/fix work using git worktrees, upfront plan and open-question resolution, GitHub PR review, and post-merge worktree/branch cleanup and syncing. Use whenever Harrison says "let's start work", picks up a GitHub issue, starts a new feature or fix, or asks to clean up after a PR is merged.
---

# Start Work (Worktree & PR Workflow)

Standard lifecycle for taking a GitHub issue (or feature/fix) from kickoff through PR merge and cleanup.

## Phase 1: Understand, Resolve Open Questions, & Plan

Do **not** jump straight into writing code.

1. **Read the issue & repo context**:
   - Fetch the GitHub issue (`tools.github.issue_read` or `gh issue view <N>`) and check any linked/dependent issues.
   - Inspect the relevant files in the codebase so recommendations are grounded in actual code.
2. **Resolve open questions & confirm the plan**:
   - Surface every open question or non-trivial architectural choice concisely, with a clear recommendation for each.
   - Present a short, concrete implementation plan (files to touch, key behaviors, verification steps).
   - **Wait for Harrison's confirmation** on the open questions and plan before writing code.

## Phase 2: Create Worktree & Branch

1. **Ensure the default branch is fresh**:
   - From the main repository checkout, verify the working tree is clean and pull the latest `main` (`git pull --ff-only`).
2. **Create a dedicated git worktree & branch**:
   - Name the worktree and branch clearly (e.g. `feat/<issue-number>-<short-slug>` or `fix/<issue-number>-<short-slug>`).
   - Use `tools.opencode.worktree_create` (or `git worktree add -b <branch> <path> main`) to create the worktree on a new branch off `main`.
   - If `worktree_create` creates a default branch name, check out the intended feature branch inside the worktree (`git checkout -b <branch>`).
3. **Move the session into the worktree**:
   - Call `tools.opencode.session.move({ directory: "<worktree-path>" })` so subsequent commands and edits run inside the worktree. (Do not run destination-dependent tools in the same `execute` call.)

## Phase 3: Implement, Verify, & Open PR

1. **Implement incrementally**:
   - Follow the agreed plan and repo conventions.
   - Use Conventional Commits (`feat:`, `fix:`, `chore:`, `test:`, `docs:`).
2. **Verify thoroughly**:
   - Run relevant unit/integration tests, TypeScript type checks (`tsc --noEmit`), and production build checks.
   - Fix all issues before proceeding.
3. **Update documentation (`update-docs` skill)**:
   - Before opening the PR, load and run the `update-docs` skill (`~/.config/opencode/skills/update-docs/SKILL.md`) to review and update `README.md` (any relevant READMEs) and the repo's `docs/` folder so docs stay in sync with the changes.
4. **Push & open a Pull Request**:
   - Push the branch: `git push -u origin <branch>`.
   - Create the PR with `gh pr create`, referencing the issue (`Closes #<N>`), and include:
     - Summary of changes
     - Decisions made (including resolved open questions)
     - Verification / test results
5. **Verify PR checks / preview builds before handoff**:
   - After opening (or pushing to) the PR, watch and verify all CI and preview build checks (`gh pr checks <pr-number> --watch` or polling `gh pr checks`) until they finish.
   - If any check or preview build fails (e.g. Cloudflare Workers Builds, GitHub Actions), inspect the failure logs, fix the issue, push, and re-verify until checks are green **before** handing off to Harrison.
6. **Stop for review**:
   - Only once all checks/preview builds pass, share the PR link (and preview URL if available) and ask Harrison to review.
   - **Do not merge or clean up** until Harrison merges the PR or explicitly asks to clean up.

## Phase 4: Post-Merge Cleanup & Sync Other Worktrees

Once the PR is merged:

1. **Return to the primary repo directory**:
   - Move the session back to the main repo checkout (`tools.opencode.session.move({ directory: "<main-repo-path>" })`).
2. **Update `main`**:
   - Ensure you are on `main` (`git checkout main`) and pull the latest changes (`git pull --ff-only`).
   - Prune deleted remote branches (`git fetch --prune`).
3. **Clean up the merged worktree & branch**:
   - Remove the worktree (`tools.opencode.worktree_remove` or `git worktree remove <path>`). Never pass `force: true` without confirming there are no unmerged changes.
   - Delete the merged local branch (`git branch -d <branch>`).
4. **Sync other active worktrees and branches (best-effort, safe-only)**:
   - List remaining worktrees (`git worktree list`) and local branches (`git branch -vv`).
   - For each other worktree/branch where updating onto the new `main` clearly makes sense:
     - **Skip** if the worktree has uncommitted changes (dirty working tree).
     - **Skip** if the branch is unrelated, archived, or would produce merge/rebase conflicts.
     - **Fast-forward** if the branch is behind `main` with no unique commits (`git merge --ff-only main`).
     - If the branch has local commits on top of an older `main` and cleanly updates without conflicts, you may replay/fast-forward it only when it is unambiguous and conflict-free (abort immediately if any conflict arises).
   - Report clearly which worktrees/branches were updated and which were intentionally left untouched (and why).
