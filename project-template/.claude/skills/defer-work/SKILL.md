---
name: defer-work
description: Use whenever something you were asked to do is not finished, is skipped, or moves to a later phase. Records it in docs/backlog/deferred.tsv and makes sure the owner is told which item moved to which phase.
---

# Record work left undone

Nothing is dropped silently. Each time a piece of the task is not done, or
is moved to a later phase:

1. Add its row to `docs/backlog/deferred.tsv` in the same change, with
   `python3 scripts/kit.py defer "ITEM" --reason "WHY" --to PHASE
   --rows F-001` (`--owner HANDLE` for the member who takes it). The
   item is what was not done, in one sentence; the reason is why,
   honestly (no time, blocked on X, needs a decision); the phase is the
   one it moves to, or `end-of-phase`. The command takes the next free
   `B-nnn` of the team, the date and the phase in progress, and keeps the
   row only when `scripts/check-backlog.py` accepts it.
2. Mark the code only with the row. A `TODO` left in the code cites
   it, `TODO(B-nnn)`; a bare `TODO` fails the check.
3. Update the inventory row if its status or phase changed. An item
   that moves whole goes back to the queue: its `owner` becomes `-`.
4. Tell the owner in the report, explicitly, in a line of its own:
   "Left undone: <item> (B-nnn), moved to phase <phase>, because <reason>."
   Do this for every row, even small ones. Never bury it in a summary.

When you later finish a backlog row, set `status` to `done` and
`closed_by` to the commit or pull request, and remove every
`TODO(B-nnn)` of that row in the same change: a note about finished work
sends the next agent after it. A row is `dropped` only by a
decision of the owner, named in `closed_by`. Rows are never deleted.
