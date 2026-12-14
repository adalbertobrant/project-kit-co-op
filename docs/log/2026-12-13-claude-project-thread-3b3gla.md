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
