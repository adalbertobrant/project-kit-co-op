# The fork from the original

Project Kit Co-op was made from the original Project Kit
(brahm/project-kit) and is a fork of it since version 1.23.1 (D-040).
This page records what was imported, what the Co-op kit changed up to
the fork, and each change of the original taken since (D-058). The
product's files are the Co-op kit's own: a change made here needs no
row, and a change of the original is taken by choice, never in a way
that changes how a team works.

## What was imported

The branch `upstream/project-kit` holds one commit per version of the
original that came in, with the files of that version and nothing else.
It started with 1.22.0 and was merged into `main` with
`--allow-unrelated-histories`; the next two versions came in by merge,
which was the routine until the fork (S-077, D-034).

| Version of the original | Commit of the original | Taken on | Pull request |
| --- | --- | --- | --- |
| 1.22.0 | `ba903b5` | 2026-12-07 | #1 |
| 1.23.0 | `a5eb4ce` | 2026-12-08 | #6 |
| 1.23.1 | `465eade` | 2026-12-08 | #7 |

The history of the original stays in its own repository: its commit
messages cite pull requests of that repository, which here would point
to the wrong place (D-033).

## Taken from 1.23.1 to 2.0.10 (D-058)

The original went from 1.23.1 (`465eade`) to 2.0.10 (`63cdc84`) in 76
commits. Its improvements came in by hand in #79, not by merge: the
branch `upstream/project-kit` stays at 1.23.1. A change came in as
it is, was fitted to a team, waits in phase S8 for the owner's yes, or
was left out with its reason.

