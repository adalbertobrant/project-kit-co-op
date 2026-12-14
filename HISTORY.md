# Project Kit Co-op history

What changed in the kit, newest first, one line per change. The kit is
made from the original Project Kit (brahm/project-kit); the versions from
1.23.1 down are the original's, kept as they were. A project made
from the template reads this file to learn what is newer than its own kit
version (`docs/kit.md` in the project, and the `update-from-template`
skill).

## Changes in 2.0.0 (2026-12-14)

* Changed: The Co-op kit takes the improvements of the original Project
  Kit up to 2.0.10 that fit how a team works; its structural changes
  wait in phase S8 for the owner's yes to each part (D-058) (#79).
* Changed: Every action of the workflows is pinned by its commit SHA,
  and `security.py check` fails on one named by a tag or a branch, in
  GitHub and Gitea workflows and composite actions (#79).
* Changed: Every job of the workflows has `timeout-minutes`, the CI
  runs `reuse` 6.3.0, and `check-all.sh` warns when the local one is
  another; `actions/checkout` goes to 6.1.0 on GitHub (#79).
* Changed: The automatic review installs nothing from npm (the `ocr`
  CLI left the CI on GitHub, GitLab and Gitea), and on GitHub it fails
  when the pull request does not target the default branch (#79).
* Fixed: `setup-github.sh` puts the required checks in a ruleset of
  their own, `coop-kit: main checks`, which nobody can bypass (#79).
* Changed: The review gate also refuses a pull request opened or marked
  ready through `gh api`, and asks for `check-all.sh` passed on the
  change; `review.py gate --pr` serves hooks that see only a command
  (#79).
* Added: `check-docs.py` fails on a link to a missing anchor, a path of
  `REUSE.toml` that matches no file, and a git conflict left in a file
  (#79).
* Added: `brain.py stale` names a note that cites a file changed since,
  and the state report says so (#79).
* Added: The state report runs the fast checks, lists the decisions in
  force and knows a `paused` phase; `dashboard.py --check` asks for an
  estimate in days (#79).
* Changed: Antigravity takes the place of Gemini CLI, whose hooks no
  longer run; `--tools gemini` gives Antigravity's files (#79).
* Fixed: The OpenCode plugin runs in OpenCode 2 (#79).
* Added: `tools/build-kit.py --check` fails when a copy of the rules or
  the skills lags behind the template's (#79).
* Changed: `install.sh new`, `existing` and `auto` pull the newest kit
  first; taking a newer kit in a project stays the team's choice (#79).
* Changed: OTHER-MODELS.md and OUTROS-MODELOS.md cover local models and
  Claude Code on other providers (#79).
* Added: `docs/kit.toml` keeps the values a project was made with, and
  `scripts/update-kit.py` merges a newer kit into the project's files in
  three ways: a file the project fitted keeps its change, a conflict is
  marked and listed, a page the project deleted stays deleted; `--values`
  writes `docs/kit.toml` for a project made before 2.0.0 (S-087) (#80).
* Added: The checks of a project's language go in
  `scripts/project-checks.sh` and the workflows `project.yml` (the job
  `Project checks` on GitLab), and a rule of the project alone in the
  `project` block of `AGENTS.md`: an update of the kit keeps them, and
  `setup-github.sh` and `setup-gitea.sh` require their jobs (S-087) (#80).
* Changed: The owner's answers to the proposal of S8 are recorded: its
  order (D-059), the review sized by the change (D-060, which replaces
  D-044) and the guarantee kept in the service for a team (D-061) (#80).
* Changed: `scripts/check-prose.py` checks the prose of the pages a
  change touches, its pull request and its commits, in `check-all.sh`
  and the CI of GitHub, GitLab and Gitea; the skill `fix-prose` shows
  how to fix what it names, and takes the place of `humanizer`
  (S-090) (#81).
* Changed: The template's pages pass the prose check: no bold as a
  label, and shorter sentences where a page had too many long ones;
  the glossary forbids `maker` as the role (S-090) (#81).
* Added: Two profiles: `guided`, the default, adds the steps of
  `docs/guided.md` to every task, the team's steps among them;
  `frontier` runs on the rules alone. `init-project.sh --profile`, the
  installer's `--model` and `docs/profiles.tsv` choose it, and the
  state report repeats the steps (S-088, D-062) (#82).
* Changed: `AGENTS.md` of the template is shorter (7 KB, from 12 KB):
  it keeps every rule of a team, and the skills by moment, the ladder of
  the code and working lean moved to `docs/guided.md` (S-088) (#82).
* Added: `scripts/kit.py` runs the kit's scripts by a short name, and
  writes the records: `defer` a backlog row, `decide` a decision page
  and its index, `lesson` a row of the lessons, `done` the items done.
  Each takes the next id of the team, so two members on two branches
  never take the same one (S-089) (#83).
* Added: `scripts/check-evidence.py` fails when an item marked done has no
  test, parity document or capture that cites its id, and names the
  item's owner. It runs in `check-all.sh`, in the CI and in the state;
  the items done before it are listed once in
  `docs/inventory/legacy.txt` (S-091) (#84).
* Changed: on GitHub, the title and the description of each pull request
  are its HISTORY line and its project log entry. `scripts/history.py`
  copies them from main at a release and when a phase closes, so no pull
  request writes the records. `setup-github.sh` has a merge keep the
  description, and the state names a merge that lost it. On GitLab and
  Gitea the fragments stay (S-093) (#85).
* Changed: with the automatic review on, a small change of code goes to
  its pull request without a review on the computer first
  (`scripts/review.py classify`). A large change, a sensitive path, a
  dependency, a migration, a contract, the team and the rules still
  need it. The setup scripts turn it on with the token (S-092) (#86).
* Changed: in a project of one person with no remote, the pre-push hook
  runs `scripts/check-all.sh` and refuses a push while it fails; in a
  team it still only warns, and the service refuses. The user-level
  rules are shorter (S-094) (#87).
* Fixed: on GitLab and Gitea the automatic review fails when the pull
  request does not target the default branch, as on GitHub (B-055) (#88).
* Changed: the kit's own pages (README, LEIA-ME, the manuals and the
  landing page) pass the prose check of the template, and
  `tools/test-kit.sh` checks them (B-056) (#88).
* Fixed: an update of the kit merges against the commit the project was
  made from, which `docs/kit.toml` now names, instead of the first commit
  of its version (#89).
* Fixed: `check-evidence.py` counts a parity document or a capture named
  after its item with words after the id, warns when the project runs no
  test of its own, and reads each file once (#89).
* Fixed: on a page written before the prose check, a change fails a
  measure of the whole page only when it makes it worse (#89).
* Fixed: a value with a line break is refused by `init-project.sh` and
  `scripts/update-kit.py`, and `docs/kit.toml` waits for the leader like
  the rules (S-038) (#89).
* Fixed: `forge.py protect` saves the required checks before the
  protection of main, and the state report names a fast check that ran
  out of time (#89).
* Changed: phase S8 is closed (#89).
* Fixed: the forecast of a plan whose phases all ended is today, not
  today plus the whole estimate (#90).
* Changed: the README, LEIA-ME, the manuals, the guides and the landing
  page describe 2.0: what changed from 1.0, the review sized by the
  change, the profiles and the guarantees by place. They say the kit is a
  starting point and updating a project is optional, as in the original
  2.0.10; `update-from-template` runs when the owner asks, and
  `close-phase` names a newer kit in one line (#91).
* Changed: the version of S8 is 2.0.0, not 1.1.0, at the owner's choice;
  the template, the README, LEIA-ME and the landing page say so (D-063)
  (#92).

## Changes in 1.0.0 (2026-12-08)

* Added: The skill `release` folds the history under a version in a pull
  request alone, then tags the merged commit with who released it and
  who asked; it starts only on the owner's yes (S-037) (#68).
* Changed: The landing page and the guides are the Co-op kit's, in
  Portuguese and English, with a section and a guide for a team: start,
  join, agree, divide and see the work (S-079) (#69).
* Changed: README and LEIA-ME describe the kit as it is now, with a
  section on working as a team (#69).
* Added: A page of the install manual in both languages (`manual/`),
  built from INSTALACAO.md and INSTALL.md, so it never differs from them;
  the manuals point to the Co-op guides (S-079) (#69).
* Changed: A beginner can install from a tutorial: the one-line installer
  puts `coop-kit` on the PATH, asks a project name in the home folder,
  takes the system's language and time zone and asks plainer questions;
  the landing page starts with three steps and the guides install
  Homebrew on a Mac (S-084) (#70).
* Changed: The pilot and the run on real GitLab and Gitea servers are
  left to the community after 1.0.0; the manuals ask for reports in the
  issues (D-057) (#70).
* Changed: The picture a shared link of the site shows is the Co-op kit's,
  in Portuguese and English, made from `assets/social-preview.html`
  (#71).
* Added: The landing page is published at
  https://brahm.github.io/project-kit-co-op/ by the Dashboard workflow,
  with the dashboard under `dashboard/`; README and LEIA-ME speak of
  1.0.0 and point to the site and the issues (S-081) (#72).

## Changes in 0.8.0 (2026-12-08)

* Changed: The kit that runs this repository is updated to 0.8.0 (#67).
* Fixed: `tools/test-kit.sh` compares the date of the glossary with the
  day the project was made, so a run that crosses midnight passes (#66).
* Fixed: The review of GitLab and Gitea starts Claude with the user's
  settings only, from an empty home, so the hooks of a merge request's
  own `.claude/settings.json` never run beside the CI's tokens; it makes
  `.review` fresh before writing there, and a base branch without the
  review's scripts is not reviewed (S-032, S-033) (#66).
* Fixed: The GitLab docs, comments and `setup-gitlab.sh` say that a merge
  request running its own CI file can read the project's tokens, and ask
  a team to keep the file in another project (S-031) (#66).
* Changed: The CI's project access token on GitLab has the Developer
  role, and the Gitea checks give the token only what each job needs
  (#66).
* Added: `docs/parity.md` lists what a team gets on GitHub, GitLab and
  Gitea, and `tools/parity.py` checks it on a real project of each
  (S-056) (#65).
* Added: a project on Gitea gets `.gitea/workflows` with the checks, the
  agreement and the review from the base branch, and the dashboard as an
  artifact; `coop-kit gitea` (`scripts/setup-gitea.sh`) saves the
  review's secret and protects `main` (S-055) (#64).
* Changed: the review outside GitHub is `scripts/review-ci.sh`, which the
  GitLab job runs too (#64).
* Added: a project on GitLab gets `.gitlab-ci.yml` with the checks, the
  agreement, the automatic review and the dashboard, and
  `coop-kit gitlab` (`scripts/setup-gitlab.sh`) sets its tokens and
  protects `main` (S-054) (#63).
* Changed: the prompt and the schema of the automatic review are in
  `.opencodereview/`, read from the base branch on every service (#63).
* Added: `scripts/forge.py` talks to GitLab through `glab api` and to
  Gitea through its API, by `service` in `docs/team.toml` or the host of
  the remote, with the same answers as on GitHub (S-054, S-055) (#62).
* Added: `coop-kit migrate` takes a project of the original Project Kit
  to the Co-op kit on a branch `kit/migrate`: the kit's files replaced,
  the new ones added, the records converted, its history kept; the
  agent finishes it with `update-from-template` (S-078) (#61).
* Added: `docs/kit.md` has a table of what each agent gets (state, gate,
  sessions, the Second Brain nudge), which the kit's test checks against
  the files it writes (S-033) (#60).
* Changed: Pi's extension and OpenCode's plugin are tested in a team:
  they give the same state as `status.py`, the team's lines included
  (S-051) (#60).
* Added: The project instructions of a chat with no terminal give a
  member of a team their role: a change of the owner's part is a
  proposal written as a pull request, and the approval stays with the
  person on the service (S-053) (#60).
* Fixed: `check-records.py` refuses a kit version that goes back in
  `docs/kit.md` (S-032) (#60).
* Added: An update of the kit is one pull request alone, of the rules
  class; `check-records.py` refuses it beside other work (S-032) (#59).
* Added: The CI records the checks that failed in each merged pull
  request, and `status.py` asks for `capture-lesson` when one fails in
  three pull requests of the same agent in 30 days (S-061, D-053) (#59).
* Fixed: `setup-github.sh` stops on a project older than kit 0.2.0 and
  asks for the update of its kit first (B-020) (#59).
* Added: `mise.toml` pins Python, `gh` and `ocr` at the versions the CI
  uses, with an optional `.devcontainer/` that has the same (S-030)
  (#58).
* Added: A personal `AGENTS.local.md`, ignored by git, adds to the rules
  and never goes against them; `check-records.py` refuses a commit of it
  or of `.claude/settings.local.json` (S-031) (#58).
* Fixed: The review fingerprint also holds where each hunk stands in its
  function, so a reviewed line moved within one function is reviewed
  again, and the CI takes it from the base branch's `review.py print`
  (B-051, S-027) (#57).
* Fixed: A give-back or a distribution is refused while the pull request
  of the same one is open (B-050) (#57).
* Changed: The dashboard's Pages build keeps the openings of merged pull
  requests in the Actions cache (B-049) (#57).

## Changes in 0.7.0 (2026-12-08)

* Fixed: The CI checks the contract folders without running their tests,
  which need the project's dependencies; a change of only the owner or
  the consumers keeps a contract's version (S5 audit) (#56).
* Fixed: `forge.py approve --commit` refuses a pull request with new
  commits since the page showed it (S5 audit) (#56).
* Fixed: `review-peer-change` fetches the pull request by number, reads
  its text as data and never runs its code with the reviewer's login
  (S-025, S-026) (#56).
* Fixed: The review fingerprint, in `review.py` and the review workflow,
  joins the heading git names for each hunk, so the same lines moved to
  another function are reviewed again (B-047, S-024) (#55).
* Fixed: The local dashboard approves the commit the page showed, not
  the head at the click (`forge.py approve --commit`) (B-046, S-023)
  (#55).
* Changed: The pace keeps when each merged pull request was opened in
  the clone's git folder and asks the service once (B-048) (#55).
* Fixed: A second give-back or distribution the same day gets its own
  branch, the items done a week leave out the unfinished week, the
  Distribution headline compares work per day, and the claims read only
  the item branches not merged (B-045) (#55).
* Added: The skill `review-peer-change` and `forge.py review`: another
  member's pull request reviewed by the same rules and posted as a review
  that only comments (S-027) (#54).
* Changed: In a team, a teammate's agent of another provider gives the
  cross review when this machine cannot, and the pull request says which
  ran (S-052) (#54).
* Changed: Reports and interviews go to whoever asked, in the language
  `docs/team.toml` gives them; rule 24 and its copies say so (S-028)
  (#54).
* Added: `docs/contracts/`, one folder per contract with its version,
  owner, consumers and test, and `scripts/check-contracts.py` in
  `check-all.sh` and the CI (S-024) (#53).
* Added: The skill `change-contract`: expand, migrate, contract, each a
  pull request that breaks no consumer (S-025) (#53).
* Added: "Working in parallel" in `docs/engineering.md`: the patterns
  that keep fronts from colliding (S-026) (#53).

## Changes in 0.6.0 (2026-12-08)

* Fixed: `tools/test-kit.sh` parses every workflow as YAML, after the
  review workflow of #52 failed to load (L-006) (#52).
* Fixed: A pull request that gets its first class after it was opened
  starts the leader's time that day, as D-052 meant (S4 audit, S-014)
  (#52).
* Fixed: The pace of the team reads the merged pull requests in one
  search, and an item's claim from the opening of its pull request, for
  any way of merging (S4 audit) (#52).
* Fixed: `check-records.py` refuses a copy of history.tsv, snapshot.tsv
  or changes.tsv committed in `docs/dashboard` while the CI keeps them on
  kit-data (B-025) (#52).
* Fixed: A session keeps the member of its first turn: one question to
  the service a session, and a turn where it fails no longer counts the
  session twice (B-028) (#52).
* Fixed: The automatic review runs again on the same change when its last
  review blocked; `team.py remove` takes out a member written indented or
  in single quotes; the wait for agreement asks the service once less per
  pull request (B-043) (#52).
* Added: `dashboard.py --serve`, the dashboard on 127.0.0.1 with a token,
  where take, give back, distribute and approve are buttons that run the
  scripts as the person; `team.py give-back` and `suggest --propose` open
  their pull request from main in a worktree of their own (S-068) (#51).
* Added: In a team, Cost and trust shows the pace of the team, the load
  per person and the findings per agent (S-069) (#50).
* Changed: The leader's `response_days` count again from the push that
  brings a new class to a pull request (D-052, B-042) (#49).
* Added: In a team, the dashboard has a Distribution view: the agent's
  suggestion, the board of the phase by owner and the pages of drafts and
  proposals on the service (S-067, B-011) (#48).
* Added: In a team, the Today view of the dashboard shows "Now in the team",
  the Team sign and a "Who is looking" filter of "Your turn" (S-066) (#47).
* Fixed: `forge.py` reads the repository from the origin remote before it
  asks the service, which needs GraphQL (B-044) (#46).

## Changes in 0.5.0 (2026-12-08)

* Fixed: The records check waits while a pull request is a draft, so the
  draft of a claim passes, and runs at `ready_for_review` (S3 rehearsal)
  (#45).
* Changed: `team.py` names the login that is no member and suggests `git
  pull`, and `join-project` says that a new member accepts the invitation
  to the repository before their first push (S3 rehearsal) (#45).
* Fixed: `fragments.py log` keeps the links of a fragment working in the
  project log, one folder up (S3 close) (#45).
* Changed: `report-to-owner` gives a step in a service by its address or
  a command, not by a button's name (L-005) (#45).
* Fixed: A claim's branch is `item/id` in lower case, which the
  conventions of a pull request accept, and its draft says who asked
  (S3 audit) (#44).
* Fixed: A claim ends when its branch or its item reaches `main`, follows
  the owner a handover writes, is never given out again by `team.py
  suggest`, and refuses an item of a later phase (S3 audit) (#44).
* Fixed: `coop-kit member add` no longer saves the rules of a team before
  the pull request that adds the member is merged, which locked `main`
  (S3 audit) (#44).
* Fixed: A draft is never late and waits for nobody; the check runs
  again when it is ready for review (S3 audit) (#44).
* Fixed: The review's fingerprint covers every file the model reads, its
  inline Python imports nothing from the pull request, a handoff note is
  followed only from a member, and the names of branches reach the state
  only as handles and ids (S-018 to S-021) (#44).
* Changed: The automatic review keeps its last result, without running
  the model, while a push leaves the change as it was, as a merge of
  `main` does (B-021) (#43).
* Fixed: A proposal counts its wait from when it last asked for review,
  so a draft or a reopened pull request is not late at once (B-036) (#43).
* Fixed: The dashboard keeps the waiting proposals when the history of
  `main` stops in a shallow clone (B-039) (#43).
* Fixed: The records driver leaves to git licence lines both sides
  changed and text that is not UTF-8, keeps a cell with any line break,
  and no script writes through a link (B-032) (#43).
* Changed: The actions of the workflows are pinned to commits (B-037) (#43).
* Changed: Starting or ending a phase in `phases.tsv` waits for nobody;
  a phase added or removed is still the plan (B-041) (#43).
* Changed: The dashboard is also rebuilt each weekday morning, so the
  waiting proposals are at most a day old (B-041) (#43).
* Fixed: `setup-github.sh` says on its own when only the ruleset of
  `kit-data` was refused (B-041) (#43).
* Added: The skills `claim-work`, `handoff-work` and `sync-with-main`;
  `team.py claim ITEM` pushes the branch `item/ITEM`, so git refuses a
  second claim, and refuses an item of another owner, an open dependency
  or a claim above the limit (S-016, S-017, S-019) (#42).
* Added: `team.py away --until DATE` and `back`, a signal branch that
  `team.py suggest` and the state report read (S-065) (#42).
* Added: `scripts/overlap.py` names the branches that touch the same
  files or inventory rows (S-018) (#42).
* Added: In a team, the state report opens with the person's next item,
  then who is on what, who is away, stalled claims, the limit and the
  overlaps (S-020) (#42).
* Fixed: A claim installs the records merge driver in a clone where no
  session ran (B-027) (#42).
* Fixed: `ids.py check` no longer tells a branch stacked on another to
  renumber that branch's ids (B-029) (#42).
* Added: The skills `split-work` and `distribute-work`, and `team.py
  suggest`, which proposes who takes each open item of a phase by area,
  capacity and dependencies; moving an item that has an owner is the
  `plan` class (S-063, S-064) (#41).
* Added: `docs/working-agreements.md`: the size of a pull request, the
  time to review and the items in progress per person (S-021) (#41).
* Added: `coop-kit member add|remove|leader|payer LOGIN` changes the team
  in `docs/team.toml` and `.github/CODEOWNERS` for a pull request, asks
  whose account pays the automatic review when the second member joins,
  and protects `main` again when the team grows (S-049, S-034) (#40).
* Added: `coop-kit join` and the skill `join-project` prepare a
  collaborator and a machine for a team project without changing a file
  of it (S-029) (#40).
* Added: A member of `docs/team.toml` may declare `days_per_week` and
  `agent`, and `[review] paid_by` names whose account pays the review
  (D-050, S-065) (#40).
* Changed: `write-setup-wizard` separates the project's steps from each
  member's (S-035) (#40).
* Fixed: Logins are compared without their case where they decide an
  agreement, and two spellings of one handle are refused (B-038);
  `update` and `existing` refuse `--member` on a project with the kit
  (B-016) (#40).

## Changes in 0.4.0 (2026-12-08)

* Fixed: In a team, a pull request could rewrite the workflow of its own
  `Agreement` check. Code owner review now stays on, and `docs/team.toml`
  names a `deputy`, the second owner of the leader's files in
  `.github/CODEOWNERS` (D-049) (#39).
* Fixed: The `Agreement` check classes any change to a decision page, the
  plugins of OpenCode and Pi and `docs/review.md`, compares paths without
  their case, runs again when the base of a pull request changes, and
  passes every class in a team of one, whoever opened the pull request (#39).
* Fixed: The review fingerprint keeps whitespace (`git patch-id
  --verbatim`), so a line indented after the review needs a new one (#39).
* Fixed: A team file that does not load no longer blanks the state report;
  hand-written CODEOWNERS lines come before the generated ones, so they
  cannot take the leader's files; a state line in a decision title no
  longer hides a proposal (#39).
* Fixed: The review fingerprint is the `git patch-id` of the diff with
  its context, so an added line moved in its file needs a new review
  (B-026) (#38).
* Fixed: `fragments.py history` releases a version whose section is
  still marked (unreleased) instead of refusing it (B-031) (#38).
* Fixed: `setup-github.sh` checks the team with the kit's `team.py`;
  `install.sh` filters control characters out of a leader's name;
  `team.py codeowners --write` keeps the lines written by hand and
  leaves out notes of an unknown owner or an odd path; the workflows
  that write pin their actions by commit (B-033) (#38).
* Added: In a team, `status.py` lists what was agreed on main since the
  last session or the base of the branch, with what it touches of the
  branch, and the proposals that wait for the member or that they wait
  on (#37).
* Added: In a team, the dashboard shows each proposal waiting for
  agreement in Your turn, and the risk of stalled proposals with the
  median wait per class (#37).
* Added: The skill `propose-change`, and a team section in rule 3: in a
  team the owner's part is decided by the approval of the pull request,
  and a change of scope above `proposal_days` goes first as a proposal
  of records only (#36).
* Changed: Past `response_days` without the leader's answer, the term
  beside `leader` in a policy counts the others but the leader, and the
  `Agreement` check says whom to ask (D-048) (#36).
* Added: In a team, the `Agreement` check keeps a comment on the pull
  request with each class, who must agree and the assumed decisions
  that approving confirms (#35).
* Added: After a merge of an agreed change, the open pull requests that
  change the same files get a comment and the label `needs-sync`, which
  comes off when they bring `main` in (`propagation.yml`) (#35).
* Added: The `Agreement` check: `scripts/agreement.py` classes a pull
  request by its diff (scope, decision, assumed, plan, architecture,
  rules, review account, dependency) and fails while the approvals do
  not hold the policy of `docs/team.toml`, read from the base branch;
  `setup-github.sh` makes it required (#34).
* Changed: In a team, an approval is dismissed by a later push; the
  required checks count only when GitHub Actions reports them; the
  automatic review reads its instructions from the base branch (#34).
* Fixed: `setup-github.sh` failed on a personal repository, where GitHub
  takes no app as the bypass of a ruleset: there the ruleset of
  `kit-data` blocks deletion and force pushes, and the full one is kept
  for organizations (#32).
* Changed: This repository's `kit-data` is guarded by its ruleset, and
  the security lead it answered is closed (#33).

## Changes in 0.3.0 (2026-12-08)

* Added: `setup-github.sh` also saves the ruleset `coop-kit: kit-data`,
  so that only GitHub Actions and the repository's admins write the
  branch of the dashboard's history (#31).
* Fixed: The job `record` of `checks.yml` failed from the second merge
  on, when `snapshot.tsv` was only on `kit-data`; `records.py migrate`
  stops on a decision row it cannot read instead of losing it, and
  writes the pages that are missing when some exist (#31).
* Changed: `close-task-set` runs `scripts/check-pr.py` before a pull
  request is opened, the check the CI runs on its commits (#31).
* Added: `python3 scripts/records.py migrate` converts, once, the
  records of a project made with an older kit or the original Project
  Kit: the new columns, one page per decision from the table and the
  log, the sessions per person and the dashboard's history on `kit-data`
  (#30).
* Added: A note of the Second Brain can name its `Owner`;
  `team.py codeowners` gives the owner its line in `.github/CODEOWNERS`,
  so a change by someone else waits for their review, and `brain.py
  check` refuses an owner outside the team or missing from CODEOWNERS
  (#28).
* Changed: Sessions are recorded in a file per member,
  `docs/dashboard/sessions/HANDLE.tsv`, which the dashboard adds up, and
  `record_sessions = false` in `docs/team.toml` turns the record off
  (#27).
* Changed: Each row of the scope ledger names the items it changed
  (`+F-008 -F-006`) and its branch; `check-records.py` fails when an item
  entered or left the scope and the change's rows do not name it, which
  catches a swap that keeps the count (#26).
* Added: The inventory says who does each item (`owner`) and what it
  waits for (`depends`); `check-records.py` refuses an owner outside the
  team, a dependency on a missing item and a circle of dependencies
  (#25).
* Changed: git joins the record TSVs of two branches row by row, by
  their id, with the driver `scripts/records.py` that `status.py` sets up
  in each clone: a row both changed alike comes out once, and two
  different changes of a row are a conflict. Each backlog row names its
  `owner`, a member of the team or `-` (#24).
* Changed: A pull request writes its HISTORY lines in a file of
  `changes/` and its project log entry in a file of `docs/log/`, so two
  pull requests open at once never conflict on them.
  `scripts/fragments.py` checks them, folds the log entries into the
  timeline when a phase closes and the HISTORY lines into a release
  (#23).
* Changed: No pull request records the dashboard any more: after each
  merge into `main`, the job `record` of `checks.yml` records it on the
  branch `kit-data`, which only the CI writes, and `dashboard.py` reads
  the history from there. `check-records.py` no longer asks for
  `--record`, and the first `--scope` of a project says where its scope
  starts (#22).
* Changed: Each decision is a page of its own in `docs/decisions/`, with
  who proposed it, its pull request, its reason and its consequences;
  `docs/decisions.md` is its index, written by `scripts/decisions.py`
  and checked in `check-all.sh` and the CI (#21).
* Added: `scripts/ids.py` gives the next free id of a record looking at
  `main` and the branches of the open pull requests, names an id another
  branch also took, and renumbers a row with its citations; the skills
  that add a row use it (#20).

## Changes in 0.2.0 (2026-12-08)

* Removed: `docs/team.toml` holds no contact of a person: the optional
  `email` of a member is gone, and `team.py check` refuses any field but
  the handle, the language and the time zone (#19).
* Fixed: Taking `main` into a pull request no longer loses its code
  review: the fingerprint of a change leaves out the context, the hashes
  and the line numbers that a merge moves (#19).
* Fixed: The checks run again when the description of a pull request is
  edited, and `close-task-set` tells the agent to start it with
  `Requested-by` and `Agent` (#19).
* Fixed: `init-project.sh` takes the leader from the login `gh` is signed
  in as before the owner of the repository, as the installer does (#19).
* Fixed: `install.sh detect` reads `docs/team.toml` as data and runs no
  script of the folder it looks at, and `setup-github.sh` passes the
  token only through the kit's own `forge.py` (#19).
* Fixed: `install.sh new` run again after a failed `--member` adds the
  member, and `team.py add` skips a member already in the team (#19).
* Changed: The kit that runs this repository is updated to the template
  of 0.2.0, with a team of one, its leader Brahm (#19).
* Added: Text files are LF in every checkout (`.gitattributes`), and
  `check-docs.py` names a copy of the skills of `.agents` or `.pi` that
  lags behind `.claude/skills`, or a link that a clone made without links
  on Windows turned into a file, with the command that fixes it (#18).
* Fixed: `install.sh existing` no longer writes through a link of the
  repository that leads outside it, such as `.claude` pointing to the
  user's own `~/.claude`, which put the kit's permissions and hooks in
  the settings of the user (#17).
* Added: The kit's test suite has a team scenario: two people clone one
  local remote, their pull requests both write the records, the second
  takes `main` in without a conflict, and the approval of the leader on
  a fake service satisfies the agreement, with no network (#16).
* Added: A pull request starts with `Requested-by: LOGIN` and `Agent:
  NAME`, and the CI checks them with its branch and the subjects of its
  commits (`scripts/check-pr.py`, `CONTRIBUTING.md`) (#15).
* Added: The installer knows the team: `--leader` and `--member` write
  `docs/team.toml`, `detect` shows a line `Team:`, and a team of two or
  more is warned when nothing stops a merge without another person's
  approval. The leader is the login `gh` is signed in as, not the owner
  of the repository, which may be an organisation (#14).
* Added: The protection of `main` follows the size of the team in
  `docs/team.toml`: alone as before; from two members on,
  `setup-github.sh` asks for the approval of another person, on a branch
  up to date with `main`, with no bypass (#13).
* Added: The checks of a pull request fail when its code has no review
  recorded, or one left a critical or high finding open
  (`review.py check --strict`); they also check the team, the security
  register and the Second Brain, as `check-all.sh` does (#12).
* Added: `docs/team.toml`, who is in the project, who leads it and who
  agrees to each class of change, and `scripts/team.py`, which checks
  it, says who the collaborator of a session is and who must agree, and
  writes `.github/CODEOWNERS` with the leader. `init-project.sh` takes
  `--leader`; the owner of the rules is the leader (#11).
* Added: `scripts/forge.py`, the one place where the scripts talk to the
  repository service: the recent pull requests, who approves one, the
  comments of the CI, a secret and the protection of `main`. GitHub is
  its only backend so far; `dashboard.py`, `review.py` and
  `setup-github.sh` go through it (#10).
* Changed: The kit that runs this repository is updated to the template
  of 0.1.0 (#9).

## Changes in 0.1.0 (2026-12-07)

* Changed: Project Kit Co-op is a fork of the original at 1.23.1: its
  files are its own, and it no longer takes the original's versions. The
  version moves one minor step per phase; K0 closes as 0.1.0 (#8).
* Fixed: `coop-kit github` also refuses a project of the original, and
  the test suite tries the refusal on every command and refuses a line of
  the product that names the original's command, variables or markers
  without saying so (#8).
* Changed: The kit stands on version 1.23.1 of the original, whose
  installer leaves a project of the Co-op kit as it is; with the Co-op
  installer leaving a project of the original alone, neither kit goes
  over the other (#7).
* Changed: The kit stands on version 1.23.0 of the original, taken by
  the routine of `docs/upstream.md`: two pull requests open at once no
  longer leave wrong totals in the records, and git keeps the rows of
  both (#6).
* Changed: The README, the LEIA-ME and the manuals present Project Kit
  Co-op: what it is, who it is for, when the original is the better
  choice, and what happens in a project of the original. The guides
  point to the original's site until the Co-op kit has its own (#5).
* Fixed: The automatic review of this repository's pull requests reads
  the project's own decisions, review page and scripts, not the
  template's, whose decision log is empty (#4).
* Changed: The kit is named Project Kit Co-op and starts at version
  0.1.0, and `docs/kit.md` of a project says which version of the
  original it stands on. It installs beside the original with its own
  command (`coop-kit`), folder (`~/.coop-kit`), variables (`COOP_KIT_*`)
  and markers; next to the original's, the rules for the user are
  written once, and the installer leaves a project of the original as
  it is (#3).
* Changed: The licence of the project's own files is MIT, the same as
  the original's (D-037); they said Apache-2.0, the template's default.
  The skills adapted from other projects keep their licences (#2).
* Added: The source of Project Kit 1.22.0, imported on the branch
  `upstream/project-kit` in the form of the original: the template,
  the installer, the user-level rules, the desktop files, the tools,
  the site and the manuals. The text of the manuals still describes the
  original until phase K0 ends (#1).
* Changed: The project became Project Kit Co-op, a kit of its own made
  from Project Kit 1.22.0 and no longer a team mode of the original. The
  plan (docs/plan.md) gained the base of the kit, both kits on one
  machine, the routine to follow the original and the migration of a
  project from the original. The inventory went from 65 to 76 items, in
  nine phases.
* Changed: The repository is now in English, with `LEIA-ME.md` as the
  Portuguese version of the README. The plan, the inventory, the
  decisions and the log were translated.
* Changed: The plan was read again by the purpose of the version for
  teams, dividing a large project among several collaborators, each on
  their own account. The division and the distribution of the work, the
  capacity of each collaborator and the team dashboard came in; the form
  of the dashboard was chosen on a clickable prototype in the branch
  `prototype/painel-do-time`. The inventory went from 57 to 65 items, in
  eight phases.
* Changed: The plan was redone on version 1.22.0: the team starts with
  one collaborator and grows, a change of scope is propagated and needs
  the agreement of the leader or of the others, and GitLab and Gitea
  come in as repository services beside GitHub. The inventory went from
  37 to 57 items, in seven phases.
* Changed: The installed kit was updated from version 1.17.0 to 1.22.0:
  new dashboard, record of changes of scope, optional code graph,
  optional cross review and extensions for Pi and OpenCode.
* Fixed: The text of the MIT licence, used by the skills from outside,
  was missing in `LICENSES/` and the REUSE check of the CI failed.

* Added: Project Kit 1.17.0, with the rules, the skeleton of the
  documentation, the backlog register and the progress dashboard.
* Added: The analysis of what changes for teams, the inventory and the
  roadmap in six phases.
## Changes in 1.23.1 (2026-12-07)

* Fixed: The installer leaves a project of Project Kit Co-op, the kit
  for a team made from this one, as it is. It offered to update it with
  this kit's template; now `new`, `existing` and `update` refuse it, and
  `detect` says the Co-op kit stays.

## Changes in 1.23.0 (2026-12-07)

* Fixed: Two pull requests open at the same time no longer leave wrong
  totals in the records. `docs/dashboard/scope.tsv` stores, in a column
  `items`, where the scope started and then the items each change adds
  or cuts, and `scripts/dashboard.py` works the total out; a file of
  1.22.0, which stored the total, is read and rewritten at the next
  `--record`. `snapshot.tsv` is written once, at the first record, and
  the status at the last record is it plus `changes.tsv`. Two branches
  that recorded the same day leave one row in `history.tsv`.
* Added: `.gitattributes` has git keep the rows of both branches
  (`merge=union`) in the records and registers every set of tasks
  writes: `HISTORY.md`, the project log, the decisions, the lessons,
  the backlog, the inventory, the security register and the logs of the
  dashboard. A row both changed, or an id both took, is named by the
  checks; `scripts/check-docs.py` now also refuses a lesson id used
  twice. `close-task-set` says what to do when the main branch moved
  while the pull request was open. `install.sh existing` adds the lines
  of `.gitattributes` to a project's own. A project updating takes
  `.gitattributes`, `scripts/dashboard.py`, `scripts/check-docs.py`,
  the skill `close-task-set` and `docs/dashboard/README.md`.
* Changed: The kit's own `HISTORY.md` joins the same way, and
  `tools/test-kit.sh` fails when two pull requests took the same
  version; the one merged second takes the next.

## Changes in 1.22.0 (2026-12-07)

* Added: The kit runs on other models. `OTHER-MODELS.md` and
  `OUTROS-MODELOS.md` show each way, with what it leaves out: Claude Code
  pointed to OpenRouter, DeepSeek, Z.ai (GLM), Kimi or MiniMax by
  `ANTHROPIC_BASE_URL`, Claude Code on a local model (`ollama launch
  claude`), Pi and OpenCode with any provider or a local model, and
  Codex with Ollama. `docs/kit.md` has a section, "Other models".
* Added: Pi and OpenCode get the state at the start of a session and the
  gate that refuses a pull request without a code review, as Claude
  Code's hooks do: `.pi/extensions/project-kit.js` (loaded once the maker
  trusts the project) and `.opencode/plugins/project-kit.js`.
  `init-project.sh --tools` takes `opencode`, and `all` includes it. A
  project updating takes both files, and the rows of `docs/kit.md` that
  name them.
* Changed: `scripts/review.py cross` leaves the addresses and keys of
  other providers out of the reviewer's environment, so the second
  opinion always comes from Claude or Codex on their own plans; Codex is
  run with `model_provider="openai"`. Claude Code pointed to another
  provider is not taken for Claude, so Claude reviews its changes first.
* Changed: `install.sh detect` prints a line `Models:` when Claude Code
  is pointed to another provider or to a model on the maker's computer,
  and checks the sign-ins of the cross review without those variables.
  `install.sh user --tools opencode` installs the rules for OpenCode when
  it does not already read Claude Code's.
* Added: The landing page has a page of guides, in both languages
  (`site/guias/`, `site/en/guides/`): a tutorial for each way of setting
  the kit up (Claude Code, the desktop apps and the cloud, Codex and the
  other agents, GitHub, the cross review, other models and local AI) and
  guides to using it, with the commands to copy, animated terminals and
  conversations, and an illustration of each screen where the maker
  acts. The landing page, `README.md` and `LEIA-ME.md` link it.

## Changes in 1.21.1 (2026-12-07)

* Added: `INSTALL.md` and `INSTALACAO.md` have a section, "Preparing for
  the cross review", that prepares the maker's computer once: install
  Claude Code and Codex, sign each in with its plan (`claude auth login`,
  `codex login` with ChatGPT), check with `agent-kit detect`, and turn
  the cross review on. `INSTALL-AGENT.md` follows it.
* Changed: `install.sh detect` checks the sign-in of each CLI, not only
  that it is installed: `Cross review: ready`, or `not ready` with what
  is missing. The installer asks about the cross review only when both
  are ready.
* Changed: `scripts/review.py cross` checks the reviewer's sign-in
  before it runs, and refuses a Codex signed in with an API key, which
  bills by use. A project updating takes `scripts/review.py` and the
  section "The cross review" of `docs/kit.md`.
* Changed: `README.md`, `LEIA-ME.md` and the landing page, in both
  languages, present the cross review beside the two reviews of every
  pull request, and link the preparation. The landing page's audience
  card names the plans whose agents the kit works with on a
  subscription: Claude Pro or Max, ChatGPT Plus or Pro (Codex) and
  GitHub Copilot Pro or Pro+ (Copilot CLI). Desk, the kit's inspiration,
  links to its landing page.

## Changes in 1.21.0 (2026-12-07)

* Added: The cross review, optional and off by default. With
  `cross_review = true` in the new `docs/review.toml`, step 4 of
  `open-code-review` runs `python3 scripts/review.py cross`: the CLI of
  the provider the agent is not (Codex for Claude Code, Claude Code for
  any other agent) reviews the same plan read-only, with the maker's own
  plan and never an API key, and its findings go to `.review/cross.json`
  for the agent to check like its own. Where the other CLI is missing or
  not signed in, as in a cloud thread, it exits 3 and the review goes on
  without it. The record names it (`ocr+codex`). The automatic review in
  CI stays on Claude. A project updating takes `scripts/review.py`, the
  skill, `docs/review.md`, the section "The cross review" of
  `docs/kit.md`, and `docs/review.toml` once.
* Added: `install.sh --cross-review on|off`, also with `update`. Without
  it, the installer asks only on a computer where `claude` and `codex`
  are both installed, and `detect` says whether the cross review can run
  where it is. `INSTALL-AGENT.md` asks the maker when it can.

## Changes in 1.20.4 (2026-12-07)

* Changed: The kit's description says what a harness and grounding are
  and how the kit combines them: the hooks, the gate of the code review,
  the checks, the CI and the fixed steps of the skills govern how the
  agent works, and the state, the Second Brain, the records, the code
  graph and the references tie what it does to sources it can check.
  Where no hooks run, what remains is mostly the grounding. `README.md`
  and `LEIA-ME.md` have a section on it, `INSTALL.md` and `INSTALACAO.md`
  a paragraph, `docs/kit.md` a subsection under "How the pieces fit" (a
  project updating takes it), and the landing page, in both languages,
  a section after the layers of the kit.

## Changes in 1.20.3 (2026-12-07)

* Changed: The table "Outside skills in this project" of `docs/kit.md`
  lists `ponytail-audit`, `ponytail-debt` and `open-code-review`, which
  were missing, and says that each outside skill keeps its `LICENSE.txt`
  and where `LICENSES/` and `REUSE.toml` record them. A project updating
  takes that section.
* Changed: The landing page, in both languages, says under the credits
  how the kit and its adapted skills are licensed.

## Changes in 1.20.2 (2026-12-07)

* Fixed: `LICENSES/MIT.txt` is in the template. The skills adapted from
  ponytail, humanizer, security-audit and mattpocock/skills are under
  MIT, and only the Apache 2.0 text was there, so `reuse lint` failed in
  a project made without network, where `reuse download --all` cannot
  fetch it. `REUSE.toml` gives ponytail and open-code-review the
  copyright lines of their own licence files.
* Fixed: Every skill adapted from another project keeps its licence file
  beside it, as `docs/kit.md` asks of a skill from outside: ponytail-audit,
  ponytail-debt, interview-owner, build-prototype, diagnose-bug,
  write-setup-wizard, open-code-review and security-review get the
  `LICENSE.txt` of their source, so the notice travels with the folder
  and with its zip in `desktop/claude-skills/`. A project updating takes
  `LICENSES/MIT.txt`, `REUSE.toml` and the `LICENSE.txt` of those skills.

## Changes in 1.20.1 (2026-12-07)

* Changed: The kit's pages follow versions 1.19.0 and 1.20.0. `README.md`
  and `LEIA-ME.md` name OpenCode, the cloud and Claude Projects among the
  places where the kit works, show what `agent-kit detect` prints, say
  what a remote outside GitHub gets, name `web_fonts` and credit
  Graphify. `LEIA-ME.md` also gets the table of who the kit is for, the
  rows of `install.sh` with no command and of `detect`, and the credits
  of Google's article and of claude-code-action.
* Changed: `INSTALL.md` and `INSTALACAO.md` have a section, "What the
  installer finds", with the output of `detect` and what the installer
  does in each case; `INSTALL-AGENT.md` names Cowork; and
  `desktop/project-instructions.md` says that the install prompt fills it
  in.
* Changed: The landing page shows the installer that finds where it runs
  (`agent-kit` with no command, `--no-git`, a remote outside GitHub), the
  code graph beside the Second Brain, and Graphify in the credits.
* Changed: `docs/inventory/README.md` says that a row entering or leaving
  the scope gets its line in the scope ledger. A project updating takes
  that page.

## Changes in 1.20.0 (2026-12-07)

* Added: The code graph, `scripts/code-graph.sh`. With `uv` on the
  machine, `explain NAME`, `path A B` and `query WORDS` ask a graph of the
  code built by Graphify (`graphifyy` 0.9.127, run through `uvx`, from the
  code alone, with no model and no service) instead of reading files one
  by one; `update` rebuilds it. It lives in `graphify-out/`, which is
  ignored by git and by the checks, and each session rebuilds it; there is
  no hook and nothing to install in the project. Without `uv` it says so
  and the agent reads the code. `plan-task-set`, `diagnose-bug` and
  `open-code-review` name it, `docs/kit.md` explains it, and
  `docs/brain/README.md` says that the Second Brain, not the graph, is
  the memory. A project updating takes the script, the line of
  `.gitignore`, the permission of `.claude/settings.json` and the three
  skills.
* Added: The installer finds where it runs. `install.sh auto` (what
  `agent-kit` does with no command, at a terminal) and `install.sh
  detect` find the agent (Claude Code, the Code tab of the Claude app, a
  Claude Project thread, Cowork, Codex, Gemini CLI, Cursor, Copilot, Pi,
  OpenCode), whether it runs on the maker's computer or in the cloud, the
  folder or repository (in the cloud, the repository cloned there or the
  Project's files), git and the host of its remote, and the GitHub
  sign-in; they say the plan and ask only what cannot be found out.
  `--no-git` installs the files without a repository, for a Claude
  Project with none or a folder kept without git. A remote on GitLab,
  Gitea or another host gets everything but the GitHub part.
  `INSTALL-AGENT.md` runs `detect` and `auto`, and a chat with no shell
  gets the kit's Project instructions filled in.

## Changes in 1.19.0 (2026-12-07)

* Changed: The dashboard is a new page, made for a maker who does not
  read code. It has three views. "Today" says in one sentence how the
  project is, shows the deadline, the scope, the cost and the trust, what
  the agent is doing now (the item in progress and where it stands, the
  one finished before it and the one that follows), what waits for the
  maker, each point with a sentence to paste to the agent, and the work
  done and to come. "Scope and decisions" quotes `docs/goals.md`, maps
  every item under its phase and lists each change of the scope with its
  price. "Cost and trust" shows the tokens per week and per item, what is
  left to spend, the tests, the code review, security and the risks the
  records show. The page opens light and has a dark theme. `scheme` in
  `config.toml` is no longer read, and `web_fonts = false` uses the fonts
  of the system instead of Google Fonts.
* Added: The scope ledger, `docs/dashboard/scope.tsv`. `python3
  scripts/dashboard.py --scope "what changed and why" [--decision D-nnn]
  [--days N]` records a change of scope with its decision, the days it
  adds or saves, an estimate in tokens and who proposed it. `--check` and
  `--record` stop while the inventory and the ledger disagree, and
  `scripts/status.py` says so when a session starts. `record-decision`,
  `plan-task-set` and `close-task-set` name the command. A project
  updating from the template gets its past changes of scope from
  `history.tsv`, without their reasons, and its next `--record` writes
  the file.
* Added: `scripts/sessions.py` records where the tokens of a Claude Code
  session went: building, checking and fixing, in three new columns of
  `sessions.tsv`. Older rows and Codex sessions stay out of the split.
* Fixed: `scripts/sessions.py` did not load on Python 3.11, which the kit
  supports: an f-string held a backslash.
* Changed: The landing page shows the new dashboard.

## Changes in 1.18.0 (2026-12-02)

* Changed: The dashboard shows by default what the agent's tokens would
  cost at API prices, next to the tokens: in their card and under the
  tokens of each session. The page says it is an API-equivalent value
  that Pro and Max plans do not bill, and leaves out sessions without a
  price (Codex). `show_cost = false` in `config.toml` hides it; a project
  updating from the template sets it to `true` or removes the line to
  see it.

## Changes in 1.17.1 (2026-12-02)

* Added: The kit has an icon, the two bricks of the logo without their
  words (`assets/project-kit-icon.svg` and a 512 px PNG), and the landing
  page uses it as its favicon: SVG, ICO (16, 32 and 48 px), a 96 px PNG
  and a 180 px Apple touch icon.
* Added: `assets/social-preview.png`, the 1280 by 640 image that GitHub
  shows when a link to the repository is shared, in the look of the
  landing page. The maker uploads it in Settings, General, Social
  preview. The landing page shares the same picture, in Portuguese on its
  Portuguese page and in English on the English one. The template is
  unchanged.

## Changes in 1.17.0 (2026-12-02)

* Changed: The dashboard takes the look of ponytail's board: a side menu
  of its blocks, dark by default with a light theme, big numbers in cards
  with a soft gradient and a sparkline, area charts of progress and agent
  time, and a hex map of the agent's activity. It keeps its type, its big
  numbers and every metric of ponytail, and shows what needs the maker
  first. `scheme` in `config.toml` picks `vivid` (the default) or
  `neutral` accents.
* Changed: The landing page shows the new dashboard, light on the light
  page and dark on the dark one.

## Changes in 1.16.0 (2026-12-02)

* Changed: Comments are written so that a person and an agent understand
  a file on its own: a short header per source file (what it is for and
  where it fits), a short contract on each public or exported item (what
  it does, inputs and output, errors, side effects), and inside a body
  only the why the code cannot show. None repeats the code. This is the
  maker's decision and overrides ponytail's "only the why, in one line"
  of 1.6.0. `CONTRIBUTING.md`, rule 12 of `AGENTS.md`,
  `docs/writing-style.md`, `docs/goals.md` and the review checklist of
  `docs/review.md` (a missing header or contract, or a comment that
  repeats the code, is a low documentation finding) say so.

## Changes in 1.15.4 (2026-12-02)

* Changed: The landing page's hero shows both ways to install at once:
  the curl command, and below it the prompt to paste into an agent, in
  place of two tabs. The template is unchanged.

## Changes in 1.15.3 (2026-12-02)

* Changed: The landing page's footer is aligned to the left, on the
  margin of the menu, and its language link reads "English version" or
  "Versão em português", on the line of the creator, whose name links
  to wagnerbrahm.com.br. The template is unchanged.

## Changes in 1.15.2 (2026-12-02)

* Changed: On the landing page, the theme button sits in the menu as one
  more item, an SVG sun or moon in the colour of the links, and the
  language link moved to the footer. The footer no longer gives the date
  and the number of the version. The dividers lose their numbers (01,
  02), which belonged to the presentation's agenda.
* Changed: The landing page shows the install prompt for an agent as an
  equal choice beside the `curl` line: in tabs on the cover, side by side
  in the install section, and in step 1 of "Get started". The template is
  unchanged.

## Changes in 1.15.1 (2026-12-02)

* Changed: The prompt that installs the kit works in any supported agent
  (Claude Code, Codex, Gemini CLI, Copilot, Cursor and Pi, in a terminal
  or a desktop app), for a new project, a project under way and an
  update. The agent reads `INSTALL-AGENT.md` from its address, fetches the
  kit into `~/.agent-kit` with `install.sh` (so the maker also gets the
  command `agent-kit`), and first checks where it runs: on Windows it
  works through WSL or asks for `wsl --install`, in a chat with no
  terminal it names an agent to open instead, and in a sandbox it leaves
  the GitHub part to the maker. `README.md`, `LEIA-ME.md`, `INSTALL.md`
  and `INSTALACAO.md` give the new prompt, and `tools/test-kit.sh` checks
  that they point to the procedure. The template is unchanged.

## Changes in 1.15.0 (2026-12-02)

* Added: The landing page in English (`site/en/index.html`, published at
  `/en/`). A browser in any kind of Portuguese gets the Portuguese page and
  any other the English one; a link in the menu switches, and the choice is
  kept.
* Added: A dark theme for the landing page, which follows the visitor's
  system until they choose one with the button in the menu.
* Added: The landing page offers, beside the `curl` line, a prompt to paste
  into an agent that installs the kit by `INSTALL-AGENT.md`. Its footer
  is centred, links to wagnerbrahm.com.br, and no longer lists the
  repository's documents or the commit the page was built from. The
  template is unchanged.

## Changes in 1.14.1 (2026-12-02)

* Changed: The green Kit brick of the logo (`assets/project-kit-logo.svg`)
  has its three studs, two of them under the blue Project brick, so that
  the landing page's opening animation drops Project onto studs it fits.
  The logo looks the same at rest.

## Changes in 1.14.0 (2026-12-02)

* Added: The kit's landing page, made from its presentation, at
  <https://brahm.github.io/project-kit/>: the same bricks, colours and
  fonts (Figtree and JetBrains Mono, under the OFL), in Brazilian
  Portuguese, with animations that stop when the visitor asks for reduced
  motion. `tools/build-site.py` builds it from `site/` and reads the
  version from `HISTORY.md`, the skills from the template and their groups
  from the table of `README.md`, and the credits from `README.md`;
  `.github/workflows/site.yml` publishes it with GitHub Pages on every
  push to `main`, and `tools/test-kit.sh` builds it. The template is
  unchanged.

## Changes in 1.13.1 (2026-12-02)

* Changed: The credits of `README.md`, `LEIA-ME.md` and the dashboard's
  footer give the full name of the kit's creator, Wagner Brahm.

## Changes in 1.13.0 (2026-12-02)

* Added: The skill `humanizer`, from [blader/humanizer](https://github.com/blader/humanizer)
  by Siqi Chen (version 4.0.0, MIT licence, its text kept as written with
  its licence). It runs by itself as the last pass on every piece of
  prose an agent writes, before it is committed or sent: pages, README,
  HISTORY lines, the project log, commit messages, pull request
  descriptions and reports. Its section "In this kit" says what it never
  edits (code, ids, records, the owner's words), that
  `docs/writing-style.md` wins where the two differ, and how it applies
  to reports in another language. Rule 2 of `AGENTS.md`,
  `report-to-owner`, `close-task-set`, `docs/writing-style.md`,
  `docs/review.md` (a low `documentation` finding for a sign of AI
  writing), `user-level/AGENTS.global.md` and
  `desktop/project-instructions.md` name it.
* Changed: `docs/writing-style.md` forbids dashes as connectors, not
  only dash chains, writes ranges as "20 to 40", and keeps bold for the
  name of an item.
* Changed: The kit's own pages went through `humanizer`: `README.md`,
  `LEIA-ME.md`, `INSTALACAO.md`, `TEMPLATE.md` and `AGENTS.md` of the
  template lose their slogan headings, split contrasts and closers.
  `LEIA-ME.md` and `INSTALACAO.md` call the person who uses the kit the
  maker, and `LEIA-ME.md` counts 22 skills (it still said fifteen).
* Added: The credits of `README.md`, `LEIA-ME.md` and the dashboard's
  footer name Brahm, who conceived the kit and wrote its core set of
  rules, and humanizer.

## Changes in 1.12.2 (2026-12-02)

* Changed: `README.md` is rewritten from the kit's presentation, under its
  name, Project Kit, with its logo (`assets/project-kit-logo.svg`, and a
  PNG of 960 pixels): who it is for (hobbyists who do not code, solo
  developers, Claude Pro and Max plans), why, how it is built, four
  examples, the cycle of a task, the 21 skills by moment, what keeps the
  quality, what it costs on a plan, the agents it works with, and the
  credits, now with Google's "Agent distraction" and Anthropic's
  claude-code-action. The English pages of the kit (`README.md`,
  `INSTALL.md`, `INSTALL-AGENT.md`, `project-template/TEMPLATE.md`) call
  the person who uses the kit the maker. The rules, the skills and the
  `docs/` of the template are unchanged.

## Changes in 1.12.1 (2026-12-02)

* Changed: The kit's repository is now github.com/brahm/project-kit (it was
  github.com/brahm/project-template; GitHub still redirects the old
  address). `install.sh`, the install pages, `README.md`, `LEIA-ME.md`
  and the template address in `docs/kit.md` name the new one. The folder
  `project-template/` keeps its name. A project made from an older kit
  can change the address in its own `docs/kit.md`.

## Changes in 1.12.0 (2026-12-02)

* Changed: `build-prototype` is the one skill that asks before it runs (#18).
  At its moment the agent proposes the prototype with an estimate, as
  ranges of agent time and tokens, of the prototype and of building the
  item for real (from `docs/dashboard/sessions.tsv` when it has sessions
  of a similar size), and recommends one; a "no" is recorded as a
  decision and the full development goes on. Rule 2 of `AGENTS.md`, the
  skills that call it, and the default in `user-level/owner-defaults.md`
  ("ask me first", or "build them without asking", or "none") say so.

## Changes in 1.11.0 (2026-12-02)

* Changed: Every skill runs by itself, without the agent asking first (#17).
  `build-prototype` is no longer offered and waited on: at the end of
  `start-project`, and in `specify-work` when the open question is how
  something looks or behaves, the agent builds the prototype, says in one
  line that it uses some of the plan's quota, and keeps working. It makes
  three variants by default, and none when a reference, a decision or a
  screen the owner has seen already answers. A line of
  `user-level/owner-defaults.md` (or a decision) turns it into "ask me
  first" or "none".
* Changed: `plan-task-set` names the skills a task calls for
  (`interview-owner`, `build-prototype`, `diagnose-bug`,
  `write-setup-wizard`) and runs each at its step; the descriptions of
  `plan-task-set`, `close-phase` and `build-prototype` name all their
  moments, and rule 2 of `AGENTS.md` says that a skill runs the ones it
  names.
* Added: The state report names the skill the state calls for: a phase
  with nothing left (`close-phase`), lessons without a guard
  (`capture-lesson`), changes not recorded (`close-task-set`), and
  `plan-task-set` before a task. `scripts/status.py --hook
  gemini|copilot|cursor` writes it in the JSON of each agent's
  session-start hook.
* Added: Codex, Gemini CLI, Copilot and Cursor run the state report when
  a session starts, as Claude Code does (`.codex/hooks.json`,
  `.gemini/settings.json`, `.github/hooks/status.json`,
  `.cursor/hooks.json`), and `.agents/skills` is linked for Gemini CLI
  and Cursor too, which read the skills there. A project that takes this
  version runs the part of `init-project.sh` for its agents again, or
  copies those hooks.
* Fixed: `scripts/security.py` and `scripts/review.py` date what they
  record in the project's time zone, as the state report and the
  dashboard count the days; in the evening west of UTC, an audit showed
  "-1 days ago" and a review was left out of the dashboard.
* Changed: Rules 1, 8 and 21 of `AGENTS.md` are shorter, with the same
  meaning, to keep the file under its size.

## Changes in 1.10.0 (2026-12-01)

* Added: Four skills adapted from
  [mattpocock/skills](https://github.com/mattpocock/skills) (Matt Pocock,
  MIT) at commit `fe3b143`, renamed and fitted to the kit's moments and
  records. `interview-owner` (from `grilling`) questions the owner in
  rounds of numbered product questions, each with the recommended
  answer, when a brief or a goal is too vague to plan: `start-project`
  runs it at its step 2, `specify-work` before the goal. `build-prototype`
  (from `prototype`) is offered at the end of `start-project` and in
  `specify-work` when there are screens or rules the owner has not seen;
  the prototype lives on a branch `prototype/NAME` and its verdict is a
  decision. `diagnose-bug` (from `diagnosing-bugs`) runs when something
  breaks or a fix did not hold: a loop that goes red on the bug before
  any theory, ranked hypotheses, the fix with a test that failed first.
  `write-setup-wizard` (from `wizard`) writes a script that walks the
  owner through accounts, keys and secrets in their terminal, so that no
  secret passes through the conversation. Each has a row in rule 2 of
  `AGENTS.md`, and the dashboard's footer gives the credit. A project
  that takes this version copies the four folders and the new lines of
  `REUSE.toml`.
* Added: Two lines on tests in `docs/engineering.md` (an expected value
  never computed the way the code computes it; only what crosses an edge
  is replaced), and a section "Risk of merging" in the pull request
  template: can a revert undo it, and what breaks if it is wrong.
* Changed: Rules 7 to 10 and 14 of `AGENTS.md` are shorter, with the same
  meaning, to keep the file under its size.

## Changes in 1.9.0 (2026-12-01)

* Added: The dashboard has a "Code review" section, read from
  `docs/dashboard/reviews.tsv`: reviews, coverage, critical or high
  findings open, findings acted on, behaviour changes, findings by
  severity, outcome, week and category, and the latest reviews. The
  footer gives the credit.
* Fixed: The bars of the "Security" section had no colours for the
  severities.

## Changes in 1.8.0 (2026-12-01)

* Added: The security method of
  [security-audit](https://github.com/cloudflare/security-audit-skill)
  (Cloudflare, MIT), made automatic, at commit `c1c8a8c` without its tests.
  `security-review`, its guidance mode, reviews the security of every set
  of tasks before its last commit. `security-audit`, its full audit mode,
  runs when a phase closes (`quick`, on what changed since the last
  audit), when the kit is adopted (`standard`, the whole repository), and
  in a phase named `Security audit` that `start-project` puts before each
  milestone critical for security (`standard`). Agents without parallel
  subagents run its roles one after the other, each from a fresh context.
* Added: `docs/security/`, the register of audits and findings, kept with
  no detail that shows how to exploit a finding, and `scripts/security.py`:
  `record` registers a full audit and runs the skill's validators when
  Node.js is present, `add` registers a finding of a review, `check` (in
  `scripts/check-all.sh`) wants a backlog row for every open finding that
  needs one, and with `--phase` the audit of the phase. The state report
  gives the open findings and the last audit. A project that takes this
  version copies `docs/security/` whole.
* Added: The dashboard has a section "Security" and a card at the top:
  open findings by severity, those to validate, fixes and the time they
  took, the coverage of the last audit, the audits, and the security
  findings of the pull requests of the last 30 days. A `standard` or
  `deep` audit also gets its report as one HTML page
  (`scripts/security.py report`), published privately and linked from
  the dashboard (`record --report`); it never enters the repository.
* Changed: On security, the security skills prevail over `docs/review.md`,
  `open-code-review` and `ponytail-audit`: a finding needs a crossed trust
  boundary and a concrete result, checked by an agent that did not find
  it; severity is critical, high, medium, low or info, and only for
  confirmed findings; a suspicion the source cannot settle "needs
  validation" and blocks nothing; a missing best practice with no
  reachable attack is a hardening note; no code of the project runs
  outside a sandbox during an audit; critical and high findings are fixed
  before the merge, or before the phase closes.

## Changes in 1.7.0 (2026-12-01)

* Added: The code review of
  [open-code-review](https://github.com/alibaba/open-code-review) (Alibaba,
  Apache-2.0), made automatic. The skill `open-code-review` (its
  delegation mode: the agent reviews with its own login, no API key)
  runs before every pull request: `scripts/review.py prepare` lists every
  file of the change and the rules of each, with the `ocr` CLI when it is
  installed and with git and `.opencodereview/rule.json` otherwise; the
  agent reviews every file, fixes, and `record` adds the result to
  `docs/dashboard/reviews.tsv`.
* Added: A hook refuses `gh pr create` and `gh pr ready` while the change
  has no review recorded, or a critical or high finding open: in Claude
  Code, Codex, Gemini CLI, Cursor and Copilot (`scripts/review.py gate`).
  For Pi and for people, `init-project.sh` writes a git `pre-push` hook
  that warns.
* Changed: Where open-code-review differs from ponytail, it wins.
  `ponytail-review` is replaced by `open-code-review`, and its checklist
  becomes the project's default review rule in `docs/review.md`. Findings
  are rated critical, high, medium or low (was must fix, should fix, nice
  to have), in the categories bug, security, performance,
  maintainability, test, style, documentation and other; coverage of
  every file is required; findings sit on changed lines; behaviour
  changes are reported even when intended; low findings only when
  clearly worth it. `ponytail-audit` uses the same scale.
* Changed: The automatic review of pull requests chooses the files and
  rules with the base branch's `scripts/review.py` and
  `.opencodereview/rule.json`, returns the coverage and the behaviour
  changes, blocks on a critical or high finding, and leaves the counts
  in its comment for `scripts/review.py record --ci`. Its JSON changed
  shape; the first pull request that brings it is judged by its own
  `scripts/review-report.py`.

## Changes in 1.6.0 (2026-12-01)

* Added: The way of [ponytail](https://github.com/DietrichGebert/ponytail)
  (Dietrich Gebert, MIT), made automatic. `AGENTS.md` has a section "How
  the code is written": the smallest complete change, the ladder before
  writing code, what is never cut, the levels lite, full and ultra, and a
  report that ends with what was skipped and the risks. Claude Code gives
  that section to every subagent (`SubagentStart` hook,
  `scripts/ponytail.py context`).
* Added: Three skills that run at their moment instead of on a command:
  `ponytail-review` before the last commit of every set of tasks,
  `ponytail-audit` when a phase closes or the kit is adopted in a project
  under way, `ponytail-debt` when a shortcut is taken. `docs/review.md`
  holds what both reviews look for and how a finding is written; the
  automatic review of pull requests follows it.
* Added: Deliberate shortcuts, `shortcut: <the limit>, <when to upgrade>`.
  `scripts/check-backlog.py` fails on one without a trigger,
  `scripts/ponytail.py debt` lists them, and the state report counts them.
* Added: The dashboard shows how the agent worked in the last 30 days
  (sessions, agent time, tokens, code reuse, the last test run, a chart
  per day, the latest sessions) and the deliberate shortcuts. A hook of
  Claude Code and of Codex (`.codex/hooks.json`) runs
  `scripts/sessions.py record`, which writes `docs/dashboard/sessions.tsv`
  with no prompt text. The value at API prices is hidden unless
  `show_cost = true`. A link remembers a light or dark theme, and the
  footer gives the credits.
* Changed: Where ponytail differs, it wins. Comments say only the why the
  code cannot show; one good test for risky logic instead of one per
  criterion; the table of design patterns is gone; "Reviewing a change"
  in `docs/engineering.md` points to `ponytail-review`.

## Changes in 1.5.2 (2026-11-24)

* Added: Installing in one line, `curl -fsSL
  https://raw.githubusercontent.com/brahm/project-template/main/install.sh
  | sh`, on Linux, macOS and Windows in WSL. The start of `install.sh` is
  POSIX sh: piped, it checks the tools, keeps the kit in `~/.agent-kit`
  (updated when it is there), adds the command `agent-kit` to
  `~/.local/bin`, and runs the kit's copy with bash and the terminal for
  its questions; with no arguments it asks whether to start a new project,
  add the kit to the one in the folder, or update. It refuses Git Bash,
  MSYS and Cygwin with the steps to WSL. `README.md`, `LEIA-ME.md`,
  `INSTALL.md` and `INSTALACAO.md` lead with it, and have a section on
  Windows.

## Changes in 1.5.1 (2026-11-24)

* Added: Installing from a prompt. Pasted in a coding agent opened in the
  project's folder, a short prompt has it clone the kit and follow
  `INSTALL-AGENT.md`: check the tools and the GitHub sign-in, tell a new
  project from one under way, ask once, run `install.sh` with every
  value, and go on with `start-project` in the same conversation. The
  token of `claude setup-token` stays out of the conversation: the owner
  runs `scripts/setup-github.sh` in a terminal of their own.
  `README.md`, `LEIA-ME.md`, `INSTALL.md` and `INSTALACAO.md` lead with it.
* Changed: `install.sh new .` installs in the current folder when it is
  empty, or holds only an empty git repository, Claude Code's
  `.claude/settings.local.json` or `.DS_Store`.

## Changes in 1.5.0 (2026-11-24)

* Added: `install.sh`, one command for the whole installation. `new NAME`
  makes the project from the template, fills it with the owner's
  defaults, creates a private GitHub repository, pushes the first commit
  and turns the automatic review on; `existing` adds the kit to a project
  under way on a branch, never overwriting a file (its `AGENTS.md`,
  `CLAUDE.md`, `.claude/settings.json`, `.gitignore` and `CODEOWNERS` get
  the kit's part added, a workflow of the same name is added as `kit-`);
  `update` takes the newest kit for the user and says what a project
  needs; `github` and `user` run one part alone. Each can be run again.
  It also runs alone, fetching the kit: `bash <(curl -fsSL .../install.sh)`.
* Added: `scripts/setup-github.sh` turns the automatic review on for a
  repository: it saves the token of `claude setup-token` as the secret
  `CLAUDE_CODE_OAUTH_TOKEN` through a pipe (never on disk or on a command
  line), and writes the ruleset `agent-kit: main` (pull requests, the
  checks `Review` and `checks.yml` required, Code Owners for `.github/`,
  no approval count since a personal account cannot approve its own, the
  admins' bypass only through a pull request). On GitHub Free with a
  private repository it says that rulesets are not available and goes on.
* Added: `INSTALL.md` and `INSTALACAO.md`, the manual for installing the
  kit in a new project or in one under way, and for updating it.
* Changed: `start-project` adopts a project under way: the code is the
  brief, and the files the installer kept are merged with the kit's.
  `init-project.sh` points to `scripts/setup-github.sh`.

## Changes in 1.4.1 (2026-11-24)

* Changed: The automatic review runs on the owner's Claude Pro or Max
  plan. The secret `CLAUDE_CODE_OAUTH_TOKEN`, made by `claude
  setup-token`, is the way `docs/kit.md`, `README.md`, `LEIA-ME.md`,
  `start-project`, `init-project.sh` and the workflow's notice now give
  to turn it on, step by step. An API key, `ANTHROPIC_API_KEY`, still
  works as the alternative for organisations that pay the API by use.

## Changes in 1.4.0 (2026-11-24)

* Added: The Second Brain, `docs/brain/`: what the project knows, one
  Markdown note per subject, in the Zettelkasten way (one idea per note,
  linked notes) kept as an agent-maintained wiki. Each note opens with
  the current truth and cites decisions, lessons and rows by id instead
  of copying the logs; dates, estimates and changes stay in their
  records. `docs/brain/README.md` has the method and the index.
* Added: `scripts/brain.py`: `find WORDS` searches the notes and every
  record at once, `index` writes the index, `check` (in `check-all.sh`)
  keeps the notes well formed, and `nudge`, a Claude Code Stop hook in
  `.claude/settings.json`, reminds the agent once when a piece of work
  changed files and no note. `check-docs.py` checks the ids the notes
  cite, and `status.py` points to the brain.
* Added: The `update-brain` skill. Rule 1 of `AGENTS.md` has the agent
  search the brain before a task; `plan-task-set`, `close-task-set` and
  `start-project` read, review and seed it at their moment.

## Changes in 1.3.0 (2026-11-24)

* Added: An automatic review of every pull request before the merge.
  `.github/workflows/review.yml` has Claude Code read the change for
  bugs, security problems, optimisations and the project's rules, and
  `scripts/review-report.py` posts one comment, updated on every push,
  that says what must be fixed or that the change passed; a blocking
  finding fails the check `Review`. It needs the secret
  `ANTHROPIC_API_KEY`, and is skipped with a notice without it.
  `docs/kit.md` says how to turn it on and make it required;
  `docs/engineering.md`, `close-task-set` and `start-project` say what
  the agent does with it. The model gets the change as files, reads only
  the checkout, which keeps no token, and has no shell; the copy of the
  script on the base branch judges the result, neutralises links, images
  and code fences, and withholds a result that holds a secret; and
  `init-project.sh` writes `.github/CODEOWNERS` so that a change to the
  review waits for the owner.
* Fixed: `scripts/check-docs.py` names a page that is not UTF-8 instead
  of stopping with a traceback, and `scripts/dashboard.py` runs without
  git installed.
* Fixed: Without GitHub, the dashboard also lists the pull requests that
  were squashed or rebased (a commit "Title (#N)"), not only merge commits.
* Fixed: The dashboard is published again when `docs/decisions.md`
  changes, since it lists the decisions waiting for the owner.
* Changed: `checks.yml` gives the base branch to its script through the
  environment instead of writing it into the command, and
  `close-task-set` and `docs/dashboard/README.md` write the dashboard
  fragment to `_site/`, which also exists on Windows, instead of `/tmp/`.
* Added: The kit reviews its own pull requests with the same workflow:
  `tools/build-kit.py` copies the template's `review.yml` to the kit's
  `.github/workflows/`, with the kit's paths, and its `--check` compares
  the skill zips by their files, so that another zlib does not make them
  look stale.
* Fixed: `init-project.sh` checks the dashboard language, the time zone,
  the repository and the licence before it changes any file, so that a
  bad value no longer leaves the project half filled.

## Changes in 1.2.0 (2026-11-17)

* Added: `scripts/check-backlog.py` fails on a `TODO`, `FIXME`, `XXX` or
  `HACK` that cites no backlog row, a row that does not exist, or a row
  that is no longer open. Agents read these notes and act on them, and a
  note about finished work sends them after it.
* Changed: Rule 16 of `AGENTS.md` keeps the agent on the task: a `TODO` or
  a problem met while reading is information, not a task, and goes to the
  backlog and the report. `docs/engineering.md`, `docs/backlog/README.md`
  and the skills `plan-task-set`, `defer-work` and `close-task-set` say
  the same at their moment: closing a row removes its `TODO`s.
* Added: The kit is under the MIT License (`LICENSE` at the root);
  `README.md` and `LEIA-ME.md` say so. Projects made from the template
  still choose their own licence.
* Changed: `README.md` and `LEIA-ME.md` have a quick start, what is
  needed to install, how to make a template repository on GitHub, and a
  "Use" section on working with the agent day to day.

## Changes in 1.1.0 (2026-11-16)

* Added: A project starts by itself. `AGENTS.md` carries a "not started"
  section and a table of the moment each skill applies, so the owner
  never names a skill; `start-project` runs `init-project.sh`, plans the
  project, and fits the rules, the skills and the checks to its
  technology.
* Added: `scripts/status.py`, the state of the project in about twenty
  lines, and `.claude/settings.json`, which runs it when a Claude Code
  session starts and allows the project's check scripts without a prompt.
* Added: Rule 3, "Who decides": the owner's decisions, what an agent
  settles on the record as an assumed decision, and what is simply the
  agent's. The dashboard lists the assumed decisions waiting for the
  owner.
* Added: Specifications sized to the work (`docs/specs/`, the
  `specify-work` skill), with the list of what an owner usually leaves
  out.
* Added: `docs/engineering.md`, the defaults of design, code, tests,
  security, dependencies and review, fitted to the technology when a
  project starts.
* Added: `docs/lessons.md` and the `capture-lesson` skill: a correction
  by the owner becomes a check or a rule in the same change.
* Added: `docs/kit.md` and the `update-from-template` skill: how the
  pieces fit, how outside skills are added with their licence, and how a
  project and the template stay in step.
* Added: `scripts/check-docs.py` (links, cited ids, the decision log,
  placeholders left) and `scripts/check-records.py` (the dashboard was
  recorded; the change has its HISTORY line and its project log entry),
  both in `scripts/check-all.sh` and in CI.
* Added: Rules on engineering standards, on working lean and on lessons;
  `init-project.sh` takes its defaults from the folder, the git user and
  the `origin` remote.
* Added: `user-level/install-user.sh` writes the owner's defaults for new
  projects and has `--replace-skills`.
* Added: For the kit itself: `AGENTS.md`, `tools/build-kit.py`,
  `tools/test-kit.sh` and a CI workflow.
* Changed: `close-task-set` reviews the change first and runs the checks
  last; `close-phase` asks the owner about the assumed decisions and
  looks at the lessons and the template; reports list what was assumed.

## Changes in 1.0.0 (2026-11-16)

* Added: The project template, the user-level rules and installer, and
  the desktop instructions and skill zips, made generic from the
  repository of a real project.
