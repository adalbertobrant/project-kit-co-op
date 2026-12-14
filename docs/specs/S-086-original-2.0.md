# S-086: the proposal of phase S8, the structural parts of the original 2.0

## Goal

Brahm wants the improvements of the original Project Kit, up to 2.0.10,
in the Co-op kit "without changing the concept of group work created for
the co-op" (D-058). What fitted the kit as it is came in with S-085.
The parts below change the structure of a project, so each one is
proposed here first and built in a pull request of its own only after
the owner agrees to it.

## How the parts are taken

- One pull request per part, in the order of the table, each opened
  after the owner's yes to that part. In a team, each is of the class
  `rules` and needs the agreement `docs/team.toml` names
  (`propose-change`).
- Each part keeps what makes the Co-op kit a kit for a team: the team
  in `docs/team.toml`, the claim of an item, the agreement on a change,
  the leader's distribution, the records that never conflict, the
  review of every pull request, and the dashboard of the team.
- Each part is checked in `tools/test-kit.sh`, in the scenario of one
  person and in the team scenario of two clones.

| Order | Part | Row | Touches | Recommendation |
| --- | --- | --- | --- | --- |
| 1 | The kit's files apart from the project's | S-087 | The update of the kit (S-074) | Yes, first: the other parts land in its layout |
| 2 | Two profiles and a shorter `AGENTS.md`, with the prose check | S-088, S-090 | The rules every copy shares | Yes, one profile per project |
| 3 | The `kit.py` commands of the records | S-089 | The ids of S-010, D-nnn pages (S-009) | Yes, writing the Co-op kit's files |
| 4 | The test of each change | S-091 | Nothing decided | Yes |
| 5 | The records from the pull request | S-093 | D-047, S-011, S-012 | Yes, after a check on GitLab and Gitea |
| 6 | The review sized by the change | S-092 | D-044 | Partly: see its section |
| 7 | The guarantees by place | S-094 | D-012 | Partly: see its section |

## 1. The kit's files apart from the project's (S-087)

**In the original.** `docs/kit.toml` holds what the installer asked
(name, language, profile, the kit's version). `docs/kit-files.tsv`
lists each file of the kit with the git id it had when it came.
`scripts/update-kit.py` merges a newer kit in three ways, with the
kit's last version as the base, so that a file the project fitted
keeps its changes. The project's own checks move to
`scripts/project-checks.sh` and `.github/workflows/project.yml`, which
an update never touches, and `AGENTS.md` keeps a project block between
markers that the update leaves alone.

**Here today.** `update-from-template` brings a newer kit by hand, file
by file, and a project's checks live inside `check-all.sh` and
`checks.yml`, which the kit also changes.

**For a team.** The Co-op kit's own scripts (`team.py`, `forge.py`,
`agreement.py`, `overlap.py` and the rest) are files of the kit.
`docs/team.toml` stays a file of the project. The update runs in a
pull request of the class `rules`, so the team agrees to a new kit as
it agrees to any rule. A project made from 1.0 or 1.1 moves to the
layout with one command, which the test suite runs on a copy of a team
project.

- AC-1. `coop-kit update` in a project of 1.0 brings the layout and a
  newer kit in one pull request; a file of the kit that the project
  changed keeps the change, and a conflict stops the update with its
  files named.
- AC-2. A step of the project in `scripts/project-checks.sh` runs in
  `check-all.sh` and in the CI, and an update leaves it as it was.

## 2. Two profiles, a shorter AGENTS.md, and the prose check (S-088, S-090)

**In the original.** The profile `guided` adds the steps of
`docs/guided.md` to every task, for models that skip a rule;
`frontier` runs on the rules alone. `docs/profiles.tsv` names the
profile for each model, and the installer asks the model. The rules
are shorter, and `check-prose.py` with the skill `fix-prose` replace
`humanizer`: a check finds the signs, and the skill rewrites only
what it flags.

**Here today.** One set of rules for every model, the skill
`humanizer` on every prose, and no check of it.

**For a team.** The shorter `AGENTS.md` keeps every rule of a team:
who decides in a team, the claim before the first change, the
agreement, sync with main, the handoff. The guided steps gain the
team's steps at the moment they apply. The prose check runs on the
pull request's title and description too, which every member writes.
The copies (`user-level`, `desktop`, the tables of README and LEIA-ME)
change together, as rule "change every copy together" says, and the
check of the copies in step covers them.

- AC-1. A project of a team made with `--model sonnet` starts in
  `guided`, and the state report repeats the steps; one made with
  `--model opus` starts in `frontier`.
- AC-2. Every rule of a team in today's `AGENTS.md` has its line in
  the shorter one, which a test checks by its words.
- AC-3. `check-prose.py` fails on the signs `humanizer` removes, in
  the docs and in the pull request's description.

## 3. The kit.py commands of the records (S-089)

