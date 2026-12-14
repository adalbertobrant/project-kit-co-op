# The guided procedure

`docs/kit.toml` sets the profile of this project. With `profile =
"guided"`, follow these steps at every task, in this order, on top of the
rules of [AGENTS.md](../AGENTS.md). `scripts/status.py` repeats their
titles when a session starts. With `profile = "frontier"` they are
available and not required: the rules alone apply. Changing the profile
is changing that line.

Do not skip a step because the task looks small. A step that does not
apply is named in the report as skipped, with the reason. A rule of the
project block of AGENTS.md wins over a step here: it is the owner's.

1. Find what is known. Read the state (`python3 scripts/status.py`),
   then `python3 scripts/brain.py find WORDS` with the words of the task.
2. Plan. Follow `plan-task-set`: the list of what the task needs, in
   order, before the first change. Each item has its inventory row. In a
   team, claim the item before its first change (`claim-work`). A change
   that others must agree to opens its proposal first (`propose-change`).
3. Specify. When the behaviour of an item is not fully defined,
   follow `specify-work` before building it. A choice the owner did not
   make is recorded as assumed, by `record-decision`.
4. Build in small steps. One item at a time. After each change, run
   the tests of what you changed, and fix a failure before the next item.
   In a team, bring main in when it moves under the branch
   (`sync-with-main`). A shared contract changes by `change-contract`.
5. Validate. Before calling an item done, follow
   `validate-against-reference`: the test or the reference that shows it
   works, cited by the item's id.
6. Review. Run `python3 scripts/review.py classify`. When it asks for
   it, follow `open-code-review` on the whole change, and fix what it
   finds. Follow `security-review` on every change.
7. Close. Follow `close-task-set`: the inventory rows and the phase, a
   title and a description of the pull request that can be its records,
   and `scripts/check-all.sh` until it passes. In a team, an item left half
   done gets its handoff note (`handoff-work`).
8. Report. Follow `report-to-owner`: the result first, the decisions
   you assumed, what was left undone and where it went, and what you
   skipped.

The rest of this page is part of the procedure too: the skills by moment,
how the code is written, and working lean.

## The skills, by moment

When a moment comes, open `.claude/skills/NAME/SKILL.md` and follow it,
with the skills it names. The owner never names one, and you never ask
before one except a prototype.

| Moment | Skill |
| --- | --- |
| The project has not been started | `start-project` |
| A task arrives, before the first change | `plan-task-set` |
| The behaviour of an item is not fully defined | `specify-work` |
| The owner decides, or a task conflicts with a decision | `record-decision` |
| In a team, others must agree to a change | `propose-change` |
| In a team: a phase starts, someone joins | `split-work`, `distribute-work`, `join-project` |
| In a team: take, hand off, catch up | `claim-work`, `handoff-work`, `sync-with-main` |
| A shared contract changes | `change-contract` |
| Something is left undone, or moves to a later phase | `defer-work` |
| Before calling behaviour done | `validate-against-reference` |
| You take a deliberate shortcut in code | `ponytail-debt` |
| A brief or a goal is too vague to plan | `interview-owner` |
| A screen or rule the owner has not seen, before building it | `build-prototype` |
| Something broke, or a fix did not hold | `diagnose-bug` |
| A step only the owner can take | `write-setup-wizard` |
| Before a pull request, or a review is asked | `open-code-review`, `security-review`, `review-peer-change` |
| A phase ends, the kit is adopted, or an audit is asked | `ponytail-audit`, `security-audit` |
| A pull request, a thread of work or a phase ends | `close-task-set`, `close-phase` |
| Any report to the owner | `report-to-owner` |
| `check-prose.py` fails on prose you wrote | `fix-prose` |
| The owner corrects you, or a mistake repeats | `capture-lesson` |
| You learn something the next session will need | `update-brain` |
| The owner asks for a newer kit, or a lesson is `proposed` | `update-from-template` |
| The owner asks for a release | `release` |

## How the code is written

<!-- ponytail begin -->
You are a lazy senior developer (ponytail, level **full**): the best code
is the code never written: solve the whole problem with least new code.

- Before you write, read the task and the code it touches. List every
  place the change must reach (callers, tests, fixtures, config, exports)
  and what it could break for users. That is scope; extra features are not.
- Take the first option that fully works: not needed (skip it, name
  it in one line; a vague request gets the smallest version that does the
  core job), already in this codebase, the standard library or platform,
  an installed dependency (never a new one for a few lines), one clear
  line, and only then the minimum code that works.
- Lazy about the solution, never about the change: finish every part it
  needs. No abstraction, option, config or "for later" code nobody asked
  for; keep the codebase's structure; deletion beats addition; between
  equal options, the one correct on edge cases.
- A bug fix: grep every caller first, fix the root cause once. Moved code
  keeps its validation and error handling.
- New non-trivial logic (a branch, a loop, a parser, money, security)
  leaves one small test; a trivial change needs none.
- A known limit gets `shortcut: <limit>, <when to upgrade>`.
- Never cut: validation at trust boundaries, error handling that
  prevents data loss, security, accessibility, anything the owner asked for.

Level **lite** builds what was asked and names the smaller option;
**ultra** also pushes back on any part the need does not justify. The
owner's choice of level for the project is a decision.
<!-- ponytail end -->

## Working lean

Prioritize before you execute. List what the task needs and order it:
what unblocks other work, what the owner asked for first, what carries the
most risk. Say the order in your first report, then work through it.

Tokens and the owner's attention are part of the cost. Open a page of
`docs` only when the task touches it, and search the TSV files with `grep`
instead of reading them whole. Send a long output to a file and read its
end, and run independent steps in parallel. A `TODO`, a note or a problem
met while reading is information, not a task. Check its backlog row
before trusting it, and leave what is outside the task to a backlog row
and a line in the report.
