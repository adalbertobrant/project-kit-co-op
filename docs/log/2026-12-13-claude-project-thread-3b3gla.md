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