**In the original.** `kit.py defer`, `decide`, `lesson` and `done`
take the next id, check what they are given and write the row, in
place of the steps of three skills.

**Here today.** The skills write the rows by hand, and the Co-op kit
keeps one page per decision (S-009) and ids that two branches never
take twice (S-010).

**For a team.** `decide` writes a page `docs/decisions/D-nnn.md` and
runs the index; each command takes its id by the rule of S-010, so two
people on two branches never take the same one.

- AC-1. Two clones run `kit.py decide` at once on two branches; both
  merge without a conflict and with two ids.

## 4. The test of each change (S-091)

**In the original.** `check-evidence.py` fails when an item marked done
does not point to its evidence: a test that cites its id, or a file
named after it; each acceptance criterion of its specification is cited
by a test.

**For a team.** The item's owner is the one the check names. The items
done before the check came are listed once and not asked again.

- AC-1. An item marked done with no test citing it fails `check-all.sh`
  and the CI, and the message names the item and its owner.

## 5. The records from the pull request (S-093)

**In the original.** The title and the description of a pull request,
merged with squash, become the commit message on main, and
`records.py` writes `HISTORY.md` and the timeline of the project log
from them. No fragment, and no check that asks for the records.

**Here today.** Each pull request adds a fragment to `changes/` and an
entry to `docs/log/`, and a merge driver joins the records (S-011,
S-012). The dashboard's history is on the branch `kit-data` (D-047).

**For a team.** This removes the files every pull request writes, and
with them the most common reason to merge main again. The decisions
with their reasons stay written by hand in their pages. The setup
scripts set the merge to squash on GitHub, GitLab and Gitea; GitLab and
Gitea were checked on fakes only (D-057), so this part keeps the
fragments as a fallback until a team reports that squash keeps the
description there. `kit-data` stays as it is.

- AC-1. Two pull requests merged in either order write both lines in
  `HISTORY.md` and the log, with nothing written by the authors.
- AC-2. A squash that lost the description is named in the state
  report.

**Built (#85).** The script is `scripts/history.py`, since
`scripts/records.py` is the merge driver here. `setup-github.sh` sets
the messages of both the squash and the merge commit to the title and
the description, and does not force the squash: a team keeps its way of
merging, and both give one commit per pull request on main. The release
and the close of a phase run it, so no pull request writes the records.

## 6. The review sized by the change (S-092)

**In the original.** `review.py classify` asks for the local review
only when the change is large, touches a sensitive path, the
dependencies or a migration, or the pull request gets no automatic
review; otherwise the automatic review of the pull request covers it.

**Here today.** D-044: the hooks refuse a pull request until its review
is recorded, whatever its size.

**For a team.** A change of one person is read by others, and the
automatic review may not run (no key, or a fork). The recommendation
is to take the sizing only when the automatic review is on, and to
keep the local review for a contract (`docs/contracts/`), the team's
files, and the rules. That changes D-044, so it needs the owner's
decision.

- AC-1. With `ci_review` on, a change of five lines to a script needs
  no local review; a change to `docs/contracts/` still does.

Built in #86. The contracts, the team and the rules are always reviewed
here, whatever `sensitive_paths` says. Since `docs/` is left out of the
fingerprint of a change, `docs/contracts/` and `docs/team.toml` were
added to it, so that their review can be recorded.

## 7. The guarantees by place (S-094)

**In the original.** What keeps a red check out of main depends on
where the project lives: the service's protection, or a `pre-push`
hook that refuses when there is no service. The user-level rules get
shorter.

**Here today.** D-012: the guarantee is in the CI and the service's
rules; a local hook only warns. A team always has a remote (D-022).

**For a team.** The service stays the guarantee. The recommendation is
to take the shorter user-level rules and the refusing `pre-push` hook
only for a project of one person with no service, and to leave D-012
as it is for a team.

- AC-1. In a project of one person with no remote, a push with a red
  check is refused; in a team, the hook warns and the service refuses.

Built in #87. "No service" is read as no remote at all, since GitLab and
Gitea run the checks too. The original's question to GitHub whether main
requires the checks is left out.

## Assumptions

- One profile per project, set in `docs/kit.toml`; a person who uses
  another model can add the guided steps in their `AGENTS.local.md`.
- The version moves to 1.1.0 for the whole phase (D-041); each part
  adds its lines there.

## Questions for the owner

Answered on 2026-12-13: "sim às três" (D-059, D-060, D-061).

1. Do we start with part 1, the kit's files apart from the project's,
   and follow the order of the table? Recommended: yes.
2. For part 6, may the review be sized by the change when the automatic
   review is on, keeping the full review for contracts, the team's
   files and the rules? Recommended: yes; it replaces D-044 in part.
3. For part 7, does D-012 stay for a team, with the refusing hook only
   for a project of one person with no service? Recommended: yes.
