---
name: close-task-set
description: Use at the end of every set of tasks (a pull request, a phase or a thread of work), before the last commit and the final report. Reviews the change, updates the inventory, backlog, dashboard, project log and HISTORY.md, runs the checks, then reports to the owner.
---

# Close a set of tasks

Keep the four records current before the last commit. All are kept for the
whole life of the project.

1. **Review your own change** with `open-code-review`, on the whole
   change against the main branch, once it is committed, when
   `python3 scripts/review.py classify` says it needs a local review
   (with the automatic review on, a small change that touches nothing
   sensitive goes without it, unless the owner asks). Fix every
   critical and high finding and every medium one whose fix is safe, or
   move it to the backlog with its reason (`defer-work`), and record the
   review (`scripts/review.py record`); a hook refuses `gh pr create`
   until then. Review its security with `security-review`, which
   prevails on security. A shortcut you took has its `shortcut:` comment
   with a trigger (`ponytail-debt`).
2. Inventory: set the status of every row you touched
   (`docs/inventory/*.tsv`). Done means `status` Done and `review` `-`
   (`python3 scripts/kit.py done ID ...`), and only after
   `validate-against-reference`. Leave the phase in
   `phase`.
3. Phases: update `docs/dashboard/phases.tsv` if a phase started
   (`in-progress`, `started` = today) or ended (use `close-phase`).
4. Backlog: every unfinished piece has a row (`defer-work`); rows you
   finished are `done` with `closed_by`, and their `TODO(B-nnn)` comments
   are gone. A problem you noticed outside the task has a row, not a fix.
5. Lessons: if the owner had to correct something, or a mistake
   repeated, it has a row and a guard (`capture-lesson`).
6. Second Brain: the notes of the subjects you touched still say the
   truth, and what this work taught is written (`update-brain`).
7. Dashboard: the CI records it after the merge. If
   `python3 scripts/dashboard.py --check` stops because the scope
   changed, record the change with the `--scope` command it names. If the
   owner has a hosted page (see `docs/dashboard/README.md`), write it with
   `--artifact _site/dashboard.html` and republish it **at the same
   address**; never create a second page.
8. Project log: the description of the pull request is its entry: what
   was done, what changed, each decision with its reason, what followed
   and the consequences, and what was left undone and where it went.
   Decisions also go through `record-decision`. If the owner keeps a
   translated copy of the log elsewhere, update it too.
9. HISTORY: the title of the pull request is its line, plain words for
   a visitor. On GitHub the merge copies both to main, and
   `scripts/history.py` to the records. On GitLab and Gitea, write
   them as fragments too: the entry in a new file of `docs/log/`
   (its README says the name) and the line in `changes/`.
10. Checks: run `scripts/check-all.sh` once, after the records: it
    also checks that they were updated. Report failures as they are; never
    loosen a test to pass.
11. Pull request: its description starts with `Requested-by: LOGIN`
    (who asked; `scripts/team.py who` names you) and `Agent: NAME`, then
    follows `.github/pull_request_template.md`, which `gh pr create
    --body` does not read. Before opening it, run the CI's check of
    it: `python3 scripts/check-pr.py --branch NAME --base origin/main
    --head HEAD --body-file FILE`. Once it is open, read the comment
    of `.github/workflows/review.yml` and record it for the dashboard
    (`python3 scripts/review.py record --ci <PR>`). Fix what is critical,
    high or medium, or answer in the pull request why a finding is wrong;
    a low one not taken that is worth keeping goes to `defer-work`.
12. **Main moved?** Bring it in with `sync-with-main` and push.
13. **Report** with `report-to-owner`, with the verdict of both reviews
    and, in a team, the next item `status.py` gives you (`claim-work`).

The prose of steps 6, 8 and 9, the commit messages and the pull request
description pass `scripts/check-prose.py` (`fix-prose`) before they are committed or sent.
