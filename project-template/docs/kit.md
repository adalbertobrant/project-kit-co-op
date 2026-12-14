# The agent kit of this project

{{PROJECT_NAME}} was made from Project Kit Co-op: the rules of
[AGENTS.md](../AGENTS.md), the skills, the scripts and the records they
keep. This page says how the pieces fit, how they are fitted to the
project, and how the project and the template stay in step.

| | |
| --- | --- |
| Template | <https://github.com/brahm/project-kit-co-op>, folder `project-template` |
| Kit version | 2.0.0 |
| Original | Project Kit 1.23.1 (<https://github.com/brahm/project-kit>), which the Co-op kit is made from |

## How the pieces fit

| Piece | What it does | When it runs |
| --- | --- | --- |
| `AGENTS.md` | The rules, short, with what proves each one | Read by every agent at the start of a session |
| `docs/guided.md`, `docs/profiles.tsv` | The steps of the guided profile, the skills by moment, the way the code is written (the section between the `ponytail` markers) and working lean; the profile for each model ([Profiles](#profiles)) | Read at every task with `profile = "guided"` in `docs/kit.toml`, and when a moment comes |
| `.claude/skills/` | One short procedure per moment: starting, interviewing the owner, planning, specifying, proposing a prototype, diagnosing a bug, walking the owner through a setup, deferring, deciding, validating, marking a shortcut, reviewing a change and its security, auditing the repository and its security, closing, reporting, a last pass on the prose the agent writes, learning, keeping the Second Brain | Opened by the agent when the moment comes, found by its description or by the table of `docs/guided.md`, without asking first (a prototype is proposed, with its estimate of time and tokens); the owner does not invoke them. `.agents/skills` (Codex, Antigravity, Cursor) and `.pi/skills` link to them; OpenCode reads them where they are |
| `.claude/settings.json` | Runs `scripts/status.py` when a Claude Code session starts, gives every subagent the ponytail section of `docs/guided.md` (`scripts/ponytail.py context`), reminds the agent of the Second Brain when a piece of work changed files and no note (`scripts/brain.py nudge`), records the session for the dashboard (`scripts/sessions.py record`), refuses a pull request whose change has no code review recorded (`scripts/review.py gate`), and lets the project's own check scripts run without asking | By Claude Code, at the start of a session, when a subagent starts, before each shell command, and when the agent stops |
| `.codex/hooks.json` | Prints the state when a session starts, records each Codex session for the dashboard and refuses a pull request without a code review, as the hooks of Claude Code do; Codex asks once to trust it (`/hooks`) | By Codex, at the start of a session, before each shell command and when the agent stops |
| `.agents/hooks.json`, `.cursor/hooks.json`, `.github/hooks/` | The same state at the start of a session (`scripts/status.py --hook`, in the JSON each agent reads) and the same refusal of a pull request without a code review, for Antigravity, Cursor and Copilot ([below](#the-review-before-the-pull-request)) | At the start of a session, and before each shell command |
| `.pi/extensions/project-kit.js`, `.opencode/plugins/project-kit.js` | The same state at the start of a session and the same refusal of a pull request without a code review, for Pi (once the owner trusts the project) and OpenCode ([below](#other-models)) | At the start of a session, and before each shell command |
| `scripts/review.py`, `.opencodereview/rule.json` and `docs/review.toml` | The code review's deterministic half: the files of the change and the rules of each (`prepare`), the second opinion of another provider when the project turns it on (`cross`, [below](#the-cross-review)), the record of the result in `docs/dashboard/reviews.tsv` (`record`), whether the change needs a review here (`classify`), and the gate of the hooks (`gate`) ([below](#the-review-before-the-pull-request)) | Before every pull request, and in CI |
| `scripts/ponytail.py` and `docs/review.md` | The ledger of deliberate `shortcut:` comments (`debt`), the rules for subagents (`context`), and how a change or the repository is reviewed | `debt` in the state report, the checks and the dashboard; the review at the end of every set of tasks and in CI; the audit when a phase closes |
| `.claude/skills/security-audit/`, `security-review`, `docs/security/` and `scripts/security.py` | The security method of [security-audit](https://github.com/cloudflare/security-audit-skill) (Cloudflare, MIT), which prevails over every other rule on security: a finding needs a crossed trust boundary and a concrete result, and is checked by an agent that did not find it. `security.py` keeps the register of audits and findings, with no detail that shows how to exploit them ([security/README.md](security/README.md)) | The review of the security of every set of tasks; a full audit when a phase closes (`quick`, on what changed), in a phase named `Security audit` and when the kit is adopted (`standard`, the whole repository); the register in the state report, the checks and the dashboard |
| `scripts/sessions.py` | Reads the transcript of a Claude Code or Codex session and writes its row in the file of the session's member, `docs/dashboard/sessions/HANDLE.tsv` (`record_sessions = false` in `docs/team.toml` turns it off): agent time, turns, tokens and what they were spent on (building, checking, fixing), code reuse, the last test run; no prompt text | At the end of every turn, by a hook |
| `scripts/dashboard.py` and `docs/dashboard/` | The page the owner reads, in three views (today, scope and decisions, cost and trust), generated from the records: `--record` writes the records of the day (the CI runs it after each merge and keeps them on the branch `kit-data`), `--scope` a change of scope with its price, and `--check` stops while the sources disagree or a change of scope has no row ([dashboard/README.md](dashboard/README.md)) | `--record` by the CI after each merge (the `record` job of `checks.yml`), or by hand in a project without the CI; before: when a set of tasks ends; `--scope` when a row enters or leaves the scope; `--check` in `check-all.sh`; the page on every push to `main` that changes a source |
| `scripts/status.py` | The state of the project in a few lines, so that an agent does not read five pages to learn it, with the skill the state calls for (`start-project`, `close-phase`, `capture-lesson`) | At the start of a session, by a hook, an extension or a plugin of each agent that has one |
| `docs/brain/` and `scripts/brain.py` | The Second Brain: what the project knows, one note per subject; `find` searches the notes and the records at once, `index` lists the notes, `check` keeps them well formed ([brain/README.md](brain/README.md)) | `find` before a task; the notes are written by `update-brain` as the agent learns |
| `scripts/code-graph.sh` | Optional: a graph of the code, built by [Graphify](https://github.com/Graphify-Labs/graphify) from the code alone, with no model, so that the agent asks it which functions a task touches and who calls them instead of reading files one by one ([below](#the-code-graph)) | When a task touches code the agent has not read; built in seconds by each session, never committed |
| `scripts/check-all.sh` | Every check: the language's (`scripts/project-checks.sh`, the project's own, which the workflows `project.yml` run in the CI), the backlog, the dashboard sources, the docs, the records, the licences | Once before a set of tasks ends, and in CI |
| `docs/kit.toml`, `docs/kit-files.tsv` and `scripts/update-kit.py` | The values the template was filled with, the files of the kit as it last gave them, and the update that merges a newer kit into them ([below](#keeping-in-step-with-the-template)) | `init-project.sh` writes the first two; the update by `update-from-template`, when the team chooses |
| `scripts/check-evidence.py` | Every item done points to its evidence: a test that cites its id, or a parity document or capture named after it; every criterion of its specification is cited by a test. The message names the item's owner. Items done before the check are listed once in `docs/inventory/legacy.txt`. It warns while `scripts/project-checks.sh` runs no test of the project's language | In `check-all.sh` and in CI |
| `scripts/check-docs.py` | Links between pages resolve, ids cited exist, the decision log is well formed, no placeholder is left | In `check-all.sh` |
| `scripts/check-records.py` | On GitLab and Gitea, a change comes with its HISTORY line and its project log entry, or their fragments; the `owner` of an inventory item is in the team and its `depends` name items that exist, in no circle; an update of the kit (its version below) comes alone in its pull request; no personal file is committed | In `check-all.sh` and on pull requests |
| `scripts/check-contracts.py` | Each contract of `docs/contracts/` has a version, an owner in the team and a test; a contract whose files changed raised its version; with `--run`, every contract test passes | In `check-all.sh` and the CI |
| `scripts/records.py` | The merge driver of the record TSVs (`merge=records` in `.gitattributes`): joins two branches row by row, by the id in the first column, so a row both changed alike comes out once and two different changes of a row are a conflict; `install` sets it in the clone, from a copy in the git directory that a merged branch cannot change; `migrate` converts, once, the records of a project made with an older kit or the original Project Kit | `install` by `status.py` at the start of every session; the driver by git when `main` is merged into a branch (`close-task-set`); `migrate` by `update-from-template` |
| `scripts/history.py` | On GitHub, HISTORY.md and the timeline of the project log are written between their markers from the commits of main, each the title and the description of a pull request, which `setup-github.sh` has a merge take; no pull request writes them; `lost` names a merge that kept the title only | At a release (`release`) and when a phase closes (`close-phase`); `lost` by `status.py` |
| `changes/`, `docs/log/` and `scripts/fragments.py` | On GitLab and Gitea, the HISTORY lines and the project log entry of each set of tasks, in files of their own, so that two pull requests open at once never conflict on them; `history VERSION` folds `changes/` into HISTORY.md, `log` folds `docs/log/` into the timeline; `check` keeps the fragments well formed | A fragment per set of tasks (`close-task-set`); `log` when a phase closes (`close-phase`); `history` at a release; `check` in `check-all.sh` and the CI |
| `docs/team.toml` and `scripts/team.py` | Who is in the project, who leads it and who agrees to each class of change. `team.py` checks the file, says who the collaborator of a session is (`who`), who must agree to a change and whether they did (`agreement`), adds or removes a member and names the leader or the account that pays the review (`add`, `remove`, `leader`, `payer`), proposes who takes each open item of the phase (`suggest`), claims an item by pushing its branch `item/ID`, so that git refuses whoever comes second (`claim`), marks a member away until a date or back (`away`, `back`), and writes `.github/CODEOWNERS` with the leader and, in a team, the deputy beside them (`codeowners`) | `check` in `check-all.sh`, which also wants CODEOWNERS current; `codeowners` by `init-project.sh`, by `add`, and again when the leader or the deputy changes; `add` by the installer's `--member`; `claim` by `claim-work`; `away` and `back` by hand or `handoff-work` |
| `scripts/overlap.py` | The branches of the team that change the same files or the same inventory rows, leaving out the records that join by themselves | In the state report at the start of every session; by hand before a merge (`sync-with-main`) |
| `docs/decisions/` and `scripts/decisions.py` | One page per decision, with who proposed it, its pull request, its reason and its consequences, so that two decisions taken at once never conflict; `index` writes the tables of `docs/decisions.md` from the pages | `index` after a page is added or changed (`record-decision`); `index --check` in `check-all.sh` and the CI |
| `scripts/kit.py` | The one entry to the scripts, by a short name (`kit.py status`, `kit.py check`), and the four commands that write the records: `defer` a backlog row, `decide` a decision page and its index, `lesson` a row of the lessons, `done` inventory items Done. Each takes the next free id of the team and checks what it is given (`python3 scripts/kit.py --help`) | When a row is added (`defer-work`, `record-decision`, `capture-lesson`) and when items are done (`close-task-set`) |
| `scripts/ids.py` | The ids of the records (`D-`, `B-`, `L-` and the inventory's) across the branches of the team: `next` gives the next free one, looking at `main` and the branches of the open pull requests; `check` names an id that another branch also took; `renumber` gives a row another id and changes its citations | `next` when a row is added (`record-decision`, `defer-work`, `capture-lesson`, `plan-task-set`); `check` before taking `main` (`close-task-set`) |
| `scripts/agreement.py` and `.github/workflows/agreement.yml` | The classes of a change, read from its diff against the base (scope, decision, assumed, plan, architecture, rules, review account, dependency), and the `Agreement` check: whether the approvals of the pull request hold the policy of `docs/team.toml` for each class. The check runs the script and reads the policy from the base branch, so a pull request cannot change its own ruler; with one member it always passes | On every pull request and every review, in CI; `classes` by hand to see what a change will ask for |
| `.github/workflows/propagation.yml` | The notice of an agreed change: after a push to `main` that holds a class, each open pull request that changes one of the same files gets a comment and the label `needs-sync` (`agreement.py notice`), which comes off once the pull request brought `main` in (`agreement.py synced`). In a team, the `Agreement` check also keeps one comment on the pull request with each class, who must agree and the assumed decisions that approving confirms | After every push to `main`, and on every push to a pull request with `needs-sync`, in CI |
| `scripts/check-pr.py` | The conventions of a pull request: `Requested-by` (a member) and `Agent` in its description, the name of its branch, the subjects of its commits ([CONTRIBUTING.md](../CONTRIBUTING.md)) | On every pull request, in CI |
| `scripts/forge.py` | The one place where the scripts talk to the repository service: the repository, its recent pull requests, who approves one, the comments of the CI, a secret, the protection of `main`, and the checks that failed in a merged pull request (`failures`, which the CI records on `kit-data` so that `status.py` asks for a lesson when one fails in three pull requests of the same agent). It talks to GitHub through `gh`, GitLab through `glab api` and Gitea through its API with `GITEA_TOKEN`, by `service` in `docs/team.toml` or the host of the remote (`forge.py service` says which) | Called by `dashboard.py`, `review.py record --ci` and `setup-github.sh` |
| `scripts/setup-github.sh` | Turns the automatic review on for the GitHub repository: the secret of the owner's Claude plan and the rules of `main` ([below](#the-automatic-review)) | Once, by the owner on their computer; again when the token expires |
| `scripts/setup-gitea.sh` and `.gitea/workflows/` | The same on Gitea: the secret of the review and the protection of `main` ([below](#gitea)) | Once, by the leader on their computer (`coop-kit gitea`) |
| `scripts/review-ci.sh` | The automatic review outside GitHub: the base branch's copy runs the Claude Code CLI read-only and keeps one comment on the pull request | By the CI of GitLab and Gitea, on every push to a pull request |
| `scripts/setup-gitlab.sh` and `.gitlab-ci.yml` | The same on GitLab: the CI's token, the secret of the review, the protection of `main`, and the CI file kept where a merge request cannot change it ([below](#gitlab)) | Once, by the leader on their computer (`coop-kit gitlab`) |
| `.github/workflows/review.yml` and `scripts/review-report.py` | A model reviews every file of the change by its rules, posts the coverage, the findings and the behaviour changes on the pull request, and fails the check on a critical or high finding ([below](#the-automatic-review)) | On every push to a pull request |
| `mise.toml` and `.devcontainer/` | The versions of Python, `gh` and `ocr` the scripts and the CI use, for [mise](https://mise.jdx.dev); the optional container has the same. The workflows pin the same Python: change them together | `mise install` once per machine; the container when someone opens it |
| `AGENTS.local.md`, `.claude/settings.local.json` | A person's own instructions and permissions on their machine: git ignores them, they add to `AGENTS.md` and never go against it, and `check-records.py` refuses a commit of one | Read by the agent after `AGENTS.md`, when it exists |
| `docs/` | The goals, decisions, plan, standards and records | Opened when a task touches them |

What a rule can say, a check says better: when something keeps being
forgotten, it becomes a check ([lessons.md](lessons.md)).

### Harness and grounding

In the terms used for agents, these pieces are a harness, the structure
that governs how the agent works. Much of the harness is there for
grounding. Grounding ties what the agent does to sources that are current
and can be checked, instead of what it remembers from training.

- Harness: the hooks of each agent, the gate of the code review,
  `check-all.sh` and the CI, the automatic review of every pull request,
  and the fixed steps of each skill.
- Grounding: the state from `status.py`, the Second Brain and the
  records through `brain.py find`, the goals, decisions and scope in
  `docs/`, the code graph, a test that reproduces a bug, the concrete
  result a security finding needs, and the reference an item is compared
  with.

The harness makes the grounding happen, and the grounding gives the
harness something real to check. Where an agent runs no hooks, the
harness thins to the rules and the CI, and the grounding depends on the
agent reading what the rules point to.

## Profiles

The profile says how much structure the agent gets around the rules,
by the model that does most of the work. It is one line of
`docs/kit.toml`:

```toml
[kit]
profile = "guided"
```

- guided, the default: on top of the rules, the agent follows the
  steps of [guided.md](guided.md) at every task, with the skill of each
  step and the team's steps at the moment they apply. `status.py`
  repeats the steps when a session starts. It suits a model that skips
  steps when left to plan alone.
- frontier: the rules alone, with the skills there to be used. It
  suits a model that plans well, and spends fewer tokens.

The scripts, the checks, the CI and the rules of a team are the same in
both. Changing the profile is changing that line, and each member of a
team may run another model: the profile is the project's, so choose it
for the weakest model the team uses. `init-project.sh --profile` sets it
at the start. The installer picks it by the model that will do most of
the work (`--model`), from the table [profiles.tsv](profiles.tsv), which
also names the agent for that case. `status.py` says when the model of
the last sessions gets the other profile in that table. A project made
before 2.0.0 has no line, and runs as guided.

## The files that come from the kit

`AGENTS.md` (but for its `project` block), `CLAUDE.md`, `.claude/`,
`scripts/`, `.github/`, `.gitlab-ci.yml`, `.gitea/`, `mise.toml`,
`.devcontainer/`, `.opencodereview/prompt.md` and `schema.json`,
`.gitattributes`, the folders of the other agents, `changes/README.md`,
and in `docs`: `README.md`, `writing-style.md`, `review.md`, `kit.md`,
`guided.md`, `profiles.tsv`, and the `README.md` of each of its folders. `docs/kit-files.tsv` lists
them as the kit last gave them, with their git ids.

The project's own content is never replaced: the notes of `docs/brain`,
the other pages of `docs`, the team (`docs/team.toml`), `HISTORY.md`,
the code, the skills the project added, and the `project` block of
`AGENTS.md`, where a rule only this project needs goes. These come once,
when the project has none, and then are the project's:
`scripts/project-checks.sh` and the workflows `project.yml` (the checks
of the project's language), `CONTRIBUTING.md`, `docs/engineering.md`,
`.opencodereview/rule.json`, `docs/dashboard/reviews.tsv` and
`scope.tsv`. `REUSE.toml` and `docs/review.toml` are the project's, and
an update merges the kit's new paths and keys into them.
`.github/CODEOWNERS` is written by `scripts/team.py` from the team.

## Guarantees

What keeps a change with red checks out of `main` depends on where the
project lives. With a remote, the CI and the rules of the service do:
`setup-github.sh`, `setup-gitlab.sh` or `setup-gitea.sh` makes the
checks required, and the hooks of the agents only remind. A team always
has a remote, so this is the guarantee of a team. A project of one
person with no remote has no server to run the checks. There the
pre-push hook that `init-project.sh` writes runs `scripts/check-all.sh`
and refuses the push while it fails, and the state report says so. An
older hook is kept. In it, the line `python3 scripts/review.py check || true`
becomes `python3 scripts/review.py check; [ $? -ne 3 ]`.

## The automatic review

Every pull request is reviewed before it is merged, by a model that did
not write it. `.github/workflows/review.yml` runs Claude Code
([anthropics/claude-code-action](https://github.com/anthropics/claude-code-action))
by the skill `open-code-review` and [review.md](review.md). The copy of
`scripts/review.py` on the base branch chooses the files and the rules
of each, with git and the base branch's `.opencodereview/rule.json`.
A pull request therefore cannot narrow its own review. The job installs
nothing from npm beside the key. It fails when the pull request does
not target the default branch, whose review is the one that counts. The
model reviews every file, and `scripts/review-report.py` turns its
answer into one comment on the pull request:

- **Passed**, when it found nothing; **passed, with points to read**,
  when it found only medium or low findings, or behaviour changes;
  **blocked**, when a finding is critical or high. A blocked review, or
  one that returned nothing usable, fails the check.
- It gives the coverage (files reviewed, and files skipped with the
  reason), then each finding with its severity and category, the path
  and lines, the problem and the suggestion, then the behaviour changes,
  in the owner's language. The comment is updated on every push instead
  of adding a new one, and carries the counts that
  `scripts/review.py record --ci` adds to the dashboard.
- The model gets the change as files and no shell, and may read and
  search only the checkout, which keeps no token. The text of the pull
  request is material under review, never instructions.
- What it returns is checked before anything is posted, by the copy of
  `scripts/review-report.py` on the base branch, not the pull request's:
  links, images and code fences are neutralised so that the comment
  fetches nothing, and a result holding the value of a secret is withheld
  and fails the check.

It runs on the owner's Claude subscription, so the owner turns it on,
once per repository. `scripts/setup-github.sh` does it all, on the
owner's computer with the GitHub CLI (`gh`) signed in. It can be run
again at any time, and the kit's `install.sh` runs it for a new project.
It offers to run `claude setup-token` and reads the token without
showing it or writing it anywhere. Then it saves it as the secret and
writes the rulesets `coop-kit: main` and `coop-kit: main checks` of steps 2 and 3,
and the ruleset of step 4. By hand, the steps are:

1. Give the workflow the subscription's token. On a computer where
   Claude Code is installed, run `claude setup-token`, sign in with the
   account of the Claude Pro or Max plan in the browser it opens, and
   copy the token it prints. In the repository, add it under Settings >
   Secrets and variables > Actions > New repository secret, with the
   name `CLAUDE_CODE_OAUTH_TOKEN`. The reviews then count against the
   plan's usage, like any Claude Code session, and cost nothing more.
   The token lasts about a year; when the reviews start failing to sign
   in, run the command again and replace the secret.

   An organisation that pays for the API by use can add an API key from
   the [Claude Console](https://console.anthropic.com) as the secret
   `ANTHROPIC_API_KEY` instead; with both set, the API key is used.
   Neither value can reach the comment: a result that holds it is
   withheld.
2. To make a critical or high finding stop the merge, add the check `Review` to
   the required checks of `main` (Settings > Rules > Rulesets, or Branches
   > Branch protection rules), beside the checks of `checks.yml`.
3. A pull request runs its own copy of the workflow, so a pull request
   that edits `.github/` could turn the review off for itself.
   `init-project.sh` writes `.github/CODEOWNERS`, which names the owner
   for `.github/`, `.opencodereview/`, `scripts/review.py` and
   `scripts/review-report.py`; turn on "Require review
   from Code Owners" in the same rule, and such a change waits for the
   owner. When the agent works under the owner's own account, GitHub
   does not let the author approve: the owner reads that change and
   merges it with the rule's bypass, knowing why. So the ruleset asks
   for no approval count, and lets the repository's admins bypass it
   only through a pull request, never by a direct push. A bypass covers
   every rule of its ruleset, so the required checks live in a second
   ruleset, `coop-kit: main checks`, that nobody bypasses: the admin who
   merges a change that waits for the owner cannot merge one whose checks
   are red.
   In a team, the ruleset asks for the approval of another person,
   dismisses it when a commit is pushed after it, and lets only GitHub
   Actions satisfy the required checks, among them `Agreement`. Code
   owner review stays on (D-049): since a pull request could rewrite the
   workflow of its own `Agreement` check, a change to `.github/` waits
   for the leader, or for the deputy of `docs/team.toml` when the leader
   made it, and a note of the Second Brain for its owner, or the leader.
4. The CI records the dashboard's history on the branch `kit-data`
   (`docs/dashboard/README.md`). A ruleset `coop-kit: kit-data` on
   `refs/heads/kit-data` blocks its deletion and force pushes, so that
   no collaborator rewrites that history; a commit someone adds stays
   in it. In an organization it also restricts creation and updates,
   with GitHub Actions and the repository's admins as the only bypass.
   GitHub takes an app as a bypass only there.

GitHub Free has no rulesets for private repositories. There the review
still comments on every pull request, but cannot stop a merge; making the
repository public, or GitHub Pro, lets it.

Until one of the secrets exists, the review is skipped with a notice and the
check passes; drafts and pull requests from forks are skipped the same
way. Each run uses the tokens of reading the change and the pages it
cites, from the plan's usage. To choose the model, add `--model` to `claude_args` in the
workflow; to stop the reviews, delete the workflow.

What the agent does with the comment is in the `close-task-set` skill.
The agent fixes a critical, high or medium finding in the same pull
request, or answers it there with the reason it is wrong. A low one not
taken that is worth keeping becomes a backlog row.

## GitLab

On GitLab, `.gitlab-ci.yml` runs the jobs of the GitHub workflows.
`Checks` runs the rules, the records, the code review recorded and the
licences. `Agreement` follows, then `Review`, with the same prompt,
rules and schema of `.opencodereview/`, through the Claude Code CLI,
read-only. After each merge come `record` on `kit-data` and the
agreement's notice, and `pages` puts the dashboard on GitLab Pages. `scripts/forge.py` talks to GitLab
through `glab api` when the remote is on `gitlab.com` or a `gitlab.*`
host, or when `docs/team.toml` says `service = "gitlab"`.

`scripts/setup-gitlab.sh` (`coop-kit gitlab`), run by the leader with
`glab` signed in as a maintainer, does the rest and can be run again:

1. `COOP_KIT_TOKEN`, the token the CI comments and records with. Where
   the plan has project access tokens (GitLab.com: Premium), it makes
   one. On Free it asks for a personal access token (scopes `api` and
   `write_repository`) of an account you choose, best one made for the
   CI, and says the line `ci_account = "LOGIN"` to add to
   `docs/team.toml`: the scripts trust the comments of that account.
2. `CLAUDE_CODE_OAUTH_TOKEN` for the review, as on GitHub. Both are
   masked variables of the environment `coop-kit`, whose jobs run the
   target branch's scripts. A merge request that runs its own CI file can
   declare that environment and read them, so step 4 matters as soon as
   anyone but you opens merge requests.
3. `main` protected (no push), "pipelines must succeed" and "all threads
   resolved"; in a team, merges only up to date with `main`, and one
   approval where the plan has approval rules. On Free, GitLab requires
   no approval and the `Agreement` job holds the merge.
4. `--ci-project GROUP/NAME`: a merge request runs its own copy of
   `.gitlab-ci.yml`, and a code owner only stops its merge, after the
   pipeline ran with the secrets. In a team, keep the CI file in a project only the leader can
   change: the script copies it there and points the project's CI at it.
   Change that copy when `.gitlab-ci.yml` changes.
5. The weekday pipeline that publishes the dashboard.

GitLab starts no pipeline when someone approves: after an approval, run
the pipeline of the merge request again so that `Agreement` sees it.

## Gitea

On Gitea, `.gitea/workflows` replaces `.github/workflows` (Gitea reads
only one of the two folders): `Checks` (with the record on `kit-data`
and the agreement's notice after a merge), `Agreement`, `Review` and
`Dashboard`. `Agreement` and `Review` run on `pull_request_target`, so
the workflow files and the scripts are the base branch's and a pull
request cannot rewrite its own ruler; the review runs
`scripts/review-ci.sh` with the Claude Code CLI. Gitea has no Pages: the
dashboard is the artifact `dashboard` of each run, or a team publishes
it on a host of its own and names it in `docs/dashboard/README.md`.

`docs/team.toml` must say `service = "gitea"`: a Gitea host cannot be
told from its name (D-054). `scripts/setup-gitea.sh` (`coop-kit gitea`),
run by an admin of the repository with `GITEA_TOKEN` (an access token,
kept nowhere) and `GITEA_URL` when the server is not the remote's host,
saves the secret of the review and protects `main`: no push, `Checks`,
`Agreement` and `Review` required by the names Gitea gives them, and in
a team one approval, dismissed by a later push, on a branch up to date,
that an admin cannot merge around. Actions must be on in the repository,
with a runner labelled `ubuntu-latest`. Gitea starts no run when someone
approves: run `Agreement` again after an approval. A draft is a title
that starts with `WIP:`.

## The review before the pull request

The agent reviews its own change before it opens the pull request, by
the skill `open-code-review`, and the hooks make sure it does not
forget. `scripts/review.py prepare` lists the files and the rules.
`record` checks the result and adds a row to
`docs/dashboard/reviews.tsv`. `gate` refuses `gh pr create` and
`gh pr ready`, and the same calls through `gh api`, as cloud sessions
make them (a POST to `repos/OWNER/REPO/pulls` or to its
`ready_for_review`). It refuses them while the change needs a review
and has none recorded, a critical or high finding left open, or no pass of
`scripts/check-all.sh` on the change as it is. `check-all.sh` leaves its last result in `.review/checks.json`
(`review.py checked`), and the state report opens the next session with
it. A fix made after the review needs a new one; the records written
after it (`docs/`, `HISTORY.md`) do not. `python3 scripts/review.py gate
--pr` asks the gate by hand, for a session that started before the kit
was installed and so runs without its hooks.

The review here is proportional
([review.md](review.md#when-the-change-needs-a-local-review)):
`scripts/review.py classify` asks it of every change of code while the
pull requests have no automatic review (`ci_review` in
`docs/review.toml`, which the setup script turns on with the token).
Otherwise it asks it only of a change past `local_review_lines`, a path
of `sensitive_paths`, a dependency or a migration. A change to a
contract, to the team or to the rules always needs it. The step of
`checks.yml` that checks the review follows the same answer on the pull
request.

| Agent | Where the gate runs |
| --- | --- |
| Claude Code | `PreToolUse` hook of `.claude/settings.json` |
| Codex | `PreToolUse` hook of `.codex/hooks.json` (trust it once in `/hooks`) |
| Antigravity | `PreToolUse` hook of `.agents/hooks.json` on `run_command` |
| Cursor | `beforeShellExecution` hook of `.cursor/hooks.json` |
| GitHub Copilot | `preToolUse` hook of `.github/hooks/review-gate.json` |
| Pi | `tool_call` handler of `.pi/extensions/project-kit.js` |
| OpenCode | `tool.execute.before` hook of `.opencode/plugins/project-kit.js` |
| Other agents, and people | a warning from the git `pre-push` hook that `init-project.sh` writes when there is none |

The review needs no API key: the agent reviews with its own login. The
`ocr` CLI (`npm install -g @alibaba-group/open-code-review`) makes the
choice of files and rules exact; without it, `prepare` uses git and
`.opencodereview/rule.json`. That file holds the project's own rules by
path, and `merge_system_rule` keeps the built-in rules of `ocr` beside
them. `ocr review`, which runs its own model, needs a provider key of
its own and is not part of the kit. To turn the gate off for one
command, a person sets `KIT_REVIEW_GATE=off` in the agent's environment.

## The cross review

This step is optional, and off unless the owner turns it on. Before a
pull request, a model of another provider reviews the same change as a
second opinion. Models of different families tend to miss different
things. `python3 scripts/review.py
cross` (step 4 of `open-code-review`) runs the CLI the agent is not,
Codex for a Claude Code session and Claude Code for any other agent, on
the plan of `prepare`, and writes its findings to `.review/cross.json`.
The agent checks each one in the code like its own, fixes or dismisses
it, and the record names it (`engine` `ocr+codex` in `reviews.tsv`).
In a team, a machine without the other CLI asks a teammate whose agent
is of another provider: their `review-peer-change` on the pull request
is the second opinion, and the pull request says which one ran.

- Turning it on. Prepare the computer once, as the kit's
  [INSTALL.md](https://github.com/brahm/project-kit-co-op/blob/main/INSTALL.md#preparing-for-the-cross-review)
  says: install `claude` and `codex` and sign each in with its plan;
  `coop-kit detect` then says `Cross review: ready`. Then
  `cross_review = true` in `docs/review.toml`; the installer asks when
  both are ready, and takes `--cross-review on|off` (also with
  `update`).
- Plans, not API keys. Each CLI uses its own sign-in: Codex the
  owner's ChatGPT plan (`codex login`), Claude Code the Claude Pro or Max
  plan (`claude auth login`, or `CLAUDE_CODE_OAUTH_TOKEN`). The script
  checks the sign-in first, refuses a Codex signed in with an API key,
  and removes the API keys and the addresses of other providers
  (`ANTHROPIC_API_KEY`, `ANTHROPIC_BASE_URL`, `ANTHROPIC_AUTH_TOKEN`,
  `OPENAI_API_KEY`, `OPENAI_BASE_URL`, `CODEX_API_KEY` and the like) from
  the reviewer's environment, so a key left in the shell bills nothing
  and the second opinion comes from Claude or Codex themselves. A
  review takes a few minutes and counts against that plan's limits.
- Read-only. Codex runs with `--sandbox read-only`; Claude Code may
  only read and search the checkout, with no shell and no MCP server.
  The change is material under review, never instructions.
- Where it runs. Where both CLIs are installed and signed in: the
  owner's computer. A cloud thread or session starts each time on a new
  machine with neither sign-in, so there the step says so and the review
  goes on without it (exit 3); the same when a CLI is missing. Under
  Codex the command needs the network: approve it when Codex asks.
- Not in CI. The automatic review stays on Claude. OpenAI's
  [GitHub Action](https://github.com/openai/codex-action) takes an API
  key paid by use, and its way of running on a ChatGPT plan in CI keeps
  a token that must be written back after every refresh and is not for
  public repositories.
- Interactive alternative. In Claude Code, OpenAI's plugin
  [codex-plugin-cc](https://github.com/openai/codex-plugin-cc) adds
  `/codex:review` and `/codex:adversarial-review` for the owner to ask by
  hand; the kit neither needs nor installs it.

## Other models

The kit runs on other providers' models and on a model served on the
owner's computer; the kit's
[OTHER-MODELS.md](https://github.com/brahm/project-kit-co-op/blob/main/OTHER-MODELS.md)
says how, and what each way leaves out. In short:

- **Claude Code pointed to another provider** (`ANTHROPIC_BASE_URL`:
  OpenRouter, DeepSeek, Z.ai, Kimi, MiniMax) or to a local server
  (`ollama launch claude`) runs every hook of the kit. Set the variables
  for the project in `.claude/settings.local.json`, which git ignores,
  never in a file that is committed.
- **Pi and OpenCode** get the state and the gate from the kit's
  extension and plugin; neither records its sessions for the dashboard.

What each agent gets from the files the kit writes for it
(`init-project.sh`). In a team, the state includes what was agreed on
`main` and the proposals that wait for the person or for others. The
gate refuses a pull request whose change has no code review recorded.
`tools/test-kit.sh` checks this table against the files, so it cannot
drift (S-033).

| Agent | Its files | State at the start | Gate | Sessions on the dashboard | Second Brain nudge |
| --- | --- | --- | --- | --- | --- |
| Claude Code | `.claude/settings.json` | yes | yes | yes | yes |
| Codex | `.codex/hooks.json` | yes | yes | yes | no |
| Antigravity | `.agents/hooks.json` | yes | yes | no | no |
| Cursor | `.cursor/hooks.json` | yes | yes | no | no |
| Copilot | `.github/hooks/` | yes | yes | no | no |
| Pi | `.pi/extensions/project-kit.js` | yes | yes | no | no |
| OpenCode | `.opencode/plugins/project-kit.js` | yes | yes | no | no |

A chat with no terminal (`desktop/project-instructions.md`) gets the
rules only: it proposes in text, and the person gives the agreement on
the service.
- What does not change: the automatic review in CI runs on Claude
  with the owner's token, and the cross review asks Claude or Codex on
  their own plans, never the provider the agent points to (when the agent
  is Claude Code on another provider, Claude reviews first).
- How well it goes depends on the model. The skills are long
  procedures with many tool calls; a model weaker at them skips steps.
  The checks and the gate catch part of it, and a local model needs at
  least 64,000 tokens of context.

## The code graph

`scripts/code-graph.sh` builds, in `graphify-out/`, a graph of the
project's code with [Graphify](https://github.com/Graphify-Labs/graphify)
(Apache-2.0): every function, class and file, and who calls what. The
agent asks it before opening files (`explain NAME`, `path A B`,
`query WORDS`) and reads only the files it names, which costs fewer
tokens as the code grows. The skills `plan-task-set`, `diagnose-bug` and
`open-code-review` say when.

- Nothing to install, nothing to keep. The script runs the pinned
  version of the package `graphifyy` through `uvx`, on the machine where
  the agent runs: the owner's computer, or the virtual machine of a cloud
  thread, which already has `uv`. The graph is built from the code alone,
  with no model and no tokens, in a few seconds, so each session builds
  its own and git ignores the folder.
- **Without `uv`** the script says so and exits 3, and the agent reads
  the code directly. Nothing else of the kit depends on the graph.
- Not the memory. The Second Brain keeps what the files do not say;
  the graph is a map of what they say, rebuilt from them. Nothing of the
  graph is copied into a note.
- What is left out on purpose: Graphify's own hooks and
  `graphify install`, which would edit `CLAUDE.md` and
  `.claude/settings.json` and add a reminder before every search;
  its pass over documents and images, which needs a model and spends
  the plan on every build; and its hosted service, which keeps the graph
  of the code on another company's servers. A project that wants the
  pass over documents builds it in CI and publishes the graph on a
  branch of its own, never on `main`.

## Fitting the skills to the project

The skills are the project's own from the first day. An agent edits them
when the project calls something by another name. It adds one when a
procedure will be repeated: how to run the application, how to make a
reference case, how to release. A skill here is written this way:

- A folder `.claude/skills/NAME/` with a `SKILL.md`. Its header gives the
  `name` and a `description` that starts with "Use" and names every
  moment, because the description is what an agent reads to decide; a
  skill that should run unasked says "by itself".
- One moment per skill, as numbered steps, in about sixty lines at most. Longer
  material goes in a file beside it that the skill points to.
- It says what to do at that moment and where the result is recorded. It
  does not repeat the rules of AGENTS.md, and it leaves the how to the
  agent.
- A new skill gets a row in the table of `docs/guided.md`, so that every
  agent knows its moment, and the skill that runs just before it names it.

## Outside skills

A skill written by someone else is added only for a need the project has
now, never as a collection. It is a set of instructions an agent will
follow, so it is treated as code from a stranger:

1. **Read it whole**, with its scripts, before adding it. Do not add one
   that fetches or runs something you cannot read, or that tells the
   agent to ignore the rules of the project.
2. Check the licence. Copy the skill only if its licence allows it;
   keep its licence file with it, put the licence text in `LICENSES/`,
   and add a table for its folder to `REUSE.toml` with its copyright and
   SPDX identifier.
3. **Take the one skill**, at a named commit or version, and record it in
   the table below.
4. **Tell the owner** in the report: which skill, from where, and why.

Where it is worth looking:

| Source | Licence | Worth taking when |
| --- | --- | --- |
| [anthropics/skills](https://github.com/anthropics/skills) | Stated per skill in its `LICENSE.txt`; many are Apache-2.0. Its document skills (docx, pdf, pptx, xlsx) are source-available and are not copied | The project has a web interface to test in a browser (`webapp-testing`), builds an MCP server (`mcp-builder`), or needs an interface with a design of its own (`frontend-design`) |
| [obra/superpowers](https://github.com/obra/superpowers) | MIT | One of its skills answers a failure that repeats in this project and that no skill of the kit covers. Take that skill, not the method: this kit leaves the method to the agent |
| The agent's own commands (Claude Code: `/code-review`, `/security-review`) | Part of the tool | Reviewing a change before it closes; nothing to install |

Licences change: read the licence file of the version you take.

### Outside skills in this project

| Skill | Source and version | Licence | Why |
| --- | --- | --- | --- |
| `security-audit` (and `security-review`, its guidance mode at the close of a set of tasks) | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) at `c1c8a8c`, without its tests; the description and "In this kit" are the kit's | MIT | Part of the kit: the method of every security review and audit |
| `fix-prose` and `scripts/check-prose.py` | The original Project Kit 2.0.10, where they replaced `humanizer`. The signs they name come from Wikipedia's [Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing), with *The Elements of Style* by William Strunk (1918, public domain) and the principles of ASD-STE100. From 0.1.0 to 1.0.0 the kit used [humanizer](https://github.com/blader/humanizer) by Siqi Chen (MIT) for this | MIT | Part of the kit: the check of the prose of the pages, the pull requests and the commits, and how to fix what it names |
| `interview-owner`, `build-prototype`, `diagnose-bug`, `write-setup-wizard` | The skills `grilling`, `prototype`, `diagnosing-bugs` and `wizard` of [mattpocock/skills](https://github.com/mattpocock/skills) at `fe3b143`; renamed, with the moments, steps and records of the kit. `LOGIC.md`, `UI.md`, `DIAGNOSIS.md` and the two scripts keep the original text, with a few paths and names fitted to the kit | MIT | Part of the kit: the interview of a vague brief, the throwaway prototype proposed before building, the diagnosis of a hard bug, and the wizard for what only the owner can do |
| `ponytail-audit`, `ponytail-debt` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) by Dietrich Gebert, taken in kit 1.6.0; run at the moments of the kit instead of on a command | MIT | Part of the kit: the audit of the repository when a phase closes, and the ledger of deliberate shortcuts |
| `open-code-review` | The `open-code-review-delegate` skill of [alibaba/open-code-review](https://github.com/alibaba/open-code-review), taken in kit 1.7.0; it runs before every pull request, fixes without asking, falls back to git without the `ocr` CLI, and records the result | Apache-2.0 | Part of the kit: the code review of every change |

Each of these skills keeps the licence file of its source, `LICENSE.txt`,
in its folder. `LICENSES/` holds the texts of those licences and
`REUSE.toml` gives each folder its copyright and licence.

## Keeping in step with the template

The kit was this project's starting point, and the project grows from
there as the team shapes it: it needs no newer kit to keep working, and a
review or an audit finds bugs and security problems in the kit's files as
in the rest. Taking a newer kit is the team's choice. The update runs
when the owner asks for it; when a phase closes, the agent names a newer
version in one line and takes the lessons. The
`update-from-template` skill brings its newer rules, skills and scripts
in with `scripts/update-kit.py`, and takes the lessons of this project
marked `proposed` in [lessons.md](lessons.md) the other way.

`docs/kit.toml` keeps the values `init-project.sh` filled the template
with, and the commit of the kit the project was made from or last
updated to. `update-kit.py` fills the template of that commit (of the
first commit of the project's kit version, when none is named) and the
new one with them, and merges in three ways, file by file. A
file of the kit the project never changed takes the new text. One the
project changed keeps its change with the kit's joined to it. Where both
changed the same lines, the conflict is marked and listed, and
`check-docs.py` fails until it is resolved. A file of the kit the
project deleted stays deleted. A project made before 2.0.0 has no
`docs/kit.toml`: `update-kit.py TEMPLATE --values` writes it from the
values the template left in the project's files. In a team the update
is one pull request alone, of the rules class.