| Change of the original | Version | What the Co-op kit did | Why |
| --- | --- | --- | --- |
| Every action of the workflows pinned by its commit SHA, and `security.py check` fails on one named by a tag or a branch, composite actions included | 2.0.7, 2.0.8 | Taken, and the check reads the Gitea workflows too | The owner of an action can move a tag; the Co-op kit's workflows were already pinned, and the check keeps them so |
| `actions/checkout` 6.1.0 | 2.0.7 | Taken in the GitHub workflows; Gitea keeps 5 | Nobody has run 6 on a real Gitea runner yet (D-057) |
| `.github/dependabot.yml` | 2.0.7, removed in 2.0.8 | Left out | The original removed it: its pull requests asked the owner for a review every month |
| `timeout-minutes` on every job | 2.0.5 | Taken, on GitHub and Gitea and in `kit.yml` | A stuck job runs six hours on the team's minutes |
| `reuse` at a fixed version in the CI, and `check-all.sh` says when the local one differs | 2.0.6 | Taken | The licence check gave a different answer in the CI and on a computer |
| The automatic review installs nothing from npm, and fails when the pull request does not target the default branch | 2.0.7 | Taken on GitHub, and on GitLab and Gitea in #88 (B-055) by `review-ci.sh` with the default branch the CI gives; the `ocr` CLI also left the review of GitLab and Gitea. The rules already came from the base branch | Code from npm ran in the job that gets the key of the review; a review against another base would keep a green check on main |
| The required checks in a ruleset of their own, with no bypass | 2.0.9 | Fitted: `coop-kit: main checks` beside `coop-kit: main`, its checks strict when the team has more than one person | The leader's bypass of `coop-kit: main` let a red check reach main |
| The review gate catches a pull request opened or marked ready through `gh api` | 2.0.4 | Taken, with `review.py gate --pr` for the hooks that see only a command | An agent with only `gh api` opened a pull request without a review |
| The review gate also needs `check-all.sh` passed on the change, and a step can say `skip REASON` | 1.25.2, 2.0.4 | Taken: `.review/checks.json`, the line in the state report | A change with red checks could still open its pull request |
| `check-docs.py` fails on a link to a missing anchor, on a path of `REUSE.toml` that matches no file, and on a conflict left in a file | 2.0.3 to 2.0.6 | Taken; the conflict check looks for any git conflict marker, since the Co-op kit has no update of three ways | Each was a broken page or a licence gap that passed the checks |
| `brain.py stale`: a note that cites a file changed since | 2.0.0-alpha.2.1 | Taken, and `update-brain` and the state report name it | A note went on describing code that had changed |
| The state report runs the fast checks, lists the decisions in force, and knows a `paused` phase; `dashboard.py --check` needs an estimate in days | 2.0.0-alpha.2.2 to 2.0.2 | Taken | The agent saw a red check or a decision only when it was too late |
| Antigravity in place of Gemini CLI (`.agents/hooks.json`, `status.py --hook antigravity`) | 2.0.0-alpha.3.1 | Taken; `--tools gemini` and `--hook gemini` still work in an older project | Gemini CLI no longer runs the kit's hooks |
| The OpenCode plugin for OpenCode 2 | 2.0.0-alpha.3.4 | Taken, under the id `project-kit-co-op` | OpenCode 2 skipped the old plugin without a word |
| A check that keeps the copies of the rules and the skills in step (`tools/in-step.tsv`) | 2.0.0-alpha.3.1 | Taken in `tools/build-kit.py --check`, for the Co-op kit's copies | A copy of a rule lagged behind the template's |
| `install.sh new`, `existing` and `auto` pull the newest kit first, and a newer kit is not a step to take | 2.0.10 | Taken; the update message says taking it is the team's choice. In #91 the README, LEIA-ME, the manuals and the landing page say a project needs no newer kit, `update-from-template` runs when the owner asks, and `close-phase` names a newer version in one line | A new project started from an old kit |
| `OTHER-MODELS.md`: local models, Claude Code on other providers | 2.0.x | Taken, with the Co-op kit's guides and service protection | The page was out of date |
| The kit's files apart from the project's (`docs/kit.toml`, `update-kit.py` of three ways, `project-checks.sh`, `project.yml`, `docs/kit-files.tsv`, the migration from 1.x) | 2.0.0 to 2.0.8 | Taken in #80 (S-087, D-059): `update-kit.py` with the Co-op kit's files, the team's and `CODEOWNERS` kept as the project's, `--values` in place of the migration from 1.x, and `project.yml` on Gitea and a job on GitLab | It changes the layout of every project and the update of the kit |
| Two profiles, `guided` and `frontier`, with `docs/guided.md` and a shorter `AGENTS.md` | 2.0.0 | Taken in #82 (S-088, D-062): the guided steps hold the team's steps, `AGENTS.md` keeps every rule of a team (rule 4) and the Co-op kit's records, and one profile serves the whole team | It rewrites the rules the team shares |
| `kit.py` commands in place of the skills `defer-work`, `record-decision` and `capture-lesson` | 2.0.0, 2.0.6 | Taken in #83 (S-089): `decide` writes a page `docs/decisions/D-nnn.md` and its index, every command takes its id from `scripts/ids.py` (the open pull requests included), `defer` fills the backlog's `owner`; the three skills stay, and call the commands for the rows | It changes how a team writes its records |
| `check-prose.py` and `fix-prose` in place of `humanizer` | 2.0.0, 2.0.6 | Taken in #81 (S-090, D-059): the glossary forbids `maker` as the role, the labels of the decision pages are a format and pass, and the template's pages were rewritten to pass; the kit's own pages wait in B-056 | The template's prose rules change once, before the rewrite of `AGENTS.md` (S-088) |
| `check-evidence.py`: a change of code needs its test | 2.0.0, 2.0.9 | Taken in #84 (S-091): the message names the owner of the item, the check runs in the state and the CI of the three forges, and `docs/inventory/legacy.txt` ships in the template with F-001, so that a new project starts with it committed | It adds a guard to every pull request of a team |
| The review sized by the change (`review.py classify`) | 2.0.0 | Taken in #86 (S-092, D-060): a contract, the team (`docs/team.toml`, CODEOWNERS) and the rules (AGENTS.md, `.claude/`) always need the local review, whatever `sensitive_paths` says; `docs/contracts/` and `docs/team.toml` count in the fingerprint so their review can be recorded; the CI follows it through `check --strict`, and the token step of the three setup scripts turns `ci_review` on | It touches D-044, the review every pull request needs |
| The records written from the pull request on main (`records.py`), with no fragment and no `check-records.py` | 2.0.0-alpha.2.3 | Taken in #85 (S-093) as `scripts/history.py`, since `records.py` is the Co-op kit's merge driver: on GitHub only, run at a release and when a phase closes rather than in each pull request, with `lost` for a merge that kept the title only; `setup-github.sh` sets the messages of both the squash and the merge commit, so a team keeps its way of merging; on GitLab and Gitea the fragments stay, and `check-records.py` stays for its other checks | It replaces the fragments and the merge of the records (D-047, S-011, S-012) |
| The guarantees by place (pre-push hook, the service) and shorter user-level rules | 2.0.0 | Taken in #87 (S-094, D-061): the pre-push hook refuses only in a project of one person with no remote, and a team keeps D-012; the user-level rules take the original's eight, with a rule for the team. The original's question to GitHub whether main requires the checks (`review.py guard`) is left out: the setup scripts already say when GitHub Free has no rules | It touches D-012, where the guarantee of a team lives |
| The fingerprint of a change by path and git id | 2.0.4 | Left out | The Co-op kit's patch-id and places stay the same through a merge of main, which a team does often (S-027) |
| "maker" in place of "owner" | 2.0.0-alpha.1.3 | Left out | D-043 keeps "owner" |
| The evaluation of the agents (`tools/eval`) and its results | 2.0.0 | Left out | It is the original's research; the Co-op kit links to its results |
| The Stop hook of `check-records.py` | 2.0.0-alpha.2.4 | Left out | The original added and removed it in the same series |
| `install.sh --branch NAME` | 2.0.2 | Left out | It serves the migration of the original to 2.0; it comes with S8 if the migration does |
| The original's own README, manuals and landing page text | 2.0.1 to 2.0.10 | Taken where the Co-op kit shares the text (agents, other models); the rest is the Co-op kit's | The pages describe a different kit |

