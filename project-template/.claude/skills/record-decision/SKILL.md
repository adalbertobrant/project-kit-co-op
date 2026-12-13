---
name: record-decision
description: Use when the project owner takes, changes, confirms or replaces a decision, when a task conflicts with an existing decision, or when you settle something the owner left unspecified. Records it in docs/decisions.md and the project log with its reason and consequences, and never takes a decision that belongs to the owner.
---

# Record a decision

Rule 3 of AGENTS.md says who decides. The goal, the scope, a conflict with
a decision, a boundary of the architecture and what cannot be undone or
costs money belong to the owner. What the owner left unspecified and the
work needs, you settle and record as assumed.

## When a task conflicts with a decision

Stop the conflicting part and ask the owner in one message. Give the
decision by id, what the task asks, why the two conflict, and the
options with the one you recommend. Keep working on what does not conflict. Do not resolve
it in code, and do not interpret your way around it.

## When you settle what the owner left open

Record it as below with the status `Current (assumed, not contested)` and
the reason for your choice, and list it in your report. Do not record the
how of the code. A choice needs a row when the owner could have wanted
something else and would notice the difference.

## In a team

When `docs/team.toml` has more than one member, a decision, a change of
scope and an assumed decision hold only once the people it names
approve the pull request that brings them. Record them as below, in
that pull request, and follow `propose-change` to ask for the
agreement. The approval of that pull request confirms the assumed
decisions it brings, which the comment of the `Agreement` check lists.

## When the owner decides

1. Its page, `docs/decisions/D-nnn.md`, with the next free id
   (`python3 scripts/ids.py next D --fetch`), in the form of the pages
   there: the title; the row of the date, the status (`Current`), who
   proposed it (`scripts/team.py who`) and the pull request once it is
   open; then Decision (one or two sentences, the line of the index),
   Why (the owner's words where they exist), What followed (the
   work it causes or rules out) and Consequences (cost, rework, risk).
   When the owner confirms an assumed decision, its status becomes
   `Current`.
2. If it replaces a decision, never erase the old one: its status
   becomes `Replaced by D-nnn`, and a paragraph goes to "What changed
   direction, and what it cost" of `docs/project-log.md`.
3. The index: `python3 scripts/decisions.py index` writes the tables
   of `docs/decisions.md` from the pages; never edit a row by hand.
4. Ripple: update `docs/goals.md`, `docs/roadmap.md`,
   `docs/engineering.md`, the specifications, inventory rows and backlog
   rows that the decision changes; a dropped backlog row gets `closed_by`
   = the decision id.
5. A change of scope gets its price. When the decision adds a row to
   the inventory, takes one out or swaps one, record it once the rows are
   changed: `python3 scripts/dashboard.py --scope "what changed and why"
   --decision D-nnn --days N`, where N is the working days it adds to the
   plan, negative when it saves them. The dashboard shows it to the owner
   as a line of the scope ledger; `scripts/check-all.sh` fails without it.
6. Report: name the decision id and every page you changed.
