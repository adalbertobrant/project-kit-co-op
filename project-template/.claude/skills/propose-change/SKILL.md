---
name: propose-change
description: Use in a team (more than one member in docs/team.toml) when a task needs a change that others must agree to - a row that enters or leaves the scope, a decision, the plan, the architecture, the rules, a dependency - before or while you build it. Opens the proposal, says who gives the agreement, goes on with the rest, and never merges around it.
---

# Propose a change

In a team, `main` holds only what was agreed. The agreement is the
approval of the pull request by the people `docs/team.toml` names for
each class of change, and the `Agreement` check verifies it. A proposal
is a pull request that is open. In a team of one this skill does not
apply: rule 3 and `record-decision` are enough.

## 1. Know what needs agreement

`plan-task-set` tells you when the work touches a class: a row that
enters or leaves the inventory or changes its scope or phase, a new or
changed decision, the roadmap or the phases, `docs/architecture.md` or
`docs/contracts/`, the rules, skills, scripts or CI, a manifest of
dependencies. Once there is a commit, `python3 scripts/agreement.py
classes --base origin/main` lists the classes from the diff.
`python3 scripts/team.py agreement CLASS --author ME` says who must
agree. The status of your own rows, notes of the Second Brain and
lessons need nobody.

## 2. Choose where the proposal goes

A change of scope has a price in working days (`record-decision`,
step 5). Compare it with `proposal_days` in `docs/team.toml`:

- Up to the price: the rows, the decision page and the line of the
  scope ledger go in the same pull request as the work.
- Above it, or any change of the plan or the architecture: they go
  first in a pull request of records only, opened before the code,
  with the title `Propose: what changes`. It is read in a minute, and
  the agreement comes before days of work in a direction nobody agreed
  to. The work comes after it, in its own pull request, whose
  description cites it (`Proposal: #N`).

The decision page follows `record-decision`, with `Proposed by` from
`python3 scripts/team.py who`. In the description, write what changes,
why, its price, and who must agree, and ask those people for their
review on the service.

## 3. Go on with the rest

Do what does not depend on the proposal, as rule 3 says. Work that
depends on it waits for its merge, or is built on its branch and cites
it; a pull request that implements a row not yet on `main` is itself of
the scope class and waits for the same agreement.

## 4. Wait without going around it

- Never merge while the `Agreement` check is red, and never move a
  change to a class that needs less to make it pass.
- A request for changes blocks until it is withdrawn. Answer it in the
  pull request; a new push dismisses the approvals already given, so
  ask again.
- Silence is never agreement. After `response_days` working days (D-052)
  with no answer from the leader, run the `Agreement` job again (no event
  runs it when days pass): ask the others its policy also accepts
  (`leader or all`: all the others), or, in a class that only the
  leader can agree to, tell the owner that the proposal is late.

## 5. Report

Name the proposal, its classes, who must agree and who already did,
and what waits for it. When it is merged, the work that cited it goes
on; when it is refused, close the pull request, and the rows and the
decision it carried are left out of `main`.
