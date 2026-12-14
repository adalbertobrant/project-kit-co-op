# Project log

The history of Project Kit Co-op from its first day, written to be read on
its own: what was done, each decision with its reason, and what each
decision led to. It is the source for posts about the project and for the
project page, and the long form of [decisions.md](decisions.md), which
keeps one row per decision.

**This is a living document.** Whoever closes a set of tasks adds an entry
to [the timeline](#timeline) and, when a decision was taken or replaced, to
[the decisions](#decisions-with-their-reasons-and-consequences). See
[Keeping this log](#keeping-this-log).

Dates are the owner's local dates (America/Sao_Paulo). The owner writes
in Portuguese; their words are quoted here in translation. Until
2026-12-07 this log was written in Portuguese, and it was translated
when the repository became English (D-032).

## Project Kit Co-op in one paragraph

A kit made from Project Kit for teams that work on the same repository
with different people, machines and coding agents. Made by Brahm, who
decides and approves, with coding agents that write the code, the tests
and the documentation. On 2026-12-07 it is a plan waiting for approval.

## Why the project exists

In Brahm's words: to evolve the project kit, which today was made to be
used by a single person, on a single coding agent, in a single
repository, so that it comes to be used by several different people, on
different machines, with different coding agents, all using the same
project kit on the same repository.

## Timeline

### 2026-12-13: the improvements of the original 2.0.10, and the proposal of S8 (#79)

- Asked by Brahm: bring the improvements of the original Project Kit,
  just updated to 2.0, into the Co-op kit "without affecting the
  concept of group work created for the co-op". Then: take them from
  the latest version, 2.0.10, and not from 2.0.0.
- The original went from 1.23.1 to 2.0.10 in 76 commits. Each change
  was classified: taken, fitted to a team, left for phase S8, or left
  out. The table, with the reason for each, is in `docs/upstream.md`.
- Decision D-058 (Brahm's): asked how to bring the parts that change
  the structure, Brahm chose "Por etapas, com proposta antes". This
  pull request brings what does not touch a decision of the Co-op kit,
  and phase S8 opens with a proposal of the rest
  (`docs/specs/S-086-original-2.0.md`), each part in its own pull
  request after the owner's yes. D-058 replaces D-040, under which no
  new version of the original was taken. The kit moves to 1.1.0,
  unreleased (D-041).
- Fitted to a team: the required checks go in `coop-kit: main checks`,
  strict when the team has more than one person; the conflict check of
  `check-docs.py` looks for any git conflict marker, since the Co-op kit
  has no update of three ways; the gate's check of `check-all.sh` and
  the in-step check cover the Co-op kit's own copies; the `ocr` CLI
  also left the review of GitLab and Gitea; Gitea keeps
  `actions/checkout` 5, since 6 was never run on a real Gitea runner
  (D-057).
- Left out, with rows S-095 to S-097: the word maker (D-043), the
  original's evaluation of agents, and its fingerprint by path and git
  id, since the Co-op kit's patch-id stays the same through a merge of
  main.
- Waiting for the owner, in S8 (S-087 to S-094): the kit's files apart
  from the project's, the two profiles with the prose check, the
  `kit.py` commands, the test of each change, the records from the pull
  request, the review sized by the change (touches D-044) and the
  guarantees by place (touches D-012). The proposal ends with three
  questions.

### 2026-12-13: the answers to the proposal of S8, and the kit's files apart from the project's (#80)

- Brahm answered "sim às três" to the questions of the proposal of S8,
  then asked only for the merge of #79. Three decisions record the
  answers: the order of the parts, the kit's files first (D-059); the
  local review sized by the change when the automatic review is on,
  with the full review kept for contracts, the team's files and the
  rules (D-060, which replaces D-044, built later in S-092); and D-012
  kept for a team, with a refusing `pre-push` only for a project of one
  person with no service (D-061, built in S-094).
- S-087: `init-project.sh` writes `docs/kit.toml` with the values it was
  given and `docs/kit-files.tsv` with the kit's files, and fills a
  template alone with `--render`. `scripts/update-kit.py`, from the
  original 2.0.10, fills the template of the project's version and the
  new one with those values and merges in three ways with
  `git merge-file`. Fitted to the Co-op kit: its own list of the kit's
  files (`.gitea/`, `.gitlab-ci.yml`, `mise.toml`, the READMEs of
  `docs/contracts`, `docs/log` and `changes`), the team (`docs/team.toml`)
  as the project's, and `.github/CODEOWNERS` written again from it by
  `team.py` after the update instead of merged.
- A project of 1.0 has no `docs/kit.toml`. The original has a migration
  of 556 lines for its 1.x; here `update-kit.py TEMPLATE --values` reads
  each value back from the lines of the template that hold a
  placeholder, and the agents from the files each one left (Gemini CLI
  counts as Antigravity). A template before 1.1.0 has no `--render`, so
  the update fills it whole, as when a project began. Checked by hand
  on a project made from v1.0.0 and updated to this branch: 28 files
  changed and 5 added, its own line kept, `.gemini/settings.json` listed as
  no longer in the template, and `check-all.sh` passing.
- The checks of the project's language moved from `check-all.sh` to
  `scripts/project-checks.sh`, which `check-all.sh` sources and the new
  workflows `project.yml` (GitHub, Gitea) and the job `Project checks`
  (GitLab) run; `setup-github.sh` and `setup-gitea.sh` require its jobs.
  `AGENTS.md` ends with a `project` block for a rule of the project
  alone. To keep `AGENTS.md` under its 12,000 bytes, its opening and its
  "not started" section are shorter.


### 2026-12-13: the prose check in place of humanizer (#81)

- Asked by Brahm: "pode fazer o merge" on #80, then part 2 of S8. This
  pull request is S-090, the first half of part 2. S-088 (the profiles
  and the shorter `AGENTS.md`) follows in its own pull request, so that
  each one can be read alone.
- `scripts/check-prose.py` and the skill `fix-prose` come from the
  original 2.0.10. `check-all.sh` runs the check on the pages the change
  touches. The CI of GitHub, Gitea and GitLab also runs it on the pull
  request and the commit messages. `humanizer` leaves the
  template and the desktop skills; its credit stays in the README as
  the source the kit used from 0.1.0 to 1.0.0.
- Fitted to the Co-op kit: the glossary forbids `maker` as the role,
  since D-043 keeps "owner". The labels of a decision page
  (`**Decision.**` and the three after it) are a format that
  `decisions.py` reads, so the check lets them pass. A few pages of the
  template said "maker" where they meant the owner; they say "owner"
  now.
- A new project failed its first `check-all.sh`. The template's own
  pages had 211 failures, 185 of them bold used as a label. The labels
  lost their bold, and the pages with too many long sentences were
  split (the dashboard's README, `docs/kit.md`, the brain, contracts
  and backlog READMEs, five skills and the review prompt). Nothing they
  say changed.
- Left undone: the kit's own pages (README, LEIA-ME, the manuals, the
  landing page) still fail the check, about a hundred failures. They
  moved to B-056, in S8.

### 2026-12-13: two profiles and a shorter AGENTS.md (#82)

- Asked by Brahm: "faca o merge" on #81, after which S-088 came next,
  the second half of part 2 of S8.
- `docs/guided.md` holds the steps of every task in the guided profile.
  The Co-op kit's steps carry the team's: claim before the first change,
  the proposal before a change others must agree to, sync with main, the
  handoff note. The skills by moment, the ladder of the code (the
  `ponytail` markers, which `ponytail.py` now also reads there) and
  working lean moved there too.
- `AGENTS.md` of the template went from 12 KB to 7.2 KB. Every rule of
  a team keeps its line: rule 3 keeps the approval of the people
  `docs/team.toml` names, and a new rule 4 names each team skill at its
  moment. `tools/test-kit.sh` checks those words (AC-2) and keeps the
  file under 8,000 bytes. The heading "How the code is written" stays,
  since a project's own `docs/engineering.md` links to it.
- The records stay the Co-op kit's (`docs/log/`, `changes/`), since the
  original's `kit.py` and records from the pull request are S-089 and
  S-093, still to come.
- Decision D-062 (assumed): one profile per project, the same for the
  whole team, guided by default and for a project updated from 1.0. A
  wrong guided only costs tokens; a wrong frontier can skip a step of the
  team.
- The in-step check of the copies now also hashes `docs/guided.md`, so
  a change of the skills table marks the README and the other copies
  stale.

### 2026-12-13: the kit.py commands of the records (#83)

- Asked by Brahm: "faca o merge" on #82, after which part 3 of S8 came
  next, in the order of D-059.
- `scripts/kit.py` comes from the original 2.0.10, fitted to the Co-op
  kit. `decide` writes a page `docs/decisions/D-nnn.md` (S-009) with who
  proposed it, then the index; `--replaces` marks the old page
  "Replaced by". `defer` fills the backlog's `owner`. Each command takes
  its id from `scripts/ids.py` after a fetch, so it sees the open pull
  requests (S-010).
- `done` does not print the evidence of each item, as the original does:
  `check-evidence.py` comes with S-091.
- The skills `defer-work`, `record-decision` and `capture-lesson` stay,
  since they hold the team's steps (the owner of a row, the agreement of
  a decision). They now call the commands for the rows. The original
  dropped them.
- Tested: two clones run `kit.py decide` at once on two branches, get
  two ids, and both branches merge with the checks passing (AC-1).

### 2026-12-13: the test of each item done (#84)

- Asked by Brahm: "faca o merge" on #83, after which part 4 of S8 came
  next, in the order of D-059.
- `scripts/check-evidence.py` comes from the original 2.0.10. An item
  marked done needs a test, a parity document or a capture that cites
  its id. The message names the owner of the item (AC-1 of S-091), so a
  team knows who owes the test.
- It runs in `check-all.sh`, in the CI of GitHub, Gitea and GitLab, and
  in the state, which shows it in red when it fails.
- The template ships `docs/inventory/legacy.txt` with F-001, its one
  item done at the start. The original writes that list at the first
  run. Here a file written by a check counts as a change of the work
  tree, and `check-records.py` then asked a project with no change for
  its HISTORY line. A project updated from 1.0 still gets the list
  written once, and commits it with the update.
- `kit.py done` now prints the evidence of each item, as the original's.
- `check-records.py` named the rules "History" and "Project log" of
  AGENTS.md, which became rule 11 in #82. It names rule 11 now.

### 2026-12-13: the records from the pull request (#85)

- Asked by Brahm: "faca o merge" on #84, after which part 5 of S8 came
  next, in the order of D-059.
- On GitHub the title of a pull request is its HISTORY line and its
  description the entry of the project log. `scripts/history.py`, the
  original's `records.py` under another name, copies them from the
  commits of main. The name changed because `scripts/records.py` is
  the merge driver of the Co-op kit.
- The release and the close of a phase run it, so no pull request
  writes HISTORY.md or the log. Two pull requests merged in either order
  give both lines (AC-1).
- `setup-github.sh` sets the messages of both the squash and the merge
  commit to the title and the description. The squash is not forced: a
  team keeps its way of merging, and both give one commit per pull
  request on main.
- `history.py lost` finds a merge that kept the title only, and the
  state report names it (AC-2).
- On GitLab and Gitea the fragments stay, as the proposal said (D-057).
  `check-records.py` asks for them there, and for a project updated from
  1.0 whose HISTORY.md has no markers.

### 2026-12-14: the review sized by the change (#86)

- Asked by Brahm: "faca o merge" on #85, after which part 6 of S8 came
  next, in the order of D-059.
- `scripts/review.py classify` comes from the original 2.0.10. With the
  automatic review on (`ci_review` in `docs/review.toml`), a change needs
  the review here only when it is large, touches a sensitive path, a
  dependency or a migration. Without it, every change of code needs it,
  as before. The gate of the hooks and the step of the CI follow the
  same answer (D-060).
- For a team, a contract, `docs/team.toml`, CODEOWNERS, AGENTS.md and
  `.claude/` always need it, whatever the project's `sensitive_paths`
  says. `docs/` was left out of the fingerprint of a change, so a change
  to a contract could not have its review recorded. The contracts and
  `team.toml` now count in it.
- The token step shared by the three setup scripts turns `ci_review` on
  once the secret is there.
- A change of prose only, outside `docs/`, no longer needs a review
  here, as in the original.
- `docs/guided.md` still named the fragments of `docs/log/` and
  `changes/` at its step 7, left from #85. It now names the title and
  the description of the pull request.

### 2026-12-14: the guarantees by place (#87)

- Asked by Brahm: "faca o merge" on #86, after which the last part of
  S8 came next, in the order of D-059.
- In a project of one person with no remote, the pre-push hook runs
  `scripts/check-all.sh` and refuses a push while it fails, as the
  original 2.0 does. The state report says so. In a team the hook still
  only warns, and the CI and the service refuse (D-061, D-012).
- The original asks this of a project with no remote on GitHub. Here it
  is no remote at all, since GitLab and Gitea run the checks too.
- A project made before keeps its hook. `docs/kit.md`, "Guarantees",
  gives the line to change.
- The user-level rules go from 95 lines to 45: the original's eight
  invariants, with one rule for a team.
- The original's question to GitHub whether main requires the checks is
  left out. The setup scripts already say when GitHub Free has no rules.

### 2026-12-14: the backlog of S8 at zero (#88)

- Asked by Brahm: "Fazer o merge do PR 87" on the card, then the two
  backlog rows of S8 announced with it.
- B-055: on GitLab and Gitea, `review-ci.sh` fails when the merge
  request does not target the default branch, as the GitHub workflow
  does. The CI gives that branch (`CI_DEFAULT_BRANCH`, and the
  repository's `default_branch` on Gitea), so no API call is needed.
- B-056: the kit's own pages pass `check-prose.py`. Almost every failure
  was a bold label, now plain text. LEIA-ME.md and INSTALL-AGENT.md
  had too many long sentences, and some were split. `tools/test-kit.sh`
  checks the pages, the guides included.
- With both rows done, S8 has no open item and no open backlog row. The
  close of the phase (`close-phase`) comes next.

### 2026-12-09: the team manual, and the manuals shown on the landing page (#77)

- Asked by Brahm: a new page of the manual that teaches how to add
  collaborators and run a project with the Co-op kit, with animations,
  diagrams and walkthroughs on an example project. Then, in the same
  thread: give the manual more weight on the landing page, so that a
  visitor who skims still sees it.
- The page is `site/manual/time/index.html` and
  `site/en/manual/team/index.html`, built by `tools/build-site.py` like
  the guides, so its two languages must keep the same shape. It follows
  PetAgenda, a booking app for a pet grooming shop, and four people:
  Ana leads, Bia and Caio join in chapter 1, Dani in chapter 8. Eight
  chapters (build the team, join, divide the phase, take an item, agree
  on a change, review and merge, holiday and handoff, someone arrives or
  leaves), then the daily loop, a cheat sheet of what to say and the
  skill it runs, a quiz of five questions and the usual problems.
- Teaching choices: a summary in three cards first, a cast so the
  reader follows people instead of commands, a diagram of where each
  thing lives (team.toml, the inventory, the item branches, the pull
  requests), one chapter per moment with what the person says, the
  command behind it, what they see and a line of what changes in the
  repository; the reasons behind a rule are folded under "why" so the
  page stays short to read.
- The terminal lines are the kit's own messages: `member add`, `join`,
  `team.py claim` (its three refusals), `away` and the state lines were
  run on a scratch project made with `install.sh new` and two clones on
  a local remote. The Agreement and status lines that need a forge are
  written from `agreement.py` and `status.py`.
- New styles in `site/style.css`: the cast, the chapter map, `.diagram`
  with `.flow` (boxes and arrows that build up, and a refused box that
  shakes) and `.board`, `.repo-change`, `.why`, `.pitfall`, and `.docs`
  for the landing page. With reduced motion or no script, every diagram
  is shown whole.
- Links: the guides get a menu entry and a card for the team manual; the
  install manual's menu entry "Team" now opens the team manual; the
  "A team" sections of INSTALL.md and INSTALACAO.md end with a link to
  it. On the landing page the menu entry "Guides" became "Guides and
  manuals", which goes to the new band, and the hero's button "Guides
  step by step" became "Guides and manuals".
- Then Brahm asked for the same names everywhere, since a page was
  sometimes called a manual and sometimes a guide, and for a link back
  to the landing page in the menu of the manuals. The names are now:
  Guides (the illustrated page, site/guias/), Install manual
  (INSTALL.md and its page), Team manual (the new page), and "Guides
  and manuals" for the three. README, LEIA-ME, INSTALL.md, INSTALACAO.md
  and the site were changed to them; "the guide of a team" now points
  to the Team manual, and OTHER-MODELS.md is no longer called "the
  guide". OTHER-MODELS.md and OUTROS-MODELOS.md still linked to the
  original kit's guides and called them the landing page: they now
  link to the Co-op kit's guides. The records (HISTORY, the log, the
  inventory and plan) keep the words of their time. The menus of the
  guides and of both manuals start with "← Home", kept on a phone,
  where the rest of the menu is hidden.
- `tools/test-kit.sh` checks the links and anchors of the two new pages
  with the others.

### 2026-12-09: the team's dashboard in the team manual (#78)

- Asked by Brahm: the team manual did not show how people use the
  dashboard to follow the project and to delegate or accept work; review
  the manual, add it where it fits, and publish.
- A new chapter 3, "Follow it on the dashboard", right after everyone
  joins, since from then on the dashboard is each person's first screen:
  the four views of a team (Today, Distribution, Scope and decisions,
  Cost and trust), the published dashboard (read-only, a sentence to
  copy for each action), the local one (`dashboard.py --serve`, with a
  token per run), the "Who is looking" filter and a table of what each
  button runs. The chapters after it moved one number up.
- The same step on the dashboard where the story needs it: the leader
  delegates with "Propose this distribution" in the Distribution view
  (dividing the phase), a member accepts with "Take it" in the "Without
  an owner" column or sees the leader's choice as "Next" (taking an
  item), "Give it back" frees an item, and the leader approves the
  proposal from "Your turn" (agreeing on a change). The holiday chapter
  says what the dashboard shows of someone away.
- The screens are drawn in HTML (`.shot` with new `.dash__*` parts) and
  use the labels, sentences and buttons of `scripts/dashboard.py` in
  both languages; the terminal line of `--serve` was run on the scratch
  project. The day card, the cheat sheet, the quiz and the menu point
  to the new chapter.

### 2026-12-09: the landing page, README and LEIA-ME aligned (#76)

- Asked by Brahm with a screenshot: the title of the landing page broke
  at the hyphen of "Co-op". The title now sizes with its column (container
  units), so "Project Kit Co-op" holds one line from 320 to 1920 pixels
  wide, and "Co-op" never breaks even where those units are missing. The
  name in the menu and the footer keeps one line too.
- "Who it is for" in README and LEIA-ME was rewritten from the section
  of the landing page: its goal and its four cards, in its order. The
  Claude plans and the other plans, two rows before, are now the one row
  "On the plan you already have", as on the page.
- Reviewed for agreement: README gained the page's note that records
  never conflict at the merge and the move with `coop-kit migrate`, and
  its first steps are the page's three; the page lists the three views
  of the dashboard by the names the dashboard uses; the package tables
  say the page is published from `main`, not at a release. LEIA-ME got
  the logo and tagline README has. The guides and the manual were read
  and needed no change.
- Left as it is: LEIA-ME keeps the order of sections it inherited from
  the original, unlike README's (docs/upstream.md). Reordering it is a
  rewrite of the page, not asked here.

### 2026-12-08: the close of phase S7 (#74)

- Every row of S7 is done (S-037, S-079, S-081, S-084) and its backlog is
  at zero: B-052 and B-053 were dropped by D-057, B-054 done in #71.
- The code audit of S7 (`docs/audits/2026-12-08-s7.md`) found five low
  points and no backlog row. The security audit (run 8, quick, on what
  changed since `18ad49f`) found nothing new: its critic named again the
  GitLab exposure of S-031, which the documentation fixed but the
  default install keeps; it is recorded as S-034, needing validation on
  a real GitLab, with B-052, left to the community (D-057).
- S7 took 1 day of its 13; the plan took 9 working days of about 22.
- The decisions assumed in S6, D-053 to D-056, are asked of Brahm again.
- No lesson is open. The kit that runs this repository moves to 1.0.0
  in its own pull request.

### 2026-12-08: the kit of this repository at 1.0.0 (#75)

- By `update-from-template`, as Brahm asked. The root scripts, skills and
  workflows already matched the template's 1.0.0, the `release` skill
  included (#68); what differs was fitted to this project: the markers
  the product names on purpose, the pages of the product left out of the
  docs check, the header of the sessions file, and the lesson L-001 in
  `record-decision`. The GitLab and Gitea files are left out, as this
  project runs on GitHub.
- Left out: the permission for `scripts/check-contracts.py` in
  `.claude/settings.json`, which the template has since S5; this
  session may not edit that file, so the owner adds it, or the agent
  asks before running that check.

### 2026-12-09: the social preview of the Co-op kit (B-054, #71)

- The owner asked for a social preview for the site. `site/img/og.png`,
  `site/img/og-en.png` and `assets/social-preview.png` showed the
  original's name, address and words; they now show the Co-op kit: its
  line for teams and its address. The owner asked to keep the original
  logo and to bring "Co-op" in as type, so the bricks are the original's
  and "Co-op" is set under them in Figtree, in the ink of the page.
- The pictures had no source. `assets/social-preview.html` is it now,
  in both languages (`#en`), and says how to take the screenshots again.
- Left undone: GitHub's own social preview of the repository is a
  setting of the repository, which only the owner can upload
  (Settings, General, Social preview), from `assets/social-preview.png`.

### 2026-12-09: the landing page of the Co-op kit (S-079, #69)

- `site/` is the Co-op kit's, in both languages: the name, the address,
  `coop-kit` in every command, a goal and an audience for teams, a
  section "Together, without stepping on each other", and in the guides a
  guide of a team (start, join, agree, divide, see).
- README and LEIA-ME no longer say the kit is at 0.1.0 or that the page
  is the original's; both get "Working as a team" ("Trabalhar em time").
- The site gets a page of the install manual, as the owner asked, in
  both languages (`site/manual/`, `site/en/manual/`). The original has
  no such page, only INSTALL.md and its guides, so the page follows the
  guides' look and `tools/build-site.py` renders it from INSTALACAO.md
  and INSTALL.md, one section per heading, with a copy button on each
  command. Writing it by hand would have made a third copy to keep in
  step. `tools/test-kit.sh` checks that every section is there, no
  Markdown is left and every link resolves. INSTALL.md and INSTALACAO.md
  now link to the Co-op guides instead of the original's.
- The page is built and checked, not published: the workflow that
  publishes it comes with the release (S-081).
- Left undone: the social pictures still show the original (B-054, S7).

### 2026-12-09: S7 starts, and the release skill (S-037, #68)

- S7 is in progress. Its first change opens "Changes in 1.0.0
  (unreleased)" and sets the template's kit to 1.0.0 (D-041).
- The template gets the skill `release`, named in rule 2: on the owner's
  yes for a version it folds `changes/` with `fragments.py history`, opens
  one pull request alone, and after the merge tags the merged commit with
  who released and who asked. Every copy of the rules and the skill lists
  has it; the specification is `docs/specs/S-037-release.md`.
- The roadmap counts 10 rows for S6 and 5 for S7, as the inventory has
  since S-056 moved.
- Left out: a release page on the service, made only when the owner asks.

### 2026-12-09: the landing page published (S-079, S-081, #72)

- The owner asked to publish the site and to bring the documentation to
  1.0. GitHub Pages holds one site per repository, and the Dashboard
  workflow already published the dashboard under `dashboard/`, so the
  same workflow now builds the landing page at the root before it. A
  second workflow deploying to Pages would have replaced the other's
  site at each run. It runs again when the sources of the page change
  (site/, the build, HISTORY, README, the manuals, the skills).
- README, LEIA-ME and site/README say the kit is at 1.0.0, that GitLab,
  Gitea and a real team are tested by the community (D-057), and point
  to the site and the issues.

### 2026-12-09: an installation a beginner can follow (S-084, D-057, #70)

- The owner left the pilot (S-036) and the run on real GitLab and Gitea
  (S-056, B-052, B-053) to the community after 1.0.0, and asked that the
  installation be simple enough for a beginner following a tutorial
  (D-057). S-036 and S-056 leave the scope and keep their rows; B-052
  and B-053 are dropped by the decision.
- A walk through the installation from a clean computer (an empty home,
  a Portuguese system, no `gh` sign-in), by the terminal and by the
  agent's prompt, found what got in the way:
  - `coop-kit` was not on the PATH, so step 2 of the landing page
    (`coop-kit new`) failed with "command not found". The installer
    now adds `~/.local/bin` to the PATH in the file a new terminal reads,
    once.
  - In the home folder, where a terminal opens, the installer stopped
    with "only you can say". It now asks the name of a new project and
    makes it there.
  - A Portuguese computer got reports and a dashboard in English and
    the time zone UTC. The system's language and time zone now answer
    those two questions; an agent's explicit values still win.
  - The questions of `init-project.sh` used words such as "SPDX" and
    "repository service"; they are plainer.
  - The landing page's steps mixed the agent's prompt with a second
    `coop-kit new`; they are now prepare, install and create, talk.
    The guides install Homebrew on a Mac, which they assumed, and say
    that the agent asks before each command.
- The agent's path (the prompt in Claude Code) worked as it was.
- The manuals and `docs/parity.md` say GitLab and Gitea were checked on
  stand-ins only, and ask for reports in the issues.
- Left undone: the installer still speaks English at the terminal; a
  beginner in Portuguese is better served by the agent's prompt, which
  speaks their language, and the guides lead with it.

### 2026-12-09: the kit of this project at 0.8.0 (#67)

- `docs/kit.md` says 0.8.0. The scripts, skills and workflows at the root
  already matched the template's 0.8.0, since each S6 pull request copied
  its scripts; what differs is what was fitted to this project (the
  SPDX lines, the markers the product names on purpose, the reuse step,
  L-001 in `record-decision`).
- Left out, as this project runs on GitHub only: `.gitlab-ci.yml`,
  `.gitea/`, `mise.toml` and `.devcontainer/`, and the GitLab and Gitea
  parts of `docs/kit.md`.

### 2026-12-08: release 1.0.0 (S-081, #73)

- Brahm asked to raise the kit to 1.0 and publish the site. The section
  "Changes in 1.0.0" of HISTORY.md gets its date, the owner's local day,
  and the merged commit is tagged `v1.0.0`, by the `release` skill.
- 1.0.0 holds S7: the release skill, the landing page and the guides of
  the Co-op kit with the install manual, an installation a beginner can
  follow, the social preview, and the page published with the dashboard.
  The pilot and the run on real GitLab and Gitea are left to the
  community (D-057).
- Left undone: the pointer to the Co-op kit in the README of the
  original lives in another repository (brahm/project-kit), the owner's
  to change.

### 2026-12-08: forge.py talks to GitLab and Gitea (S-054, S-055, #62)

- `scripts/forge.py` picks the service by `service` in `docs/team.toml`,
  else by the host of the remote (D-054), and `forge.py service` says
  which. Every operation the other scripts import has a GitLab version,
  through `glab api`, and a Gitea version, through the REST API with
  `GITEA_TOKEN`. No other script changed: they still call `forge.NAME`.
- On GitLab the secrets are masked variables of the environment
  `coop-kit`, so that only the jobs that declare it, which run the base
  branch's scripts, see them. Approval rules need a paid plan; on Free,
  `protect` says so and the Agreement job holds the merge.
- `team.py check` refuses an unknown `service`. `mise.toml` pins `glab`.
- `tools/test-services.py` runs every operation on a fake `glab` and a
  fake Gitea server, and `tools/test-kit.sh` runs it.
- Left undone, for the next pull requests of S6: `.gitlab-ci.yml` and
  `setup-gitlab.sh` (rest of S-054), the Gitea workflows and
  `setup-gitea.sh` (rest of S-055), and the parity test (S-056). Their
  rows stay Missing until then.

### 2026-12-08: the parity of the services (S-056, #65)

- `docs/parity.md` lists seven guarantees (no push to `main`, the checks
  and the agreement hold the merge, a pull request cannot change its own
  checks, the review comments, the record on `kit-data`, the dashboard
  published) with how each service is meant to give it.
- `tools/parity.py PROJECT [--write]` reads them on a clone of a real
  project, through that project's `forge.py` and only reading, and
  writes the service's column with the day. `tools/test-kit.sh` checks
  that it writes only that column.
- Left undone: the run on real projects needs the owner's GitLab project
  and Gitea server. It is B-052, still in S6, and decides whether Gitea
  stays (D-020).

### 2026-12-08: from the original Project Kit to the Co-op kit (S-078, #61)

- `install.sh migrate [DIR]` (`coop-kit migrate`) stops unless the
  folder is the root of a git repository with the original Project Kit
  and nothing uncommitted. It makes the branch `kit/migrate`, replaces
  the files that come from the kit (the rules, the skills, `scripts/`,
  the workflows and hooks, the kit's pages of `docs`), adds the new
  ones such as `docs/team.toml`, and runs `records.py migrate`. The
  project's own pages, records and history stay.
- What the original kit had fitted to the project is not merged by the
  script, which cannot tell it from the original's text: the installer
  lists the replaced files, and `update-from-template` gained the
  section that brings the fitted lines back from `git diff main`.
- `check-records.py` does not take a migration, whose template changes,
  for a version that goes back.
- The manuals (INSTALL.md, INSTALACAO.md, INSTALL-AGENT.md), README.md
  and LEIA-ME.md describe it. The row asked for a check by migrating
  this repository; this repository converted its records with
  `records.py migrate` in S1 and is not on the original kit any more, so
  the check is `tools/test-kit.sh` on a project in the original's
  formats.
- Nothing was left undone.

### 2026-12-08: the versions of a machine and the files of a person (S-030, S-031, #58)

- `mise.toml` in the template pins Python 3.12, `gh` 2.89.0, Node 22
  and `ocr` 1.14.6, the versions the workflows use. The optional
  `.devcontainer/devcontainer.json` has the same. `tools/test-kit.sh`
  fails when the workflows, `mise.toml` and the container disagree.
  mise was chosen over `.tool-versions` alone because only mise
  installs an npm package such as `ocr`; mise also reads
  `.tool-versions`.
- `AGENTS.md` tells every agent to read `AGENTS.local.md` when it
  exists: personal, ignored by git, never against the rules. The
  template's `.gitignore` ignores it, and `check-records.py` refuses a
  commit of it or of `.claude/settings.local.json`. The not-started
  section was shortened to keep `AGENTS.md` under 12000 bytes.
- Nothing was left undone.

### 2026-12-08: the update of the kit and the failure that repeats (S-032, S-061, B-020, #59)

- `update-from-template` ends with one pull request alone, on a branch
  `kit/X`. `docs/kit.md`, `mise.toml` and `.devcontainer/` are now of
  the rules class, so in a team the people of `docs/team.toml` agree to
  the update. `check-records.py` refuses a pull request that moves the
  kit version beside a file outside the kit's folders and records.
- The record job of `checks.yml` runs `forge.py failures` on the merge
  commit and keeps a row per failed check, with the agent, in
  `failures.tsv` on `kit-data`. `status.py` names a check that failed in
  three pull requests of one agent in 30 days and calls
  `capture-lesson`, whose step 2 now says how to read those failures.
  D-053, assumed: every check counts, and only merged pull requests.
- B-020: `setup-github.sh` stops on a project without `docs/team.toml`
  or `scripts/forge.py` and asks for the update of its kit.
- Nothing was left undone.

### 2026-12-08: the GitLab CI and its setup (S-054, #63)

- `project-template/.gitlab-ci.yml` runs the jobs of the GitHub
  workflows on GitLab: `Checks`, `Agreement`, `Review` (the Claude Code
  CLI, read-only), `record` on `kit-data` with the agreement's notice,
  and `pages`. The jobs with secrets declare the environment `coop-kit`
  and run the target branch's scripts from a worktree; `glab` is
  checked against its checksum.
- `scripts/setup-gitlab.sh` and `coop-kit gitlab`: the CI's token (a
  project access token, or an account's on Free with `ci_account`), the
  review's token through `review-token.sh`, now shared with
  `setup-github.sh`, the protection of `main` and `kit-data`, the CI
  file kept in another project with `--ci-project`, and the dashboard's
  schedule (D-055).
- The review's prompt and schema moved from `review.yml` to
  `.opencodereview/prompt.md` and `schema.json`, which every service
  reads from the base branch; `tools/build-kit.py` makes the kit's own
  copies.
- `.gitlab-ci.yml` counts as a rule for the agreement and as a file of
  the kit for an update.
- Checked on a fake `glab` (`tools/test-services.py`) and by
  `tools/test-kit.sh`; a real GitLab project is S-056, with the owner.
- Nothing was left undone of S-054 but that real check.

### 2026-12-08: Gitea Actions and its setup (S-055, #64)

- `project-template/.gitea/workflows`: `Checks` (with the record on
  `kit-data` and the agreement's notice after a merge), `Agreement` and
  `Review` on `pull_request_target`, and `Dashboard`, kept as an
  artifact of the run (D-056).
- `scripts/review-ci.sh` holds the review outside GitHub: the base
  branch's rules, prompt, schema and scripts, npm run away from the
  checkout and without secrets, the Claude Code CLI read-only without the
  CI's tokens, and one comment through `forge.py`. The GitLab job of #63
  now runs it instead of its own copy.
- `scripts/setup-gitea.sh` and `coop-kit gitea` save the review's secret
  and protect `main` and `kit-data` through the API.
- `.gitea/` is a rule for the agreement and a folder of the kit for an
  update. The manuals, README, LEIA-ME and `docs/kit.md` ("Gitea")
  describe it.
- Checked on a fake Gitea server (`tools/test-services.py`, the setup and
  the review with a fake `claude`) and by `tools/test-kit.sh`; a real
  Gitea is S-056.

### 2026-12-08: the close of phase S6 (#66)

**Done.** The ponytail audit of S6 ([2026-12-08-s6](audits/2026-12-08-s6.md))
found four low points and no fix owed. The quick security audit of the S6
changes, with a hunter, a verifier and a critic as separate agents, left six
records that need validation (S-028 to S-033). Three were fixed here: the
review of GitLab and Gitea no longer loads the hooks of the merge request's
Claude settings nor writes through links in `.review`, and a base without the
review's scripts is not reviewed; the GitLab docs stop saying that a merge
request's code never runs beside a secret. The CI's GitLab token is a
Developer, the Gitea checks have least permissions, and the review's model
setup runs without the tokens. Lesson L-007 records the cause and its guard.
S6 is done in 1 day of its 14; kit 0.8.0.

**Decisions.** The owner moved B-052, the run of `tools/parity.py` on real
GitLab and Gitea projects, to the pilot of S7. S-056 moves with it.

**Left undone.** B-053 (S7): the three Gitea records (S-028 to S-030) and the
surfaces the critic deferred need real servers, in the pilot.

### 2026-12-08: S6 starts with the backlog of S5 (B-049 to B-051, #57)

- S6 is in progress. Its order: the backlog, the machines (S-030,
  S-031), the update of the kit (S-032, with B-020) and the repeated
  failure as a lesson (S-061), the agents (S-051, S-053, S-033), the
  migration (S-078), then GitLab (S-054), Gitea (S-055) and the parity
  test (S-056), which needs real accounts and comes last.
- B-051 (S-027): the fingerprint joins, for each hunk, its heading and
  how many lines below it the hunk starts. A line moved within one
  function is a new change; a merge of main that moves the whole
  function is not. The review workflow now takes the fingerprint from
  the base branch's `review.py print`, so the CI and the local ledger
  share one implementation. Every fingerprint changes once.
- B-050: `team.py give-back` and `suggest --propose` refuse while a pull
  request from the same branch prefix is open.
- B-049: the Pages build restores `.git/coop-kit` from the Actions cache
  and saves it after each build; only runs on main write it.
- Nothing was left undone.

### 2026-12-08: what each agent gets (S-033, S-051, S-053, #60)

- `docs/kit.md` gains the table "What each agent gets": for Claude
  Code, Codex, Gemini CLI, Cursor, Copilot, Pi and OpenCode, whether it
  gets the state, the gate, its sessions on the dashboard and the
  Second Brain nudge. `tools/test-kit.sh` reads the table and checks
  each cell against the files `init-project.sh` writes.
- Pi's extension and OpenCode's plugin already ran `status.py` whole,
  so they show the team's lines with no change of their own; the test
  now runs them in a project of two people and compares their state
  with `status.py`'s.
- `desktop/project-instructions.md` gives a member of a team its role:
  in rule 3, a change of the owner's part is a proposal written as the
  text of a pull request, and the approval stays with the person on the
  service. The kit's test keeps those lines.
- `check-records.py` also refuses a kit version that goes back, which a
  merge that took a branch's older `docs/kit.md` would leave.
- Nothing was left undone.

### 2026-12-08: peer review and whoever asked (S-027, S-028, S-052, #54)

- The skill `review-peer-change` reads another member's pull request in
  a worktree of its own, reviews it as `open-code-review` and
  `security-review` would, records nothing in the author's ledger, and
  posts one review that only comments (`forge.py review`), ending with
  `Reviewed-by-agent:`. The approval stays with the person, on the
  service.
- When the cross review is on and this machine cannot run it, a
  teammate's agent of another provider gives it with that skill, and the
  pull request says which ran (`open-code-review` step 4, `docs/kit.md`).
- Rule 24 now reports to whoever asked, in their language of
  `docs/team.toml`; `report-to-owner`, `interview-owner`,
  `writing-style.md` and the user-level rules say the same. The
  template's Language section keeps only the dashboard's language.

### 2026-12-08: contracts (S-024 to S-026, #53)

- S5 starts with its spec, `docs/specs/S-024-contracts-and-peer-review.md`
  (AC-1 to AC-8), and the kit moves to 0.7.0 (D-041).
- `docs/engineering.md` gains "Working in parallel": vertical slices,
  ports and adapters, the contract first, a change of interface in three
  steps, small pull requests, flags, one file per entry instead of a
  central register, migrations named by date and time.
- `docs/contracts/README.md` keeps each contract in a folder with a
  `contract.toml` (version, owner, consumers, test) beside its schema in
  the platform's standard format. `scripts/check-contracts.py` fails on
  a bad version, an owner outside the team, no test, or files changed
  without a new version; `--run` runs the tests. `check-all.sh` and the
  CI run it.
- The skill `change-contract` changes a contract in three steps and
  names its consumers in each pull request. Rule 2 gains its row; to
  stay under 12000 bytes, the template's `AGENTS.md` drops the ponytail
  line that repeated rule 24 (what was skipped and any risk).
- Assumed (spec): one `contract.toml` per contract; the schema in the
  platform's standard format; the check runs the tests from the
  repository's files, as the rest of the CI does.
- The root `.claude/settings.json` does not allow `check-contracts.py`
  without asking: the change to it was refused in this session, so it
  runs through `check-all.sh`, which is allowed.

### 2026-12-08: phase S5 closes (#56)

- The code audit of S5 (`docs/audits/2026-12-08-s5.md`) found one high,
  two medium and three low findings. Fixed here: the CI's rules job no
  longer runs the contract tests, which need the project's dependencies
  and would have blocked every pull request once a contract existed;
  `forge.py approve --commit` refuses a pull request that moved; a
  change of only the owner or consumers of a contract keeps its
  version; `review-peer-change` fetches the pull request by number.
- The security audit (quick, on the paths S5 changed) left three
  findings to validate, since no independent validator could run.
  S-025 and S-026 are fixed here: `review-peer-change` reads the
  change's text as data and never runs its code with the reviewer's
  login, reading its checks on the pull request instead. S-027, the
  same lines moved within one function keeping the review, moves to S6
  as B-051.
- Moved to S6: B-049 (the cache of the pace in the Pages build), B-050
  (a duplicate give-back or distribution pull request) and B-051.
- S5 took 1 working day of its estimate of 4. The forecast is now about
  35 working days, between 19 and 64. The kit is 0.7.0.
- No decision of the phase is still assumed, no lesson is open, and the
  shortcut ledger is empty.

### 2026-12-08: the S4 backlog moved to S5 (B-045 to B-048, #55)

- B-045: a give-back and a distribution name their branch with the time
  as well as the item or slug, so a second one the same day is not
  refused. The items done a week average the last four whole weeks. The
  Distribution headline says a member has more work per day than the
  rest of the team. `team.py` asks git only for the item branches not
  merged into main and reads main's rows once.
- B-046 (S-023): the Approve of the local dashboard sends the commit the
  page showed, and `forge.py approve --commit SHA` approves that commit,
  so a push after the page was built is not approved with it.
- B-047 (S-024): the review fingerprint hashes the patch-id with the
  heading git writes after each hunk, in `review.py` and in the review
  workflow. A reviewed line moved to another function, with the same
  context lines, is now a new change. A review recorded before this
  version is asked again once, because every fingerprint changed.
- B-048: the pace keeps the date each merged pull request was opened in
  `.git/coop-kit/opened.json` and asks the service only for the new
  ones; the file keeps the pull requests of the last 30 days.
- Nothing was left undone.

### 2026-12-08: Today speaks of the team (S-066, #47)

- In a team of two or more, the Today view now has "Now in the team",
  one card per member with the items they claim and the date of the last
  commit of each, the date they return when away, their next ready item
  and their last session, then the ready items without an owner with the
  sentence that claims each. The Team sign replaces Cost, and the
  sentence counts the items the team closed in seven days.
- "Who is looking" filters "Your turn" and the browser remembers it.
  The leader gets the review, the security findings and the assumed
  decisions; a proposal goes to whom it waits for.
- The workflow of the page fetches the branches `item/*` and `away/*`
  first. The page is as fresh as its last build (a merge, or the
  weekday run); a claim pushed later shows at the next build.
- The link from a claimed item to its draft moved to S-067 (AC-7),
  which brings the addresses of the service (B-011).
- A project of one member keeps the page it had.

### 2026-12-08: the local dashboard (S-068, #51)

- `dashboard.py --serve [--port N]` serves the page on 127.0.0.1 and
  prints its address with a token made for the run. The actions of the
  board become buttons: take runs `team.py claim`, give back the new
  `team.py give-back`, distribute the new `team.py suggest --propose`,
  approve the new `forge.py approve`, all as the person of the session.
  The page is made again on every load; Ctrl-C stops it.
- A request needs the token and the server's own `Host` (against DNS
  rebinding); an action is a JSON POST that also carries the token in a
  header and the server's `Origin`. Anything else gets 403; an unknown
  action or a target outside its pattern gets 400. It refuses to start
  in a CI or for a login that is no member.
- Give back and distribute write the owners on a new `plan/` branch from
  `origin/main`, in a temporary worktree, push it and open a pull request
  ready for review, so the clone the person works in is not touched.
  `check-records.py` lets a change that only moves owners in the
  inventory pass without a HISTORY line or a log entry; the `plan` class
  of the agreement still asks the leader.
- Security review: an independent pass found no confirmed finding. One
  needs validation, S-022 (a local service port, `project-template/scripts`),
  is closed in this change; the server also accepts only `127.0.0.1` as
  its Host. Hardening left as notes: a content security policy with a
  nonce, and approving the head the page showed (`commit_id`).
- Assumed: the token travels in the address (`?t=`), which stays in the
  browser's history of that computer; it dies with the run, and the page
  sends no referrer.

### 2026-12-08: the plan of phase S4, the dashboard for a team (#46)

- S4 started. Its four items have the acceptance criteria of
  [S-066](specs/S-066-team-dashboard.md): "Now in the team" and the Team
  sign in Today, the Distribution view, the local dashboard and the pace
  of the team in Cost and trust. They apply only to a team of two or
  more; a project of one keeps today's page.
- The order: S-066 first, which S-067 builds on; S-069 beside it; S-068
  last, since it acts on the repository and carries the security risk.
  B-011 goes with S-067, its first user. B-025, B-028 and B-043 go with
  the file they touch, and B-042 waits for Brahm's reading of D-048.
- B-044 fixed: `forge.py` reads the repository from the origin remote
  before it asks the service, so a session without GraphQL finds it.

### 2026-12-08: the pace of the team (S-069, #50)

- In a team, Cost and trust opens with the pace of the team: items done
  a week over eight weeks, and the medians of the last 30 days from
  claim to done, from ready to merge, and of the wait for agreement.
  Beside it, the load of each member (claims, open items, days a week,
  sessions in seven days) and the findings of the reviews by the agent
  that wrote the change.
- Claim to done reads the claim commit on `main`, so an item merged by a
  squash, which drops that commit, is not measured. The two others ask
  the service once per pull request; without it they say nothing was
  measured.
- `forge.agent` reads the `Agent:` line of a pull request.
- AC-11 now names what it measures: the wait for review is read as the
  time from ready to merge, the one the service gives without a call per
  review.

### 2026-12-08: the Distribution view (S-067, B-011, #48)

- In a team the dashboard has a fourth view, Distribution, as Brahm chose
  on the prototype (D-029): the agent's suggestion on top, with the
  sentence that asks the agent to write it, and below one column per
  member and one for the items without an owner, with the open items of
  the phase in progress.
- Each card shows the state, whether it is claimed and the page of its
  draft, the dependencies still open, and a sentence for its action:
  claim, give back, or redistribute. The approval of a proposal that
  waits for agreement is a link to its page, in "Your turn". The Team
  sign of Today now links here.
- B-011 closed: the addresses come from `forge.open_prs`, which now gives
  the branch of each pull request beside its page.
- Assumed, in the spec: a column is marked when its open items per day
  of capacity pass half again the team's mean, since the inventory has
  no estimate per item.

### 2026-12-08: phase S4 closes (#52)

- S4 delivered the dashboard of a team: Today in a team (S-066),
  Distribution (S-067), the local dashboard `--serve` (S-068) and the
  pace, load and findings per agent (S-069), in #46 to #51. Its backlog,
  B-025, B-028 and B-043, is done in #52.
- The code audit (`docs/audits/2026-12-08-s4.md`) found 2 high, 2 medium
  and 5 low. The two high and one medium are fixed here: D-052 now holds
  for a pull request opened with no class, and the pace asks the service
  in one search instead of three calls per merged pull request. The low
  ones moved to S5 (B-045, B-048).
- The security audit (quick, the change since S3) confirmed nothing.
  Of its three records that need validation, S-014's remaining case is
  fixed here; S-023 (Approve not bound to the head seen) and S-024 (the
  fingerprint ignores where a change sits) moved to S5 as B-046 and
  B-047. Its roles were not isolated: one agent ran finder, critic and
  verifier in turn.
- The estimate: S4 took 1 day of its 6. The correction of S3 (1 of 10)
  had not reached the forecast; both are applied now, so the plan is
  about 38 working days, between 22 and 67.
- No decision is left assumed and not contested. The kit is 0.6.0.

### 2026-12-08: the leader's time starts again with a new class (B-042, D-052, #49)

- Brahm chose that the `response_days` of the leader count again from
  the push that brings a class the last check had not seen (D-052). A
  class taken away does not start them again.
- `agreement.py` keeps the classes and the start in the state of its
  comment, which only the CI's account writes, reads it at the next run
  (`clock`), and `waits` reads it for the dashboard and the state. A
  comment from before has no start, and the time counts from the
  opening until the next run.
- The fake service of the test suite now reads an emptied comment as no
  comment, as the service would.

### 2026-12-08: the backlog of S4 (B-025, B-028, B-043, #52)

- B-025: `check-records.py` fails while history.tsv, snapshot.tsv or
  changes.tsv is committed in `docs/dashboard` and a kit-data branch
  exists, since the copy hides the record and the CI would push it back.
- B-028: `sessions.py` looks for the session in the members' files
  before asking who the member is, so the service is asked once a
  session, and a turn where it fails does not put the session in
  unknown.tsv beside its member's file. A session found later leaves
  unknown.tsv.
- B-043, finding 9: the review workflow keeps the last review of the
  same change only when it did not block, so a re-run asks the model
  again. Finding 11: `team.py remove` finds a handle line indented or in
  single quotes, and says so when it finds none. Finding 12:
  `forge.opened` takes the row of `open_prs`, so `waits` asks only for
  the events.

### 2026-12-08: the team grows (S-029, S-034, S-035, S-049, #40)

- `coop-kit member add|remove|leader|payer` and `team.py remove`,
  `leader` and `payer` change the team for a pull request and rewrite
  CODEOWNERS. When the second member joins, the installer asks whose
  account pays the automatic review and saves the ruleset of a team at
  once; when the team shrinks to one, it says to run `coop-kit github`
  after the merge, because less protection must wait for the merge.
- `coop-kit join` and the skill `join-project` prepare a collaborator
  and a machine: who they are, the records merge driver, the rules for
  their user, and the secret when their account pays the review. Join
  stops if a file of the project changed.
- D-050, chosen by Brahm: a member may declare `days_per_week` and
  `agent`; no other field enters, so D-046 holds for contacts.
- `[review] paid_by` names the account of the review (D-031); the
  template starts it at the leader.
- Logins compare without case (B-038); `update` and `existing` refuse
  `--member` (B-016). `write-setup-wizard` separates the project's steps
  from each member's (S-035).
- Left for the coordination pull request of S3: `team.py away` and the
  use of the capacity (S-065 stays `Partial`). Not tested: the ruleset
  that `coop-kit member add` saves on GitHub, which runs the same
  `setup-github.sh` the suite tests.

### 2026-12-08: split and distribute the work (S-021, S-063, S-064, #41)

- The skills `split-work` and `distribute-work`, called by
  `start-project` and `close-phase` in a team, and `team.py suggest`:
  one owner per area, the areas others depend on first, by the open work
  per day of capacity. Only the leader distributes; the owners go in a
  pull request.
- The `Agreement` check classes as `plan` a change of an owner that was
  set, or taking it away; taking an item without an owner is the claim
  and needs no class, so `plan-task-set` setting one's own owner waits
  for nobody.
- `docs/working-agreements.md` in the template, of the `rules` class:
  the size of a pull request, the time to review and 2 items in progress
  per person, which `claim-work` will read.
- The template's `AGENTS.md` lost three sentences that repeated others,
  to make room for the skills of the team in rule 2 within its limit.

### 2026-12-08: the rehearsal of two people, and the close of phase S3 (#45)

- The rehearsal ran on GitHub in `brahm/coop-kit-rehearsal`, a project
  made from the template, with Brahm's two accounts: `brahm` leads and
  `wagnerbrahm` joined through a pull request (#1 there). All seven
  steps passed: a claim of F-002 pushed `item/f-002` and its draft; the
  second claim of F-002 and a claim of F-003 before its dependency were
  refused; `away` pushed its signal branch and the leader's state showed
  it; the second account approved the pull request (#2 there), the merge
  ended the claim, `back` removed the signal, and the claim of F-003
  showed as "On what: wagnerbrahm F-003" in the leader's state.
- What it found, and where it went:
  - The draft of a claim holds only the claim commit, so the records
    check failed on it. Fixed: `checks.yml` skips that check on a draft
    and runs again at `ready_for_review`; `test-kit.sh` keeps both.
  - A clone made before the member's pull request was merged did not
    know the member, and the error did not say so. Fixed: the refusal of
    `team.py` names the login it read and suggests `git pull`.
  - The second account could not push until it accepted the invitation
    to the repository, signed in as itself; the leader's page shows the
    invitation but cannot accept it. `join-project` now says it.
  - `forge.repo_here` needs GraphQL, which an agent in the cloud lacks:
    B-044, to S4.
  - Folding the fragments of this phase broke a link: a fragment links
    from `docs/log/`, the log one level up. Fixed: `fragments.py log`
    takes one `../` off each link it folds.
  - The rehearsal's script set a git credential helper with `!` inside
    double quotes, which zsh expands; a matter of the script, not of the
    kit.
- Lesson L-005: steps written for the owner named GitHub buttons from
  memory, and the current screens have other names. `report-to-owner`
  now asks for the address of the page or a command instead.
- S3 closed with its backlog at zero: B-042, B-043 and B-044 are in S4.
  It took 1 day of its 10; the estimate stays at 52 working days,
  between 36 and 81, until a phase with real collaborators measures it.
- Brahm confirmed D-051 (B-035 dropped): each script keeps its own
  helpers.

### 2026-12-08: the audits that close S3, and their fixes (#44)

- The code audit of S3 ([2026-12-08-s3](audits/2026-12-08-s3.md))
  found one critical, two high, five medium and four low findings. The
  quick security audit (run 5) found four leads that need validation
  and carried S-014. Its roles ran in one context, so no lead had an
  independent validator; they are fixed instead of argued.
- Fixed: the claim's branch is lower case (`item/f-002`), since
  `check-pr.py` refuses capitals (D-045); a claim ends when its branch
  or its item reaches `main`, and its holder is the owner on the branch,
  so a handover moves it; `suggest` skips claimed items; `claim` and the
  state offer no item of a later phase (rule 5).
- Fixed: `coop-kit member add` saves no ruleset before the merge, since
  GitHub reads the code owners from `main`, where the leader who wrote
  the pull request was the only one; `coop-kit github` after the merge
  does it, as D-049 says.
- Fixed: a draft is never late and is left out of the waits;
  `agreement.yml` runs at `ready_for_review`.
- Security, S-018 to S-021: the review fingerprint is the patch-id of
  the whole diff the model reads; the workflow's inline Python runs with
  `-I`; a handoff note is followed only from a member; branch names reach
  the state only as an inventory id and a handle.
- Moved to S4: B-042 (the rest of S-014, which needs the owner's
  reading of D-048) and B-043 (low findings 9, 11 and 12).

### 2026-12-08: maintenance of S3 (B-021, B-032, B-035, B-036, B-037, B-039, B-040, B-041, #43)

- B-021: the review workflow reads the fingerprint of the change from
  its last comment and does not run the model while it is the same; the
  check keeps that review's verdict.
- B-036: a proposal waits from its last opening, reopening or exit from
  draft (`forge.opened`), for the state report and the dashboard.
- B-039: `agreement.waited` stops where the history stops, and the
  dashboard loads the waiting and the past proposals apart.
- B-032: the records driver hands to git licence lines both sides
  changed and text that is not UTF-8, splits rows on `\n` only; `ids.py
  renumber`, `sessions.py` and `records.py migrate` write through no link.
- B-037: every action of the workflows is pinned to a commit.
- B-035 dropped by D-051 (assumed): the scripts keep their own helpers,
  since the workflows run several of them alone.
- B-041: `phases.tsv` is classed by row (a status or a date waits for
  nobody); the dashboard is rebuilt on weekday mornings; a refused
  `kit-data` ruleset is reported on its own; `agreement.check` left
  `main`, and `agreed` and `waited` share one walk of the log.
- B-040: `tools/test-kit.sh` builds the dashboard of the crew (the cards
  and the stalled risk), runs the steps of `agreement.yml` and
  `propagation.yml` as written, and checks the ruleset that `coop-kit
  member add` saves for a team of two.

### 2026-12-08: coordinate the work of a team (S-016 to S-020, S-065, #42)

- `team.py claim` takes an item by pushing the branch `item/ID` without
  force: git refuses whoever comes second. It refuses an item of another
  owner, an open dependency, an item already claimed, a third claim (the
  limit of `docs/working-agreements.md`) and a clone with changes not
  committed, and opens a draft pull request when the service answers.
- `team.py away` and `back` keep an absence in the signal branch
  `away/HANDLE/DATE`; `suggest` leaves that person out.
- `scripts/overlap.py` and the state report: the person's next item,
  who is on what, who is away, stalled claims, the limit and up to three
  overlaps, all read from git as the last fetch saw it.
- The skills `claim-work`, `handoff-work` and `sync-with-main`;
  `close-task-set` now sends a moved `main` to `sync-with-main` and ends
  with the next item. To fit the new row of rule 2 in the template's
  `AGENTS.md`, rules 6 and 7 lost a few words.
- Decision, assumed in the spec: `sync-with-main` merges and never
  rebases, since a rebase of a shared branch needs a force push, which
  the ruleset refuses. The limit counts claims, not owners.
- B-027 and B-029 are done. Left undone: the dashboard reads the
  absences with S-066 (S4).

### 2026-12-08: the close of phase S2, agreement and propagation (#39)

- S2 delivered the `Agreement` check and its comment (#34, #35), the
  notice to the affected pull requests (#35), `propose-change` and the
  way round a silent leader (D-048, #36), what was agreed in `status.py`
  and the turn cards of the dashboard (#37), and the maintenance of the
  S1 audit (#38). The kit is 0.4.0.
- The security audit (quick, run-4) found nine leads, all checked by a
  verifier that did not find them, none run on GitHub. The serious one,
  S-013: the `Agreement` check runs the workflow of the pull request it
  judges, so in a team a pull request could pass its own required check
  and merge a change that waits for the leader with any one approval.
  Brahm chose D-049 among three options: code owner review stays on in a
  team, and `docs/team.toml` names a `deputy`, the second owner of the
  leader's files, by default the first member after the leader. The
  deputy alone can now approve a member's change to `.github/`, and a
  note's owner or the leader must approve a change to a note. Each team
  project runs `setup-github.sh --no-token` again; this repository has
  one member, and its ruleset does not change.
- Seven other leads were fixed here with their tests: decision text
  edited in place, agent plugin folders and `docs/review.md` outside the
  rules class, paths compared with their case, a base edit that kept a
  pass, the state line spoofed by a title, CODEOWNERS hand lines that
  overrode the leader, raw terminal escapes in `team.py` errors. S-014,
  the late path counted from the opening, went to B-036 (S3).
- The ponytail audit ([2026-12-08-s2](audits/2026-12-08-s2.md)) found
  15 findings; 1 to 6 and 13 were fixed here, among them a team of one
  that could never merge a bot's pull request and the review fingerprint
  that ignored indentation. The rest went to B-037 to B-041 in S3.
- Lesson L-004: a workflow that a pull request runs cannot guard that
  pull request; the guard is the test that keeps code owner review on.
- S2 took 1 day of its 8: the estimate is now 52 working days, between
  36 and 81.

### 2026-12-08: rule 3 in a team, and the proposal (S-022, S-023, S-042, S-059, #36)

- Rule 3 of `AGENTS.md` (template and project) gained a team section:
  the owner's part is decided by the approval of the pull request, what
  is assumed is confirmed by it, the how waits for nobody, and silence is
  never agreement. The copies in `user-level/`, `desktop/`, `README.md`
  and `LEIA-ME.md` changed with it.
- New skill `propose-change`, named by rule 2, `plan-task-set` and
  `record-decision`. A change of scope above `proposal_days`, or of the
  plan or the architecture, goes first in a pull request of records only
  (S-042).
- The `Agreement` check tells the author, after `response_days` working
  days without the leader, whom else to ask, or to tell the owner the
  proposal is late (S-059).
- D-048, assumed and then confirmed by Brahm: past `response_days`, the term beside `leader` in a
  policy counts the others but the leader and needs at least one of
  them. The plan read `all` with the leader in it, which made the way
  round a silent leader impossible; a first version opened that way at
  once, and the test of a team of three showed it let one collaborator
  agree to a change of scope.
- Left undone: the notice of `status.py` for a late proposal (S-059 stays
  `Partial`) goes with S-060 in the next pull request of this phase.

### 2026-12-08: the notice of an agreed change (S-045, S-047, B-010, #35)

- `forge.py` gained `comment` (posts the CI's comment on a pull request,
  or updates its own), `open_prs`, `files` and `label` (B-010).
- In a team, the `Agreement` check keeps one comment on the pull request
  with each class, who must agree and the assumed decisions that
  approving confirms (S-047, D-019).
- `propagation.yml`: after a push to `main` that holds a class, each open
  pull request that changes one of the same files gets a comment and the
  label `needs-sync`; the label comes off once the pull request has
  `main` in its history (S-045).
- Assumed, in the spec S-045: a pull request is affected when it changes
  a file the agreed change changed.
- `synced` runs on `pull_request_target`, so it can take the label off a
  fork's pull request; it runs the base branch's script and reads the
  pull request's commits only as data.
- Left undone: nothing of these rows. The check at the sync, which fails
  on a row that left the scope or a replaced decision, is S-017 (S3).
- The check failed on this pull request: the base's `agreement.py` did not
  know `--comment`. The workflow now passes the flag only when the base's
  script lists it, and lesson L-003 records the skew, which had already
  failed #34.

### 2026-12-08: maintenance of S2 (B-026, B-030, B-031, B-033, #38)

- The review fingerprint is now the `git patch-id --stable` of the diff
  with its usual context: a merge of main still leaves it alone, and an
  added line moved in its file now needs a new review (B-026). Its test
  failed with the old fingerprint first.
- The records driver gained tests for a row deleted on one side and
  changed on the other, a row deleted on one side only, and differing
  headers (B-030, the part of the tests).
- `fragments.py history` folds a section of the same version marked
  (unreleased) instead of refusing it (B-031).
- B-033: `setup-github.sh` checks the project's team file with the kit's
  own `team.py`, so a project's older copy no longer decides the
  ruleset, and a team that does not pass the check still saves none (a
  first try read only the size, and test-kit caught that it saved a
  ruleset for a team whose leader was not a member); `install.sh`
  prints a looked-at leader without control characters; `team.py
  codeowners --write` keeps the lines written by hand and leaves out
  notes whose owner is not a member or whose path would break the file;
  `checks.yml`, `dashboard.yml`, `agreement.yml` and `propagation.yml`
  pin their actions by commit.
- Left undone: the helpers written in several scripts (the other half of
  B-030) move to S3 as B-035, since S3 rewrites several of those scripts.

### 2026-12-08: the ruleset of kit-data on a personal repository (#32)

- `setup-github.sh` failed on this repository with "Actor GitHub
  Actions integration must be part of the ruleset source or owner
  organization": GitHub takes an app as the bypass of a ruleset only in
  a repository of an organization.
- Brahm chose to block deletion and force pushes of `kit-data` on a
  personal repository, which needs no bypass (D-047). `forge.py` asks
  GitHub who owns the repository and keeps the full ruleset, with
  GitHub Actions and the admins as its only bypass, for organizations.
- Left undone: Brahm runs `scripts/setup-github.sh --no-token` again
  after the merge (B-034).

### 2026-12-08: the ruleset of kit-data saved on GitHub (#33)

- Brahm ran `scripts/setup-github.sh --no-token` after #32, and
  `gh api repos/brahm/project-kit-co-op/rules/branches/kit-data` lists
  `deletion` and `non_fast_forward`. B-034 is done and the security lead
  S-008 is fixed.

### 2026-12-08: the Agreement check (S-040, S-041, #34)

- `scripts/agreement.py` classes a change by its diff against the base,
  never by what its author declares, and `.github/workflows/agreement.yml`
  runs it from a checkout of the base branch on every pull request and
  every review. `setup-github.sh` makes `Agreement` a required check.
- Three security leads of the S0 audit are fixed: the required checks
  count only from GitHub Actions (S-004, B-022), a push after an
  approval dismisses it in a team (S-005, B-012), and the automatic
  review reads its instructions from the base branch (S-007, B-024).
  B-013 closes too: a change of the rules class now waits for the leader.
- Assumed: a push dismissing the approval follows D-018 (main only holds
  what was agreed); the manifests of dependencies are a fixed list.
- Left undone: the comment listing the assumed decisions (S-047) and
  the notice to affected pull requests (S-045), next with B-010.

The first run of the check failed on this pull request itself: the base
branch had no `scripts/agreement.py` yet. The workflow now passes with a
notice when the base has no checker, since no agreement is in force there.

### 2026-12-08: what was agreed, whose turn it is, and the wait (S-044, S-046, S-059, S-060, #37)

- `agreement.py` gained `agreed` (the commits of a branch that hold a
  class), `waits` (the open pull requests that wait, read from the
  comment of their check, which now ends with a hidden state line),
  `movers` (who can move one, by the policy and D-048) and `waited` (the
  wait of the merged ones). `forge.open_prs` returns the number, title,
  author and opening date.
- In a team, `status.py` lists what was agreed since the last session of
  the clone or the base of the branch, what it touches of the branch,
  and the proposals that wait for the member or that they wait on, with
  the step of `propose-change` past `response_days`. This closes S-059.
- In a team, the dashboard shows each waiting proposal in Your turn and
  the risk of stalled proposals with the median wait per class.
- Left undone: choosing the person in the browser belongs to the team
  dashboard (S-066), later in the plan.

### 2026-12-08: the close of phase S1, records without conflict (#31)

- The root project runs the kit 0.3.0: the template's S1 scripts and
  workflows, `records.py migrate` run on its own records (47 decision
  pages, sessions in `sessions/brahm.tsv`, the history on `kit-data`,
  pushed to GitHub), and rules 20 to 22 rewritten for the CI's record,
  `docs/log/` and HISTORY.md, which this repository keeps writing by
  hand because the tools read the kit's version from it.
- The ponytail audit ([2026-12-08-s1](audits/2026-12-08-s1.md))
  found 15 findings. Fixed here: the record job failed from its second
  run, `migrate` could lose a decision whose row its pattern missed or
  skip the table when a page existed, and `kit-data` was local only.
  The other eleven went to B-025 to B-033 in S2, S3 and S4, or were
  already B-013.
- The security audit (quick, run-3) confirmed nothing. One lead needs
  validation, S-008: `kit-data` had no ruleset. Brahm confirmed D-047
  with the ruleset `coop-kit: kit-data`, which `setup-github.sh` now
  saves, with GitHub Actions and the admins as the only bypass. It
  holds on this repository once Brahm runs the script (B-034, S2).
- Lesson L-002: a commit subject of 73 characters failed the CI of #29;
  `close-task-set` now runs `check-pr.py` before a pull request opens.
- S1 took 1 day of its 7: the estimate is now 59 working days, between
  43 and 88.

### 2026-12-08: converting the records of an older kit (S-050, #30)

- `records.py migrate` takes a project's records to the formats of S1:
  the new columns filled with `-`, a page per decision built from the
  table and the log's section of reasons (which it removes), the
  sessions moved to the leader's file, and the dashboard's history
  committed to a local `kit-data` branch to push.
- The dashboard reads the local `kit-data` branch when `origin` has none
  yet, so a converted project shows its history before the push.
- `update-from-template` runs it after taking the scripts.
- A dry run on this repository's own records found two gaps before the
  merge: a heading that names a range ("D-004 to D-012") gave pages to
  its two ends only, and a subsection naming no decision was dropped
  with the section. Ranges are expanded, a shared section follows the
  row's own sentence on each page, and a subsection with no id stays in
  the log. The test covers both.
- Nothing left undone. This repository is its first real user, at the
  close of S1.

### 2026-12-08: owners for the notes of the brain (S-015, #28)

- A note can have an `Owner: HANDLE` line. `team.py codeowners` writes a
  CODEOWNERS line for each owned note, so the service asks the owner to
  review any change made by someone else. `brain.py check` refuses an
  owner outside the team, and an owned note CODEOWNERS does not name.
- The owner is per note: the notes sit in one folder, so an owner per
  folder had nothing to apply to.
- Using CODEOWNERS means giving a note an owner changes `.github/`,
  which the leader reviews. Recorded in the spec's assumptions.
- Nothing left undone.

### 2026-12-08: sessions per person (S-014, #27)

- `sessions.py` writes each session to the file of its member,
  `docs/dashboard/sessions/HANDLE.tsv`, as D-021 asked. A team of one
  writes to the leader's file without asking the service; a larger team
  asks `team.py who`, and a session nobody can be named for goes to
  `unknown.tsv`.
- `record_sessions = false` in `docs/team.toml` turns the record off,
  and `team.py check` refuses another value.
- The dashboard reads the folder and the older single file, so projects
  made before this version keep their history.
- A first version marked the call to the service with a `shortcut:`
  comment in the template, which put a shortcut in the ledger of every
  new project; the test of the ledger caught it and the comment became a
  plain one.
- Nothing left undone. A view per person on the dashboard is not part of
  the item.

### 2026-12-08: the scope ledger by change (S-043, #26)

- The ledger already stored each change as a count, not a total, so
  parallel pull requests add up; what was missing was which items. Rows
  now have `change` (`+ID`/`-ID`) and `branch`. `--scope` fills them by
  comparing the inventory with the merge base.
- `check-records.py` compares the items that entered or left the scope
  in the change with those its new ledger rows name. A swap of one item
  for another, which kept the count and passed every check, now fails.
- The row keeps the branch rather than the pull request, whose number
  does not exist when the row is written (spec S-043).
- Nothing left undone.

### 2026-12-08: the owner and the dependencies of each item (S-062, #25)

- The inventory of the template gains `owner` and `depends`, after
  `phase`, as D-025 asked. `check-records.py` checks them on every run:
  the owner must be in `docs/team.toml` or `-`, each dependency must
  exist, and a circle is named with its items.
- `plan-task-set` reads the dependencies before the work and writes the
  owner; `defer-work` empties the owner of an item that moves whole.
- Nothing left undone. Claiming and suggesting items are S3 work, and
  existing inventories get the columns through S-050.

### 2026-12-08: the record TSVs joined by id (S-012, #24)

- New `scripts/records.py`, a merge driver for the record TSVs. A row
  is known by its first column, or by the whole line in a ledger led by
  a date. A change from one side is taken, the same change from both
  once, and two different changes of one row are a conflict. With
  `merge=union` the row came out twice and a deleted one came back.
- git keeps a driver in the clone's config, which a clone does not
  carry, so `status.py` runs `records.py install` at every session
  start. The driver that runs is a copy in the git directory, so a
  branch being merged cannot swap it for its own.
- The backlog has an `owner` column, checked against `docs/team.toml`.
- A test that relied on union, two branches taking the same inventory id,
  now expects a conflict at the merge; the check that names an id used
  twice is still tested on a file joined without the driver.
- Nothing left undone. Existing backlogs get the column through
  `records.py migrate` (S-050).

### 2026-12-08: the HISTORY and the log as fragments (S-011, #23)

- A set of tasks now writes its HISTORY lines in `changes/NAME.md` and
  its log entry in `docs/log/NAME.md`, named by the date and the branch.
  `.gitattributes` already joined the two files when git merges, but
  GitHub's merge button does not read it, and two pull requests that
  added at the same place showed a conflict. Separate files have none.
- New `scripts/fragments.py`: `check` refuses a malformed fragment (in
  `check-all.sh` and the CI), `log` folds the entries into the timeline
  at the close of a phase, and `history VERSION` writes a release from
  them, taking in the lines of a section still headed "(unreleased)" so
  that a project's existing history is kept.
- `check-records.py` takes a fragment for its record. `brain.py`,
  `check-docs.py`, `ids.py` and the review fingerprint treat the
  fragments as they treat the records. Rules 21 and 22, `close-task-set`,
  `close-phase`, the pull request form and the READMEs say where to write.
- Nothing left undone. This repository moves to fragments with its other
  records when S1 closes (S-050).

### 2026-12-08: the dashboard recorded by the CI (S-013, #22)

- A pull request no longer runs `dashboard.py --record`. After each
  merge into `main`, a job of `checks.yml` runs it and commits
  `history.tsv`, `snapshot.tsv` and `changes.tsv` to the branch
  `kit-data` with git's plumbing, so the working tree of the CI is never
  committed. `dashboard.py` reads the three from `docs/dashboard/` when
  they are there (a project without the CI) and from `origin/kit-data`
  otherwise; the Pages workflow fetches that branch before building.
- `check-records.py` lost its first check, `status.py` its line on
  changes not recorded, and rule 20 of the template's `AGENTS.md` now
  says that the CI records the dashboard.
- The start of the scope ledger was written by the first `--record` of
  `start-project`; it is now written by the first `--scope` of a project
  whose ledger is empty.
- Assumed: the branch is `kit-data`, written only by the CI with the
  workflow's token and not under a ruleset (D-047). Brahm confirms or
  replaces it.

### 2026-12-08: one page per decision (S-009, #21)

- A decision of the template is a page, `docs/decisions/D-nnn.md`, with
  its date, status, who proposed it and its pull request, and the
  paragraphs Decision, Why, What followed and Consequences.
  `scripts/decisions.py index` writes the tables of `docs/decisions.md`
  from the pages, so the dashboard, `status.py`, `check-docs.py` and the
  automatic review read the index as before.
- The reasons of a decision move from the project log to its page; the
  template's log keeps "What changed direction". `record-decision` and
  `start-project` write pages, and `ids.py renumber` renames one.
- Without `docs/decisions/` the index is left alone, so a project made
  before this change keeps its table until S-050 converts it. This
  repository is converted when S1 closes.

### 2026-12-08: the ids of the records across branches (S-010, #20)

- Phase S1 started. `scripts/ids.py` reads the registers of `D-`, `B-`,
  `L-` and the inventory's prefixes in the working tree and in every
  branch pushed to `origin`: `next` gives the number above all of them,
  `check` names an id this branch added that `main` or another branch
  added too since they parted, and `renumber` moves a row and its
  citations, refusing once `main` is in (the two rows could no longer be
  told apart).
- The skills that add a row take the id from `next`, and
  `close-task-set` runs `check` before taking `main`. No check in the
  CI: `check-docs.py` already refuses a repeated id on the merge result.
- The template's version moves to 0.3.0, unreleased, for S1 (D-041).

### 2026-12-08: the close of phase S0 (#19)

- Pull requests #9 to #18 were merged into `main` in order, with
  Brahm's approval. The ruleset of `main` (B-005) could not be written
  from the agent's environment, whose proxy refuses that call; Brahm ran
  `scripts/setup-github.sh` with the three required checks on his
  machine. The API shows "coop-kit: main" active on the default branch:
  changes by pull request only, the review, records and kit-test checks
  required, the code owner's review for the files that judge a change,
  and the admins' bypass through a pull request. B-005 is done and S0
  closes with its backlog at zero.
- The estimate: S0 took 2 days of its 7, because its items were scripts
  and checks the plan had already specified. The total goes from about
  70 days to about 65 (49 to 94), again without extrapolating the saving
  to the other phases.
- The two audits of the close ran: `ponytail-audit`
  ([audits/2026-12-08.md](audits/2026-12-08.md): one high, seven
  medium, four low) and `security-audit`, quick, on the changes since
  K0 (nothing confirmed, four leads needing validation, S-004 to S-007).
- Fixed in this phase: the review fingerprint now leaves out the
  context, the blob hashes and the line numbers, so taking `main` into a
  pull request keeps its review (B-014, with a step of the team
  scenario that failed before); the checks run again on an edited
  description (B-017); `close-task-set` names the `Requested-by` and
  `Agent` lines (B-018); `init-project.sh` guesses the leader from the
  login of `gh` first (B-019); a member given to a run again of
  `install.sh new` is added, and `team.py add` skips one already there
  (B-015); `install.sh detect` reads `team.toml` as data and
  `setup-github.sh` uses the kit's own `forge.py`, so neither runs a
  script of the folder it was pointed at (S-006, B-023).
- The kit that runs this repository is now the template of 0.2.0, with
  `docs/team.toml` (a team of one, Brahm the leader), `forge.py`,
  `team.py`, `check-pr.py` and the conventions check in the CI. The
  root `AGENTS.md` keeps its own introduction.
- 0.2.0 is dated in HISTORY.md: S0 is the phase of that minor step
  (D-041).
- Left for later phases: `--member` on `update` and `existing` (B-016,
  S3), the review that runs the model again on an unchanged change
  (B-021, S3), the security leads S-004 and S-007 (B-022, B-024, S2),
  `setup-github.sh` on a project made before 0.2.0 (B-020, S6).

### 2026-12-08: a clone made on Windows (S-006, S-007)

- The template's `.gitattributes` starts with `* text=auto eol=lf`, so
  the scripts keep LF line ends even in a clone made on Windows.
- `check-docs.py`, run by `check-all.sh` and the CI, fails when
  `.agents/skills` or `.pi/skills` is neither a link to `.claude/skills`
  nor an equal copy: a copy (`init-project.sh --copy`) that lags, or a
  link that a clone without links turned into a file. The message gives
  the command that fixes it. The plan's other way, a fix at `join` (S3),
  is not needed with this check.

### 2026-12-08: the three security leads of K0 (B-007 to B-009)

- S-001 is confirmed, medium, and fixed. Run locally with a scratch
  home, `install.sh existing` on a repository whose `.claude` linked to
  that home's `.claude` wrote the kit's allow list and hooks into the
  user's own `settings.json`. Those hooks then run in every project the
  user opens. The merge of the installer now writes nothing whose real
  path leaves the project and lists it as left alone, and the choice of
  the cross review checks the same before it writes. The kit test tries
  both with links to outside files.
- S-002 and S-003 are rejected. Both need a pull request from a branch
  of the repository itself, since GitHub gives no secrets to a fork and
  the review skips one. Its author therefore has write access, and the
  `pull_request` event runs the workflow of the pull request itself, so
  they could change `review.yml` directly to the same end. Neither
  crosses a boundary that write access has not already crossed; under
  D-014 every collaborator has it. What is left: an automation token
  with write access but without the `workflow` scope could reach the
  token of the review through the fallback or through the checkout's
  settings. The kit gives such a token to nobody, so this is noted here
  and not built against.

### 2026-12-08: the team scenario of the test suite (S-080)

- `tools/test-kit.sh` makes a project of two members, ana (the leader)
  and bia, on a local bare remote with a clone for each. Both branches
  add a HISTORY line and a project log entry at the same place. Ana's is
  merged first, and Bia's takes `main` in without a conflict, keeping
  both, so the `merge=union` of the records is tested across clones.
- A fake GitHub CLI answers the reviews of each pull request from a file.
  `team.py agreement` refuses Bia's change of scope with no approval and
  accepts it with Ana's, read through `forge.py approvals`. `check-pr.py`
  passes on Bia's branch.
- The claim of an item (S-016) and the sync with `main` (S-017) add
  their tests to this scenario in S3.

### 2026-12-08: the conventions of a pull request (S-008)

- The template's pull request form starts with `Requested-by: LOGIN`
  and `Agent: NAME`. `scripts/check-pr.py` fails a pull request whose
  `Requested-by` is missing or not a member of `docs/team.toml`, whose
  `Agent` is missing, whose branch is `main` or not in lower case
  letters, digits, `.`, `_`, `-` and `/` (D-045), or whose commits have
  a subject that is empty or longer than 72 characters.
- `checks.yml` runs it on every pull request not opened by a bot. The
  description reaches it only through the environment, and the kit test
  fails if a `run` line of the workflow expands text of the pull
  request.
- `CONTRIBUTING.md` of the template states the four conventions.
- This repository's own pull requests do not carry the two lines yet:
  its kit takes them with the template of 0.2.0, at the close of S0.

### 2026-12-08: the installer knows the team (S-004)

- `install.sh` takes `--leader` (passed to `init-project.sh`) and
  `--member`, once per person, which `team.py add` writes into
  `docs/team.toml` with the leader's language and time zone. A member
  that is not a login stops the installer.
- With GitHub, the leader is the login `gh` is signed in as, which
  closes the low point of the review of S-001: the owner of `--repo`
  may be an organisation.
- `detect` and `auto` show a line `Team:`: the team of a project that
  has one, the one the plan will write, or that a project of an older
  kit has none yet.
- A team of two or more gets a warning in capitals where nothing stops
  a merge without another person's approval: from the installer without
  GitHub, and from `setup-github.sh` when the ruleset is not saved.
- The three manuals name the options, and `INSTALL.md` and
  `INSTALACAO.md` show the line `Team:`.

### 2026-12-08: the protection of main by the size of the team (S-003)

- `setup-github.sh` reads the size of the team (`team.py size`) and
  writes the ruleset through `forge.py protect`. With one member the
  ruleset is the one of 0.1.0. From two on: one approval, required checks
  on a branch up to date with `main`, and no bypass.
- In a team the code owner's review is not required: the leader is the
  one code owner and could never approve their own change, so the
  approval of another person guards those files instead.
- A team that cannot be read writes no ruleset, and the script says
  why; it never falls back to the weaker protection.
- Moved to S2: in a team, the files that judge a change need another
  person's approval but not the leader's until S-041 (B-013, a medium
  point of the review), and whether a push after the approval dismisses
  it (B-012),
  which the `Agreement` check decides. Running the script again when
  someone joins is S-029 (S3); until then the leader runs it.

### 2026-12-07: the review gate in the CI (S-005, B-006)

- `checks.yml` of the template and of this repository gains a step that
  fails a pull request whose code has no review recorded, or whose last
  review left a critical or high finding open. It runs `review.py check
  --strict` on the pull request's own commit (`--head`), since the CI
  checks out a merge commit, and a mistake of the check fails it instead
  of letting it pass. It is a step of the job that `setup-github.sh`
  already requires, so no ruleset changes its list.
- The same job now runs `team.py check`, `security.py check` and
  `brain.py check`, as `check-all.sh` does (B-006). This repository's
  copy leaves `team.py` out until its kit takes the template of 0.2.0.
- The local hooks keep refusing `gh pr create` without a review: in
  Claude Code a hook that lets the command through shows nothing to the
  agent. Brahm chose to keep the refusal (D-044), so S-005 is done.
- B-005 (the kit test as a required check here) waits for S-003, the
  protection of `main`, which writes the ruleset.

### 2026-12-07: the team, team.toml and team.py (S-001, S-002)

- The template has `docs/team.toml`, as the plan drew it, plus an
  optional `email` per member (D-042). `init-project.sh` fills it with
  one member, the leader, whose login comes from `--leader`, otherwise
  from the owner of `--repo`, otherwise from the git user, and refuses
  one that is not a login.
- `scripts/team.py` checks the file in `check-all.sh`, says who the
  collaborator of a session is (`who`), who must agree to a change of a
  class and whether the approvals given hold (`agreement`), and writes
  `.github/CODEOWNERS`, now with `docs/team.toml` among the files that
  wait for the leader. A team of one agrees to everything by itself.
- `forge.py` gained `login`, for `who`.
- "The owner" of the rules is the leader, said once at the top of the
  template's `AGENTS.md` and of the user-level rules (D-043). The
  desktop instructions keep "the owner": a Claude Project without a
  repository has one collaborator (D-022).
- Read in the plan: `all` is all the other collaborators, the leader
  among them, so `leader or all` asks the leader of anyone else until
  S-059 (S2) lets the others suffice after `response_days`. The spec
  says so.
- Left undone: nothing of S-001 and S-002. The team section of the rules
  is S-022, and `install.sh --leader --member` is S-004.

### 2026-12-07: the service layer, forge.py (S-048)

- `project-template/scripts/forge.py` is the one place where the
  template's scripts talk to the repository service, with the GitHub
  backend through `gh`. It gives the repository of the folder, the
  recent pull requests, who approves a pull request now, the comments of
  the CI's own account, a secret (read through a pipe) and the ruleset
  of `main`, which takes a number of approvals for S-003.
- `dashboard.py`, `review.py record --ci` and `setup-github.sh` go
  through it. `setup-github.sh` keeps only the sign-in of the GitHub CLI.
  The GitHub workflows keep their own `gh` calls, because the GitLab
  backend rewrites the CI anyway (S-054).
- The criteria are in `docs/specs/S-048-forge.md`. The kit test gains a
  step that fails when a script calls the service's CLI itself, and
  checks the approvals (a comment keeps one, a request for changes or a
  dismissal ends it) and the pull requests on canned answers.
- Left undone: posting a comment (B-010, S2, for the notice of S-045)
  and the addresses for the dashboard's buttons (B-011, S4). Neither has
  a user yet.
- The limit "GitHub only" is a plain comment, not a `shortcut:` marker:
  a marker in the template would put it in the ledger of every project
  made from it.

### 2026-12-07: phase S0 started, the installed kit updated (B-003)

- Phase S0 started after pull request 8 closed K0. HISTORY.md opens
  0.2.0 (unreleased) and the template's `docs/kit.md` takes it (D-041).
- The kit that runs this repository went from the template of 1.22.0
  to the template of 0.1.0: the changes the template had since 1.22.0
  were applied to the root files with a three-way merge, keeping what
  was fitted here. In: `.gitattributes` with the records joined by
  `merge=union`, `scripts/dashboard.py` and `scripts/check-docs.py`,
  the skill `close-task-set`, the ruleset name `coop-kit: main` of
  `scripts/setup-github.sh`, and the dashboard README. `docs/kit.md`
  now names this repository as its template, version 0.1.0.
- `scope.tsv` was rewritten by the next `--record` to the format of
  1.23.0, which stores the items each change adds or cuts instead of
  the total; the totals stayed the same (76 items).
- Left out: nothing of the template's changes. The template's own
  `scope.tsv` header is not taken, since that file is the project's.

### 2026-12-07: phase K0 closed

- Pull requests 3 to 7 entered `main` at Brahm's request, in order, as
  merge commits. K0 had its 7 items done and its backlog at zero.
- The audit of the repository (`docs/audits/2026-12-07.md`) found
  nothing critical or high, 8 medium and 5 low. Six were fixed in the
  pull request of the close: `coop-kit github` now refuses a project of
  the original, the refusal is tested on every command, a check refuses
  a line of the product that keeps the original's names, the section
  "Two kits" of `AGENTS.md` points to the original's rules for changing
  the product, and two lines of `docs/upstream.md` were corrected. Four
  moved to S0 (B-003 to B-006).
- The security audit (`quick`, the whole repository, the first one)
  confirmed nothing and left three leads that need a fact from outside
  the source, registered as S-001 to S-003 in `docs/security` and moved
  to S0 as B-007 to B-009. It ended `incomplete`: one candidate was not
  validated within its budget of 14 agents, and its roles ran one after
  the other in one context, not isolated. The next audit takes both.
- The estimate: K0 took 1 day of its 7, because the import and the
  renames were mechanical. The total went from about 76 days to about 70
  (54 to 99), without extrapolating the saving to the other phases.
- Brahm answered the questions of the close: D-035 and D-039 confirmed,
  D-034 replaced by D-040 (a fork of the original), and the version
  moves one minor step per phase (D-041), so K0 closes as 0.1.0. The
  installed kit stays at 1.22.0 until B-003.

### 2026-12-08: B-002 done in the original, and 1.23.1 taken

- Brahm chose to fix B-002 in the original. Pull request 44 of
  brahm/project-kit has its installer refuse a project of the Co-op kit,
  as version 1.23.1; Brahm approved it and asked for the merge.
- 1.23.1 came in by the routine. Its only change is that refusal, which
  has no place in the Co-op installer, so every file it touched kept the
  Co-op side; `docs/kit.md` now names 1.23.1 as the original.
- Neither kit goes over the other's projects now (S-073). The backlog of
  K0 is at zero.

### 2026-12-08: version 1.23.0 of the original taken

- The original released 1.23.0 the same day, which keeps the records
  right when pull requests run in parallel. It came in by the routine of
  `docs/upstream.md`, the first time it ran (S-077): one commit on
  `upstream/project-kit`, then a merge into a work branch.
- Five files conflicted, each solved by the table of `docs/upstream.md`.
  The original's new rule for a pull request that another overtook
  became a line of "Two kits in one repository" in `AGENTS.md`.
- The original's test of the order of the versions in `HISTORY.md`
  failed on 0.1.0 above 1.23.0. It now checks the two runs apart, cut at
  the version of the original that `docs/kit.md` names, which also
  catches that row going stale.
- Not done here: the kit installed at the root, which runs this project,
  stays at 1.22.0. Taking 1.23.0 there is the `update-from-template`
  skill, in a pull request of its own.

### 2026-12-08: the README and the manuals of the Co-op kit

- README.md and LEIA-ME.md open with what the Co-op kit is and what
  version 0.1.0 holds, add teams to "Who it is for", and gain a section
  on when the original is the better choice. The rest stays the
  original's text, which describes what both kits share, so that each
  new version of the original still merges (S-076).
- The manuals and the agent's procedure use the Co-op name, and say
  that a project of the original is left as it is.
- The landing page is not published until phase S7. The links to the
  guides go to the original's site, with a note to type `coop-kit`
  where they say `agent-kit`, and the Website link was taken out
  (assumed: the address of the Co-op site would show nothing).

### 2026-12-08: the checks of the kit under the new name

- The automatic review of the CI read the template's decision log, which
  is empty, and its review page and scripts. `tools/build-kit.py` now
  keeps the template's paths, so the review of this repository reads the
  pages and scripts of the kit installed at its root, as in any project
  (B-001). It already wrote in Brazilian Portuguese; the backlog row was
  wrong on that point.
- With the suite passing under the new name, S-074 is done.

### 2026-12-08: the name, the version and both kits on one machine

- Brahm approved pull requests 1 and 2 and asked for the merge. Both
  entered `main` as merge commits, so that the branch
  `upstream/project-kit` stays in the history of `main` and the next
  version of the original merges against it.
- The kit is named Project Kit Co-op in the template, the installer,
  the manuals and the tools, and starts at 0.1.0 (S-072). `docs/kit.md`
  of a project names the version of the original the kit stands on.
- Both kits install on one machine (S-073): the command, the folder,
  the variables, the markers, the adoption branch and the ruleset of
  the Co-op kit have names of their own. Next to the original's, the
  rules for the user are written once (D-039, assumed), and the
  installer leaves a project of the original as it is and says so.
- The test suite gained a test of each, and checks the landing page
  against the last version released, since `HISTORY.md` now starts
  with the unreleased 0.1.0.
- Left undone: the original's installer still goes over a project of
  the Co-op kit. That needs a pull request to brahm/project-kit, and
  moved to the end of K0 (B-002).

### 2026-12-07: the licence of the kit

- The project's own files went from Apache-2.0 to MIT, the licence
  Brahm chose (D-037), in their headers and in the default of
  `REUSE.toml` (S-075). The imported tree was already credited to the
  original under MIT, and the adapted skills keep their licences.
- `reuse lint` passes on 302 files.

### 2026-12-07: the source of the original imported

- The files of Project Kit 1.22.0 came in as one commit on the branch
  `upstream/project-kit`, merged into `main` (S-038). Eight paths
  existed in both trees; each was settled by a rule written in
  [upstream.md](upstream.md).
- The original's test suite, `tools/test-kit.sh`, passes on the merged
  tree, and the CI runs it (`kit.yml`).
- The original's `site.yml` stayed out: it would publish the original's
  landing page here and share GitHub Pages with the dashboard. It comes
  back with S-079.
- The README and LEIA-ME are the original's with a note on top, because
  the test suite and the landing page read the skills from them. Their
  text for the Co-op kit is S-076, in this phase.
- The project's checks (`check-backlog.py`, `ponytail.py`,
  `check-docs.py`) now leave out the product's placeholders and the test
  suite's planted markers.
- Left for later in K0: the automatic review in the CI reads the
  template's decisions instead of this project's (B-001, with S-074).

### 2026-12-07: the plan approved, and phase K0 started

- Brahm approved the plan for development (D-038): "plan approved, you
  can start implementing".
- The approved state became the first commit of `main` in
  brahm/project-kit-co-op, with no earlier history. The first
  repository, brahm/project-kit-for-crews, keeps the history up to here.
- Phase K0, the base of the kit, started.

### 2026-12-07: a kit of its own, named Project Kit Co-op

- Brahm answered the list of decisions that waited for them. They
  replaced three: the version for teams is a separate kit (D-030), the
  team decides whose account pays the automatic review (D-031), and the
  repository is in English with a Portuguese version (D-032). They
  confirmed the others (D-011, D-012, D-017 to D-022, D-025 to D-028)
  and the order of the phases, with the agreement before the division
  of the work.
- The project was named Project Kit for Crews and, sixteen minutes
  later, Project Kit Co-op, in a new repository,
  brahm/project-kit-co-op, created to start with no history of versions
  or pull requests (D-033). No pull request and no version is opened
  before the plan is approved for development (D-036).
- The plan was redone for a separate kit, in [plan.md](plan.md): the
  repository in the mould of the original, the import of the source of
  1.22.0, both kits on one machine, the routine to follow the original
  and the migration of a project from the original. Assumed, waiting for
  confirmation, D-034 and D-035.
- The inventory went from 65 to 76 items in scope and from eight to
  nine phases: K0, the base of the kit, comes before S0. The estimate
  went from 62 to 76 working days.
- The records of the project were translated to English. The plan file
  became `docs/plan.md` and the inventory `docs/inventory/main.tsv`, so
  that a file name no longer carries the name of the project.
- A lesson was recorded (L-001): three choices about the goal had been
  filed as assumed and waited five days.
- Pull request 1 of the first repository, the update of the installed
  kit to 1.22.0, was closed without merge at Brahm's request. That
  update is part of the state the new repository starts from.
- Brahm chose the MIT licence for the kit, the same as the original
  (D-037).
- Nothing was left open but the approval of the plan. Nothing was
  pushed to the new repository.

### 2026-12-07: the plan read again by the purpose, and the prototype of the dashboard

- Brahm said what each version is for (D-024) and asked for the plan to
  be judged by that purpose, for a search of what already exists and
  for the dashboard taken to a project of several collaborators, with
  actions and mockups.
- The plan gained the division and the distribution of the work, the
  capacity of each collaborator, the team dashboard and the comparison
  with eight similar tools.
- The clickable prototype of the dashboard stayed in the branch
  `prototype/painel-do-time`: four views and three forms of distributing
  the work. Brahm chose to join two: the agent's suggestion on top and
  the board per person below (D-029).
- Assumed, waiting for confirmation, D-025 to D-028.
- The inventory went from 57 to 65 items in scope, and from seven to
  eight phases: S4 is the team dashboard, and the phases of contracts,
  of services and of the pilot became S5, S6 and S7. The estimate went
  from 51 to 62 working days.
- Nothing was left behind. The plan stayed on a branch stacked on the
  pull request of the update to 1.22.0, with no pull request of its
  own.

### 2026-12-07: plan for several collaborators

- The plan was redone on kit 1.22.0: the team that grows from one
  collaborator to several, the agreement and the propagation of a
  change of scope, the records without conflict, the three repository
  services and each scenario the kit supports today.
- Decided by Brahm: D-013, D-014, D-015 and D-016. Assumed, waiting for
  confirmation, D-017 to D-022. Replaced: D-005, D-006, D-007 and
  D-008.
- The inventory went from 37 to 54 items in scope and from six to seven
  phases; the estimate went from 32 to 49 working days.
- Later on the same day Brahm accepted three adjustments to the
  agreement (D-023), which took the inventory to 57 items and the
  estimate to 51 working days.
- Nothing was left behind.

### 2026-12-07: kit updated to 1.22.0

- The kit went from 1.17.0 to 1.20.1, by `update-from-template`. It
  brought the new dashboard in three views (`dashboard.py`), the record
  of changes of scope (`docs/dashboard/scope.tsv`), the split of the
  tokens into building, checking and fixing in `sessions.py`, the
  optional code graph (`scripts/code-graph.sh`, with its line in
  `.gitignore` and its permission in `.claude/settings.json`) and the
  adjustments of five skills.
- `show_cost` became `true`, the new default of the kit: the project
  had the old default, not a choice of its own. `scheme` left
  `config.toml` because the dashboard no longer reads it.
- On the same day the kit went to 1.22.0. It brought the text of the
  MIT licence and the `LICENSE.txt` of each adapted skill, with the
  copyright lines in `REUSE.toml`; the optional cross review by another
  provider (`scripts/review.py cross`, turned off in
  `docs/review.toml`); and the Pi and OpenCode extensions that give the
  state and the review gate.
- No decision of the project conflicted with the update, and nothing
  was left behind.

### 2026-12-02: planning

- Kit 1.17.0 was installed and analysed piece by piece; the inventory
  of what changes was written, with six phases in the roadmap.
- The target was decided (D-001) and the decisions D-004 to D-012 were
  assumed, waiting for confirmation.
- Nothing was left behind.

## Decisions, with their reasons and consequences

### The decisions Brahm confirmed (2026-12-07)

**Decision.** D-011, D-012, D-017 to D-022 and D-025 to D-028 became
`Current`. Brahm sent back the list with each one as it was written.
The order of the phases stays: the agreement before the division of the
work.

**What followed.** D-011 and D-012 are recorded in the words Brahm
confirmed, which name the branches and the repository service where the
first text named GitHub.

## What changed direction, and what it cost

Decisions that replaced earlier ones, and the rework each caused.

- **D-042 by D-046 (2026-12-08).** The e-mail of a member, assumed in
  S0, left before any project used it. It cost a few lines of `team.py`,
  its test and the spec.
- **D-004 and D-001 by D-030 (2026-12-07).** The team mode inside the
  original became a kit of its own. I had assumed the opposite on
  2026-12-02 and built the plan on it for five days. It cost a new
  phase, twelve working days in the estimate and this revision of the
  plan.
- **D-010 by D-032 (2026-12-07).** The repository went from Portuguese
  to English. It cost the translation of every record.
- **D-009 by D-031 (2026-12-07).** The organisation's API key gave way
  to the account the team chooses. It cost one item rewritten.
- **The name (2026-12-07).** The project was project-kit-for-squads,
  then Project Kit for Crews for sixteen minutes, then Project Kit
  Co-op in a new repository. It cost two rounds of renaming, and the
  file names stopped carrying the name.
- **D-006 by D-013 (2026-12-07).** The model of one product decider and
  owners per technical area left before it was built: Brahm described a
  leader and collaborators. It cost rewriting the section of roles of
  the plan.
- **D-005 by D-017 (2026-12-07).** "From 2 to 8 people" became "from 1
  to 8", because the project can start with one collaborator (D-015).
- **D-007 by D-020 (2026-12-07).** The requirement of GitHub with
  rulesets gave way to the guarantee each of the three services offers
  (D-016).
- **D-008 by D-021 (2026-12-07).** The sessions come back to the
  repository, per person, to keep the cost view of the dashboard.

## Where the project stands, and what comes next

On 2026-12-08 every phase of the plan is done, K0 to S7, in 9 working
days against an estimate of 22, and the kit is released as 1.0.0 (tag
`v1.0.0`). What comes next is the community's: the pilot, GitLab and
Gitea on real servers, and the four security records that wait for them
(D-057). The decisions D-053 to D-056 wait for Brahm's confirmation.

## Keeping this log

This log is one of the documents updated throughout the project, with the
inventory, the backlog register, the dashboard and HISTORY.md.

1. At the end of each set of tasks, add an entry to the timeline: the
   date, what was delivered with its pull requests, and what was left
   undone and where it went. Add the same changes, one short line each, to
   [HISTORY.md](../HISTORY.md).
2. When the owner takes a decision, or one is replaced, add it to
   [decisions.md](decisions.md) first, then here with its reason, in the
   owner's words where they exist, and its consequences. Never rewrite an
   old entry to fit a new decision: add the new one and say what it
   replaced.
3. When a consequence only shows later (an estimate missed, a decision
   that cost rework), add it to the decision it belongs to and to "What
   changed direction".
4. Keep the numbers dated.
