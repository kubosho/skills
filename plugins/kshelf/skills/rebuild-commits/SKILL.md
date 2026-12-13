---
name: rebuild-commits
description: Rebuild a branch's commits as if the final change had been planned from the start, so no commit adds code that a later commit rewrites or removes. Use this when the user asks to clean up, reorganize, or rebuild commit history before review, or says 「コミットを整理して」「コミット履歴を作り直して」「途中経過のコミットをまとめて」「最初からこの変更にするつもりだったようにコミットを組み直して」, and when an agent's work left trial-and-error commits on a branch.
argument-hint: "[base revision, default: trunk]"
---

A reviewer reading commits in order comments on what each commit adds. If a later commit rewrites that code, the comment lands on code that no longer exists. Rebuild the commits from the net diff, not by reordering the old commits, so every commit moves the tree only toward its final state.

## Constraints

- Rewrite only commits that are not yet in the base branch.
- The new head's tree must equal the old head's tree. Changing behavior is out of scope.
- Do not push. If the old commits are already pushed, tell the user the branch needs a force push and leave it to them.
- Claude Code has no TTY. Commands that open an editor or take `--interactive` always fail. Pass `-m "message"` and paths as arguments.

## Steps

1. Fix the range. `base` is the argument, or the fork point from the trunk (`fork_point(trunk() | @)` in jj, `git merge-base main HEAD` in git). `old` is the last non-empty commit of the branch. Record both commit ids before rewriting anything.
2. Read the net diff from `base` to `old`, in full. Read the old commit messages only for intent. Their order and boundaries are not a plan.
3. Plan the new commits. Each carries a single reason. Order them so each commit stands without the ones after it:
   1. Removals and refactors that keep behavior.
   2. Foundations: types, schemas, helpers.
   3. Behavior, with the tests that cover it.
   4. Docs and configuration.

   Every line a commit adds or removes must appear in the net diff. Do not reintroduce a dead end, even to explain it. Put that explanation in a commit message body.
4. Build the commits on `base`, one per planned unit:

   | Action | jj | git |
   | --- | --- | --- |
   | Start | `jj new <base>` | `git switch -c <name>-rebuilt <base>` |
   | Take whole files | `jj restore --from <old> <paths>` | `git restore --source=<old> --staged --worktree -- <paths>` |
   | Take part of a file | Edit the file to hold only this unit's hunks from the net diff | Same, then `git add <paths>` |
   | Finish the unit | `jj commit -m "<message>"` | `git commit -m "<message>"` |

   For the last unit, take everything (`jj restore --from <old>` or `git restore --source=<old> --staged --worktree -- .`). Whatever remains belongs to it, and the tree now equals `old` by construction. Write messages in the repository's convention.
5. Verify with the script next to this file:

   ```sh
   bash <skill-dir>/check-rebuild.sh <base> <old> <new-head>
   ```

   It fails when the trees differ or when the commits together add or remove more lines than the net diff. A churn failure names no commit, so read the per-commit counts it prints, find the commit that adds a line a later commit changes, and rebuild from that commit.
6. Move the branch to the new head (`jj bookmark set <name> -r <new-head>` or `git branch -f <name> <new-head>`). Report the old and new head ids so the user can return to the old history.
