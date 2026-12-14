# Roadmap

The implementation plan for the target of [goals.md](goals.md), written on
2026-12-02 and revised on 2026-12-07 (D-013 to D-037). The `phase` column of the [inventory](inventory/README.md)
gives every item its phase.

## How a phase runs

1. **Start:** list the inventory rows of the phase and, for each, how it
   will be checked ([verification.md](verification.md)) and, when no
   reference defines it, its [specification](specs/README.md). Order them: what
   unblocks other work first, then what the owner asked for first, then
   what carries most risk. Set the phase to `in-progress` in
   [`dashboard/phases.tsv`](dashboard/phases.tsv).
2. **Work:** each item comes with tests, comments by the standard of
   [CONTRIBUTING.md](../CONTRIBUTING.md), and its inventory row updated.
3. **Anything left undone** gets a row in
   [`backlog/deferred.tsv`](backlog/README.md) in the same pull request,
   and the owner is told which item moved to which phase.
4. **End:** the backlog of the phase is worked, then
   `scripts/check-backlog.py --phase NAME` and `scripts/check-all.sh` pass.
   A row that still cannot be done moves to a named later phase, with the
   owner told. The phase is set to `done`, and its estimate is corrected
   here and in [`dashboard/forecast.tsv`](dashboard/forecast.tsv).

## Phases

The dashboard reads this table: keep its form, one row per phase, the id in
bold at the start of the first cell, the number of inventory rows (or `-`)
and the estimate in days (or text, such as "In progress").

| Phase | What it delivers | Inventory rows | Estimate (days) |
| --- | --- | --- | --- |
| **K0** Base of the kit | The source of Project Kit 1.22.0 imported in the mould of the original, on a branch that follows it, the name and the version of the kit, both kits on one machine, the checks of the kit in the CI, licence and credit, README and LEIA-ME, the routine to follow the original; ends with the test suite of the original passing under the new name | 7 | Done in 1 (estimate 7) |
| **S0** Foundation | The team in team.toml, the service layer with the GitHub backend, protection of main by the size of the team, review gate in the CI, conventions, the team scenario of the test suite | 10 | Done in 2 (estimate 7) |
| **S1** Records without conflict | One file per decision, fragments of HISTORY and of the log, record TSVs joined by id, scope ledger by change, owner and dependencies of each item in the inventory, dashboard generated after the merge, sessions per person, conversion of the records of the original kit | 10 | Done in 1 (estimate 7) |
| **S2** Agreement and propagation | Change classes, the Agreement check, proposal before the code, what was agreed in status.py, notice to the affected PRs, "Your turn" per person, time for the leader to answer, the wait of the proposals measured | 11 | Done in 1 (estimate 8) |
| **S3** Division, growth and coordination | The phase broken into parallel items, distribution by the leader with a suggestion, capacity and absence, a collaborator and a machine joining, whose account pays the automatic review, claim of an item, sync-with-main, overlap, handoff, working agreements; ends with a rehearsal of two people on GitHub | 13 | Done in 1 (estimate 10) |
| **S4** Team dashboard | Today view for the team, Distribution view, local dashboard that acts through the git of whoever opened it, pace of the team and load per person | 4 | Done in 1 (estimate 6) |
| **S5** Contracts and peer review | Versioned contracts, change of a contract, patterns of parallel work, review of another person's PR, cross review in the team, reports per person | 6 | Done in 1 (estimate 4) |
| **S6** Services, agents and machines | GitLab and Gitea backends and the parity test, Pi and OpenCode, desktop without a terminal, pinned versions, personal files, update of the kit, migration of a project from the original kit, repeated failure of a check treated as a lesson | 10 | Done in 1 (estimate 14); the run on real GitLab and Gitea moved to S7 (B-052) |
| **S7** Release | The landing page in two languages, an installation a beginner can follow, and release 1.0.0; the pilot and the run on real GitLab and Gitea are left to the community (D-057) | 4 | Done in 1 (estimate 13) |
| **S8** The original 2.0 | The improvements of the original Project Kit up to 2.0.10 that fit the Co-op kit as it is, then, each on the owner's yes to its proposal, the kit's files apart from the project's, the two profiles, the commands of the records, the prose check, the test of each change, the review sized by the change, the records from the pull request and the guarantees by place (D-058), released as 2.0.0 (D-063) | 11 | Done in 2 (estimate 6) |

**Done in 11 working days**, against an estimate of about 28 (22 for the plan up to S7, between 16 and 33, and 6 for S8): K0 took 1 day of its 7, S0 2 of its 7, S1 1 of its 7, S2 1 of its 8, S3 1 of its 10, S4 1 of its 6, S5 1 of its 4, S6 1 of its 14, S7 1 of its 13 and S8 2 of its 6.

A phase whose name begins with `Security audit` is a milestone that the
plan judged critical for security; it runs the standard audit of
[security](security/README.md) and closes only with it recorded.

## Out of scope, kept on record

Rows of the inventory that are out of the phases keep their row and their
reason. Taking one back in is a new decision in [decisions.md](decisions.md).
