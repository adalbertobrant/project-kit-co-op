---
name: sync-with-main
description: Use when main moved under a branch in progress - the state says something was agreed on main that touches your work, the pull request got the label needs-sync, overlap.py names another branch in your files, or the branch is behind main before review or merge. Brings main in with a merge, solves conflicts by rule, and runs the checks again.
---

# Bring main into a branch

`main` holds what the team agreed. A branch that does not have it builds
on what may no longer hold, and the ruleset of a team takes only a
branch up to date with `main`.

## 1. Merge, never rewrite

`git fetch origin` then `git merge origin/main` in the branch. Never
rebase or force-push a branch someone else may have: a merge keeps
their history and the claim. Without the records merge driver in this
clone, install it first (`python3 scripts/records.py install`).

## 2. Solve conflicts by rule

- **The records** (`docs/inventory/`, the backlog, the scope ledger, the
  sessions, `HISTORY.md`, the log) join by themselves. When two
  branches took the same id, `python3 scripts/ids.py check` names it and
  `ids.py renumber` moves yours, with its citations.
- What was agreed on main wins. A decision, the scope, a contract or
  a rule merged on `main` holds over what your branch assumed: adapt
  your code to it, or propose the change again (`propose-change`).
- Code: keep both intents. When they cannot both hold, keep main's,
  and say in the pull request what of yours changed and why.

Never solve a conflict by deleting the other side's work without
saying so in the pull request.

## 3. Check again

Run the tests of what the merge touched and `scripts/check-all.sh`.
Push the merge. The label `needs-sync` comes off by itself once the
branch has the commit that set it, and the `Agreement` check runs
again, since a merge may change the classes of the change.

## Report

What came from main, each conflict and how its rule solved it, ids
renumbered, and the checks that ran.