## Files the Co-op kit changed, up to the fork

| Path | What the Co-op kit does with it | Why |
| --- | --- | --- |
| `AGENTS.md` | Keeps this project's rules, with the section "Two kits in one repository" taken from the original's rules for working on the kit; a new rule of the original for working on the kit becomes a line of that section, as the one for a pull request another overtook did in 1.23.0 | Both repositories have an `AGENTS.md` at the root: the original's is for working on the kit, this one runs this project with the installed kit, and the section carries what the original's said |
| `CLAUDE.md` | Keeps this project's | It points to `AGENTS.md` and to the session hook of the installed kit |
| `README.md`, `LEIA-ME.md` | The original's, with the Co-op kit's own opening (what it is, version 0.1.0, teams in "Who it is for"), a section "When the original is the better choice", the routine of this page in "Changing the kit", the landing page marked as not published, the origin and the credit naming both kits, and the guides linked to the original's site (S-076) | The test suite and the landing page read the skills and the credits from them, so the rest stays the original's text, which describes what both kits share. A merge keeps the Co-op parts and takes the original's changes elsewhere |
| `INSTALL.md`, `INSTALACAO.md`, `INSTALL-AGENT.md`, `OTHER-MODELS.md`, `OUTROS-MODELOS.md` | The Co-op name in the opening and in the prompt, the guides linked to the original's site with a note to type `coop-kit`, and what happens in a project of the original | The Co-op kit has no landing page until phase S7 (S-079) |
| `HISTORY.md` | The original's versions, kept as they were, under a section of the Co-op kit's own changes and a title of its own | The landing page and the test suite read the version from it; the project's rules add a line per change |
| `.gitignore` | This project's lines and the original's `/_site/` | Both are needed |
| `.github/CODEOWNERS` | The original's lines for `project-template/` and this project's for the installed kit | Both are guarded |
| `.github/workflows/review.yml` | Generated by `tools/build-kit.py` from the template's, keeping its paths (row of `tools/build-kit.py` below) | One source for the automatic review; it runs the scripts of the kit installed at the root, which can be an older version than the template's |
| `.github/workflows/site.yml` | Removed | It would publish the original's landing page under this repository, and it shares GitHub Pages with the dashboard. It comes back with the landing page of the Co-op kit (S-079) |
| `install.sh`, `user-level/`, `tools/test-kit.sh`, `project-template/scripts/setup-github.sh`, the manuals | The command `coop-kit`, the folder `~/.coop-kit`, the variables `COOP_KIT_*`, the markers `project-kit-co-op:`, the branch and the ruleset `coop-kit`, and the addresses of brahm/project-kit-co-op, in place of the original's | Both kits install on one machine (D-035, S-073); every new line of the original that names one of these takes the Co-op name at the merge |
| `install.sh`, `INSTALL.md`, `INSTALACAO.md`, `INSTALL-AGENT.md`, `tools/test-kit.sh` | The original's refusal of a project of the Co-op kit (1.23.1) is not taken: here the installer refuses a project whose `docs/kit.md` names another template, and `detect` says the original stays | Each kit leaves the other's projects alone, each from its own side (S-073, B-002) |
| `install.sh` | A project whose `docs/kit.md` names another template is refused, and `detect` says the original stays | The Co-op kit does not go over a project of the original; `coop-kit migrate` takes it over later (S-078) |
| `user-level/install-user.sh` | Next to the original's rules in a file, the Co-op kit's are taken out and its skills are not added; the defaults of either kit count | The rules of both kits are written once (S-073, D-039) |
| `project-template/docs/kit.md` | Its own name and version (0.1.0), and a row with the version of the original, which each version taken updates | The version of the Co-op kit is its own (D-035); the test suite checks that the row names a heading of `HISTORY.md` |
| `project-template/scripts/dashboard.py` | The credit names Project Kit Co-op and the original | The dashboard of a project says which kit made it |
| `tools/test-kit.sh` | The landing page is checked against the last version released, with its date; tests for both kits on one machine; the order of the versions in `HISTORY.md` is checked in two runs, the Co-op kit's and the original's, cut at the version of the original that `docs/kit.md` names | `HISTORY.md` starts with the unreleased 0.1.0, and `tools/build-site.py` shows only a released version |
| `tools/build-kit.py`, `.github/workflows/review.yml` | The kit's review workflow keeps the template's paths, with only the header and the owner's language changed | This repository runs on the kit installed at its root: the review reads its `docs/decisions.md`, `docs/review.md` and scripts, as in any project, and not the template's, whose decision log is empty (B-001) |
| `tools/build-site.py` | The addresses of the repository and of the site are the Co-op kit's | The landing page comes back as the Co-op kit's (S-079) |
| `REUSE.toml` | Not in the original's root. This project's, with the licences of the imported tree | The template's files carry placeholders that a project fills in; here they are the original's, under MIT |

## Files of this project fitted to the imported tree

| Path | What changed | Why |
| --- | --- | --- |
| `scripts/check-backlog.py`, `scripts/ponytail.py` | `tools/test-kit.sh`, the template's copies of these two scripts and `site/` are not scanned for markers | They name `TODO` and `shortcut:` without being markers, and the test suite writes wrong ones on purpose, to see the checks refuse them. These scripts are the installed kit's, so `update-from-template` keeps the lines |
| `scripts/check-docs.py` | Placeholders are not looked for under `project-template/` and `tools/` | The template's placeholders are filled when a project is made from it, and the tools that make and test projects name them; here they are the product |
| `.github/workflows/checks.yml` | The licence check runs `reuse lint` 6.3.0 by pipx, not `fsfe/reuse-action@v5` | reuse 5 stops at the placeholders of `project-template/REUSE.toml`, which the root `REUSE.toml` overrides; reuse 6 reads them only where they apply |
