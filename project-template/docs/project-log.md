# Project log

The history of {{PROJECT_NAME}} from its first day, written to be read on
its own: what was done, each decision with its reason, and what each
decision led to. It is the source for posts about the project and for the
project page. Each decision has its own page, with its reason and its
consequences, in [docs/decisions](decisions.md).

This is a living document. Whoever closes a set of tasks adds an entry
to [the timeline](#timeline), through [docs/log/](log/README.md). See
[Keeping this log](#keeping-this-log).

Dates are the owner's local dates ({{TIMEZONE}}).

## {{PROJECT_NAME}} in one paragraph

What it is, who makes it and how (for example: one person who decides and
approves, with an AI model that writes the code, the tests and the
documentation), and where it stands.

## Why the project exists

In the owner's words where they exist.

## Timeline

On GitHub each change merged into main, newest first, with the
description of its pull request: what was delivered, the decisions it
follows or assumed, and what was left undone. `python3 scripts/history.py`
writes it between the markers; never edit it there. On GitLab and Gitea
the entries come from [docs/log/](log/README.md).

<!-- records: begin -->
<!-- records: end -->

### YYYY-MM-DD: planning

- What was delivered, with its pull requests.
- What was decided (D-001), in one line; the reason goes below.
- What was left undone and the phase it moved to (B-001).

## What changed direction, and what it cost

Decisions that replaced earlier ones, and the rework each caused.

## Where the project stands, and what comes next

Dated.

## Keeping this log

This log is one of the documents updated throughout the project, with the
inventory, the backlog register, the dashboard and HISTORY.md.

1. The entry of each set of tasks is the description of its pull
   request, and its line of HISTORY.md the title: what was delivered,
   and what was left undone and where it went. The timeline is brought
   up to date when a phase closes. On GitLab and Gitea, write the entry
   in a file of [docs/log/](log/README.md) and the line in a file of
   [changes/](../changes/README.md); the entries are folded then.
2. A decision goes in its own page of `docs/decisions/`, with its reason
   in the owner's words where they exist and its consequences
   (`record-decision`). Never rewrite an old page to fit a new decision:
   add the new one and say what it replaced.
3. When a consequence only shows later (an estimate missed, a decision
   that cost rework), add it to the page of the decision and to "What
   changed direction".
4. Keep the numbers dated.
