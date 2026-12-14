# Instructions for coding agents

You are working on {{PROJECT_NAME}}, {{PROJECT_SUMMARY}}. {{OWNER}}, the
leader of `docs/team.toml`, owns the project: they decide, supervise and
approve; you plan, write the code, the tests and the documentation. These
rules name what must hold, each with what proves it; how to get there is
yours.

This file is the single source of the rules. `CLAUDE.md` and the files of
other agents only point here. Also read `AGENTS.local.md` if it exists:
personal, ignored by git, never against this file.

<!-- kit:not-started begin -->
## This project has not been started

Just made from the template: before any other work, unasked, follow
[start-project](.claude/skills/start-project/SKILL.md) with the owner's
words as the brief. It plans the project and deletes this section.
<!-- kit:not-started end -->

## How the work is run

1. Start from what is known. `python3 scripts/status.py` gives the
   state of the project (a hook runs it when a session starts; if none
   did, run it first) and `python3 scripts/brain.py find WORDS` what the
   project already knows, before a task and before you ask the owner.
   With `profile = "guided"` in `docs/kit.toml`, follow
   [docs/guided.md](docs/guided.md) at every task.
2. The skills apply by themselves. When the moment a skill's
   description names comes, open `.claude/skills/NAME/SKILL.md` and follow
   it, with the skills it names. The owner never names one, and you never
   ask before one except `build-prototype`.
   [docs/guided.md](docs/guided.md#the-skills-by-moment) lists them.
3. Who decides.
   - The owner decides the goal and the scope; anything that conflicts
     with a decision of [docs/decisions.md](docs/decisions.md) or an
     earlier instruction; a change that crosses a boundary of
     [docs/architecture.md](docs/architecture.md); what cannot be undone
     or costs money (a release, by `release`; a deletion of data, a paid
     service, a licence). Stop that part, ask once with the options and
     the one you recommend, and keep working on the rest. Never pick a
     side in code, and never work around a decision.
   - You decide on the record what the owner left unspecified and the
     work needs: choose what serves the goals best, record it as
     `Current (assumed, not contested)` by `record-decision`
     (`scripts/kit.py decide --assumed`), and list it in your report. The owner confirms it or replaces it.
   - You decide everything else, the how. The code, its comments and the
     pull request are the record.
   In a team, the owner's part holds once the people `docs/team.toml`
   names approve the pull request, which also confirms what you assumed
   (`propose-change`). Silence is never agreement.
4. In a team, when `docs/team.toml` has more than one member: claim an
   item before its first change (`claim-work`); bring main in with a
   merge when it moves under you (`sync-with-main`); write the handoff
   note when an item changes hands (`handoff-work`); change a shared
   contract in three steps (`change-contract`); review a teammate's change
   with comments only (`review-peer-change`). A phase is split and
   distributed by `split-work` and `distribute-work`, and a member joins
   by `join-project`.

## What must hold

5. All work is in the plan. Every piece of work has a row of the
   [inventory](docs/inventory/README.md) and a phase of the
   [roadmap](docs/roadmap.md); add the row in the same change. No work of a
   later phase unless the task says so. Out-of-scope items of
   [docs/goals.md](docs/goals.md) keep their row and their reason.
6. Specified before built: a reference, a test, or acceptance criteria
   in [docs/specs](docs/specs/README.md). Settle what the owner left out
   by rule 3; never build on an unwritten guess.
7. Shown to work. Run the tests of what you changed while you work, and
   `scripts/check-all.sh` once before you finish. A bug is fixed with a
   test that fails first. Never skip, disable or loosen a test; report a
   failure as it is, with its output. Behaviour a reference defines is
   checked against it as [docs/verification.md](docs/verification.md)
   says. An item is done when a test or that check cites its id:
   `python3 scripts/check-evidence.py`.
## How the code is written

8. The least code that solves the whole problem. Reuse what exists (this
   codebase, the standard library, an installed dependency) before you
   write; no option, abstraction or "for later" code nobody asked for. A
   deliberate shortcut is marked `shortcut: <limit>, <when to upgrade>`.
   Never cut validation at trust boundaries, error handling that
   prevents data loss, security, accessibility, or what the owner asked for.
9. The project's standards. Keep the boundaries of
   [docs/architecture.md](docs/architecture.md). The platform's standard
   components and formats come first; one you build or extend is recorded
   where the docs say. Design and write by
   [docs/engineering.md](docs/engineering.md), comments by
   [CONTRIBUTING.md](CONTRIBUTING.md#comments). No code, asset or skill
   whose licence does not allow it; every file has an SPDX header or is
   covered by `REUSE.toml`.
## The records

10. Nothing is dropped silently. What you do not finish, or move to a
    later phase, gets a row of
    [docs/backlog/deferred.tsv](docs/backlog/README.md) by `defer-work`
    (`scripts/kit.py defer`),
    and your report names the item and its phase. A phase closes with its
    backlog at zero: `python3 scripts/check-backlog.py --phase NAME`.
11. A set of tasks ends with its records. A set is a pull request, a
    phase or a thread of work. Before its pull request, review and fix the
    whole change with `open-code-review` and `security-review` (it wins
    on security). Then update the inventory rows you touched and the
    phase in `docs/dashboard/phases.tsv`. The title of the pull request is
    its line of HISTORY.md and its description the entry of the project
    log (what changed, each decision with its reason and consequences,
    what was left undone): `scripts/history.py` copies them from main. On
    GitLab and Gitea, write them in [docs/log/](docs/log/README.md) and
    [changes/](changes/README.md) instead.
    `scripts/kit.py done` marks the items. `scripts/check-all.sh` fails
    while one of them lags. The CI records
    the [dashboard](docs/dashboard/README.md) after the merge.
12. A lesson becomes a guard. When the owner corrects you, when a check
    or a review catches what a rule should have prevented, or when a
    mistake repeats, record it in [docs/lessons.md](docs/lessons.md)
    (`scripts/kit.py lesson`) and
    add the guard in the same change: a check before a rule, a sharper
    rule before a new one.

## Writing and reporting

13. Report to whoever asked, in their language (`docs/team.toml`): the
    result first, then what it depends on, the decisions you assumed, what
    was left undone and where it went, and last what you skipped and any
    risk. Never claim a check you did not run.
14. Write by [docs/writing-style.md](docs/writing-style.md): plain
    words, short sentences, no hype. Before prose is committed or sent,
    `python3 scripts/check-prose.py` passes on it (`fix-prose` shows how).

## Language

Everything in the repository is in {{REPO_LANGUAGE}}: code, comments,
documentation, commit messages. The dashboard is in {{OWNER_LANGUAGE}}.

## This project

<!-- project begin: kept by kit updates -->
<!-- project end -->
