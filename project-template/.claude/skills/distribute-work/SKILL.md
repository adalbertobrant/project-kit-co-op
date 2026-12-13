---
name: distribute-work
description: Use in a team when the items of a phase have no owner (after split-work, or when a phase starts), when the leader asks who should take what, and when someone is away or a claim stalls and the work must move. Proposes who takes each item by area, capacity and dependencies with team.py suggest; the leader accepts or changes it, and the distribution becomes a pull request.
---

# Distribute the work

The column `owner` of the inventory says who does each item (D-025). It
changes a few times a phase, in a pull request of the `plan` class.
The leader proposes, and another member approves, often the one who
receives the work. What is being done right now lives in the branches
and the pull requests, not in the files (D-011).

## 1. The proposal

`python3 scripts/team.py suggest` takes the open items of the phase in
progress that have no owner, and lists who would take each one. It
gives a whole area to one person and the areas that others depend on
first, and counts each person's work against their `days_per_week`. It only proposes.

Look at it with what the script cannot know: who already knows an area,
who is away, an item that needs a person of another agent. Change what
you would change and say why.

## 2. The leader decides

Show the leader the table: item, area, owner, and the load of each
person. Only the leader distributes. In a session of another member,
send the proposal to the leader in the pull request instead of writing
it as decided.

## 3. Write it

`python3 scripts/team.py suggest --write` puts the proposal in the
column `owner`; edit by hand what the leader changed. Open the pull
request with the inventory only, and ask the leader to approve it;
`suggest --propose` does both from main, without touching the clone.
Giving an owner to an item that has none is in no class of the
`Agreement` check, since a claim does the same; moving an item that has
an owner is `plan`, which waits for the leader.

## Redistribute

When someone is away or a claim has had no commit for `stale_days`,
propose the same way for their open items: the owner becomes `-` and
`suggest` runs again, or the leader names someone. The person who
leaves an item hands it over first when they can (`handoff-work`).

## Report

The distribution, the load per person against their capacity, what the
leader changed, and the pull request.
