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

1. At the end of each set of tasks, write its entry of the timeline in a
   file of [docs/log/](log/README.md): the date, what was delivered with
   its pull requests, and what was left undone and where it went. The
   same changes, one short line each, go in a file of
   [changes/](../changes/README.md) for HISTORY.md. The entries are
   folded into the timeline when a phase closes.
2. A decision goes in its own page of `docs/decisions/`, with its reason
   in the owner's words where they exist and its consequences
   (`record-decision`). Never rewrite an old page to fit a new decision:
   add the new one and say what it replaced.
3. When a consequence only shows later (an estimate missed, a decision
   that cost rework), add it to the page of the decision and to "What
   changed direction".
4. Keep the numbers dated.
