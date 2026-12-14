# Decision log

The index of the decisions, newest first, one row per page of
[docs/decisions](decisions/). Each page holds one decision with who
proposed it, its pull request, its reason and its consequences;
`scripts/decisions.py index` writes the tables below from the pages, so
edit a page, never a row. A decision is never erased: when another
replaces it, its status becomes "Replaced by D-nnn" and it moves to the
second table. The owner of the project takes the decisions; the date is
the day they were taken.

Agents and contributors do not take the owner's decisions: the goal, the
scope, and anything that conflicts with a row of this page. When a task
conflicts with a current decision, they stop and ask the owner. What the
owner left unspecified and the work needs, an agent settles so that the
work keeps moving, and records here with its reason and the status
"Current (assumed, not contested)" until the owner confirms it or replaces
it. Rule 3 of [AGENTS.md](../AGENTS.md) draws the line.

## Current

| Id | Date | Decision | Status |
| --- | --- | --- | --- |
| D-063 | 2026-12-14 | The changes of phase S8 are released as 2.0.0, not as 1.1.0. After it, each phase moves the version one minor step again (D-041). | Current |
| D-062 | 2026-12-13 | The profile (guided or frontier) is one line of the project's `docs/kit.toml`, the same for every member of a team, and a team chooses it for the weakest model it uses. A project gets guided unless `--profile` or the installer's `--model` says otherwise, and a project updated from 1.0 gets guided too. | Current |
| D-061 | 2026-12-13 | D-012 holds for a team: the guarantee is in the CI and the rules of the service, and a local hook only warns. A project of one person with no service gets a `pre-push` hook that refuses a push with red checks, as the original 2.0 has it, and the user-level rules get shorter. | Current |
| D-060 | 2026-12-13 | The hooks of the agents refuse `gh pr create` and `gh pr ready` while the change needs a local code review and has none recorded. When the automatic review of the pull request is on, a change needs the local review only when it is large, or touches a contract (`docs/contracts/`), the team's files, or the rules; without the automatic review, every change needs it, as before. The step of `checks.yml` stays the guarantee D-012 asks for. It replaces D-044. | Current |
| D-059 | 2026-12-13 | The parts of phase S8 are built in the order of the table of the proposal of S-086, each in a pull request of its own: first the kit's files apart from the project's (S-087), then the profiles with the prose check, the `kit.py` commands, the test of each change, the records from the pull request, the review sized by the change and the guarantees by place. | Current |
| D-058 | 2026-12-13 | The Co-op kit takes the improvements of the original Project Kit from 1.23.1 up to its latest version, 2.0.10, without changing how a team works with it. What does not touch a decision of the Co-op kit comes in one pull request. What changes its structure (the kit's files apart from the project's, the two profiles, the `kit.py` commands, the prose check, the records written from the pull requests, the proportional review, the guarantees by place) becomes phase S8: a proposal first, then each part in a pull request of its own after the owner agrees to it. It replaces D-040, under which no new version of the original was taken. | Current |
| D-057 | 2026-12-09 | The two-week pilot (S-036) and the run of the parity test on real GitLab and Gitea servers (S-056, B-052, B-053) are not done by the project before 1.0.0. The community tests them after the release and reports feedback and bugs in the issues of the repository. Before the kit is called ready, its installation must be simple enough for a beginner who follows a few steps of a tutorial. | Current |
| D-056 | 2026-12-08 | On Gitea, the `Agreement` and `Review` workflows run on `pull_request_target`, so that the workflow file and the scripts are the base branch's, and the protection of `main` requires them by the exact names Gitea gives that event. The review runs `scripts/review-ci.sh`, the same script as on GitLab, with the Claude Code CLI. The dashboard is the artifact of each run, since Gitea has no Pages. A draft is a title that starts with `WIP:`. | Current |
| D-055 | 2026-12-08 | On GitLab the CI comments and records with `COOP_KIT_TOKEN`: a project access token where the plan has them, and otherwise the personal access token of an account the leader chooses, named by `ci_account` in `docs/team.toml`. The secrets are masked variables of the environment `coop-kit`, which only the jobs that run the target branch's scripts declare. In a team on the Free plan, the leader keeps `.gitlab-ci.yml` in a project only they change (`setup-gitlab.sh --ci-project`). | Current |
| D-054 | 2026-12-08 | `scripts/forge.py` picks its backend by `service` in `docs/team.toml` (`github`, `gitlab` or `gitea`), and without it by the host of the remote `origin`: `gitlab.com` and hosts that start with `gitlab.` are GitLab, anything else is GitHub. GitLab goes through its CLI, `glab api`, pinned in `mise.toml`. Gitea goes through its REST API from the standard library, with the token of `GITEA_TOKEN` at `GITEA_URL` or the host of the remote. On GitLab the CI's comments are the ones of this project's access token bot, and on Gitea the ones of the Gitea Actions user, whose id is negative. | Current |
| D-053 | 2026-12-08 | For S-061, the CI records, after each merge, every check that failed on any commit of the merged pull request, with the agent of its `Agent:` line. `status.py` asks for `capture-lesson` when one check failed in three pull requests of the same agent in 30 days. Every check counts, not only the required ones, and a pull request closed without a merge does not count. | Current |
| D-052 | 2026-12-08 | The `response_days` of a policy that names the leader count from the day the pull request was opened or left draft, or from the later day when its change gained a class that the last comment of the `Agreement` check did not hold. A class taken away does not start the time again. | Current |
| D-051 | 2026-12-08 | The scripts of the template keep their own helpers to run git, find the base branch and read the decisions, and no shared module replaces them. Backlog row B-035 is dropped. | Current |
| D-050 | 2026-12-08 | A member of `docs/team.toml` is a handle, a language, a time zone and, when given, `days_per_week` (more than 0, at most 7) and `agent` (the name of a coding agent). `team.py check` refuses any other field, so no contact of a person enters the file. It extends D-046 | Current |
| D-049 | 2026-12-08 | In a team, the ruleset of `main` keeps "Require review from Code Owners" on. Each line of `.github/CODEOWNERS` names a second owner: the files that judge a change (`.github/`, the review's files, `docs/team.toml`) belong to the leader and to the deputy, so a change to them waits for the leader, or for the deputy when the leader made it; a note of the Second Brain belongs to its owner and to the leader. The deputy is `deputy` in `docs/team.toml`, by default the first member after the leader | Current |
| D-048 | 2026-12-08 | A policy of `docs/team.toml` that names the leader, such as `leader or all`, waits for the leader for `response_days` working days from the opening of the pull request; after that, its other term counts the collaborators other than the author and the leader, and needs at least one of them, and the `Agreement` check says so. When only the leader can agree, the check tells the author to tell the owner that the proposal is late | Current |
| D-047 | 2026-12-08 | The dashboard history that the CI records after each merge (`history.tsv`, `snapshot.tsv`, `changes.tsv`) lives on a branch named `kit-data`, at its root, written by the `record` job of `checks.yml` with the workflow's token; the ruleset `coop-kit: kit-data` blocks its deletion and force pushes, and in a repository of an organization also lets only GitHub Actions and the admins create or update it | Current |
| D-046 | 2026-12-08 | `docs/team.toml` holds no contact information of a person. A member is a handle, a language and a time zone; `team.py check` refuses any other field. It replaces D-042. | Current |
| D-045 | 2026-12-08 | The CI checks only that a branch is not `main` and is written in lower case letters, digits, `.`, `_`, `-` and `/`. A prefix per person or per item is left to the team. | Current |
| D-043 | 2026-12-07 | The rules and the skills keep the word "owner". One sentence at the top of the template's `AGENTS.md` and of the user-level rules says that the owner is the leader of `docs/team.toml` and that a report goes to whoever asked for the work. | Current |
| D-041 | 2026-12-07 | One minor version per phase: the changes of a phase go under the next minor version, unreleased, and it gets its date when the phase closes. K0 closes as 0.1.0, S0 builds 0.2.0, and 1.0.0 stays the release after the pilot. | Current |
| D-039 | 2026-12-08 | When the original's rules are in a file of the user, the Co-op kit takes its own out of it, does not add its skills, and counts the defaults of either kit. Assumed, not contested. | Current |
| D-038 | 2026-12-07 | The plan is approved for development. The approved state is the first commit of `main` in brahm/project-kit-co-op, and phase K0 starts. | Current |
| D-037 | 2026-12-07 | The kit is under the MIT licence, the same as the original Project Kit. | Current |
| D-035 | 2026-12-07 | The Co-op kit installs beside the original on the same machine, with its own command (`coop-kit`), home folder, variables and markers, and has its own version: 0.1.0 at the start and 1.0.0 at the release after the pilot; `docs/kit.md` says which version of the original it stands on | Current |
| D-033 | 2026-12-07 | The project is named Project Kit Co-op, with no Portuguese version of the name, and lives in a new repository, brahm/project-kit-co-op, which starts with no history of versions or pull requests. | Current |
| D-032 | 2026-12-07 | The repository is in en-US with a Portuguese version, in the same mould as the original Project Kit. | Current |
| D-031 | 2026-12-07 | The team defines it. With one developer it is their account. When more developers join, the team decides whose account is used. | Current |
| D-030 | 2026-12-07 | The target is Project Kit Co-op, a kit separate from the original Project Kit. | Current |
| D-029 | 2026-12-07 | In the Distribution view of the team dashboard, the agent's suggestion stays on top and the board per person below. | Current |
| D-028 | 2026-12-07 | Each collaborator uses their own account and the kit reads no quota and no invoice of any provider: capacity is declared in days per week in docs/team.toml, a spent quota is a notice from the collaborator, consumption per person appears only as load, and quality is counted per agent, never as a ranking of people | Current |
| D-027 | 2026-12-07 | No outside coordination tool becomes a dependency of the kit; ideas from agent-sync, Beads, ccpm and Backlog.md come in: the atomic claim through git, dependencies and the ready item, the local board and the summary of the team | Current |
| D-026 | 2026-12-07 | The dashboard keeps no state of its own and acts in two levels: published, where the action becomes a sentence for the agent and a link to the service, and local (`dashboard.py --serve`, only on 127.0.0.1), where the action is applied through the git and the login of whoever opened it; a service token in the browser, the service's native board and a coordination server stay out | Current |
| D-025 | 2026-12-07 | The distribution of the work is a record of the project: the inventory gains the columns `owner` (who does the item) and `depends` (which item it depends on); the leader distributes and redistributes, and each collaborator takes a ready item that has no owner; what is in progress stays in the branch and the PR (D-011) | Current |
| D-024 | 2026-12-07 | The kit empowers amateurs and solo programmers in building software. The version for squads coordinates a large project so that several collaborators divide the work, each on their own account, and reach a result faster. | Current |
| D-023 | 2026-12-07 | The leader has an agreed time to answer a proposal, and after it the author seeks the agreement of the others. The dashboard measures the wait of the proposals and warns when it asks for a looser policy. A check that fails repeatedly in the PRs of the same agent or model becomes a lesson and a guard. | Current |
| D-022 | 2026-12-07 | Working with several collaborators requires git and a shared remote; a folder without git or the files of a Claude Project stay with one collaborator | Current |
| D-021 | 2026-12-07 | Sessions are recorded per person in docs/dashboard/sessions/ and added up on the dashboard; the team can turn the record off | Current |
| D-020 | 2026-12-07 | GitLab and Gitea stay as options, delivered after GitHub, each with the guarantee the service offers; cloud sessions exist only with GitHub; Gitea leaves if the automatic review does not run in its CI | Current |
| D-019 | 2026-12-07 | Rule 3 keeps three levels with several collaborators: what needs agreement, what the agent assumes and the approval of the PR confirms, and the how | Current |
| D-018 | 2026-12-07 | The agreement is the approval of the pull request, verified by a check in the CI against the policy of docs/team.toml read from the base branch; main only holds what was agreed, and a proposal is an open PR | Current |
| D-017 | 2026-12-07 | The kit serves teams of 1 to 8 collaborators and behaves by the size of the team in docs/team.toml, with no mode to turn on: with one it acts as today's kit, from two on the agreement applies; the records have the same format in both cases | Current |
| D-016 | 2026-12-07 | GitHub, GitLab and Gitea are the repository services considered; whatever breaks much of what exists on GitHub is dropped | Current |
| D-015 | 2026-12-07 | A project can start with one collaborator and receive others over time, or start with several | Current |
| D-014 | 2026-12-07 | All collaborators use the kit and have the same controls of the project | Current |
| D-013 | 2026-12-07 | A change of scope, or something new or different, is propagated to the other collaborators and only holds with the agreement of the leader or of the others | Current |
| D-012 | 2026-12-02 | The guarantee stays in the CI and in the rules of the repository service; local hooks only warn | Current |
| D-011 | 2026-12-02 | Who is doing what right now stays in the branches and the PRs, not in files of the repository | Current |
| D-003 | 2026-12-02 | What has no meaning for a team of one person is marked N/A for it, and the reverse | Current |
| D-002 | 2026-12-02 | Out-of-scope items keep their row and their reason in the inventory | Current |

## Replaced

| Id | Date | Decision | Status |
| --- | --- | --- | --- |
| D-044 | 2026-12-08 | The hooks of the agents keep refusing `gh pr create` and `gh pr ready` while the change has no code review recorded. The step of `checks.yml` that fails such a pull request is the guarantee D-012 asks for. | Replaced by D-060 |
| D-042 | 2026-12-07 | A member of `docs/team.toml` may give an `email`, git's `user.email`. It is the third way to know who the collaborator of a session is. | Replaced by D-046 |
| D-040 | 2026-12-07 | Project Kit Co-op is a fork of the original at 1.23.1. Its files are its own from then on, no new version of the original is taken, and nothing goes back to it as a routine. It replaces D-034, whose import into the mould of the original stays as it was done. | Replaced by D-058 |
| D-036 | 2026-12-07 | No pull request and no version is opened until Brahm approves the plan for development. | Replaced by D-038 |
| D-034 | 2026-12-07 | The repository becomes the source of the kit in the mould of the original (`project-template`, `install.sh`, `user-level`, `desktop`, `tools`, `site`, `assets`), imported from Project Kit 1.22.0 as one commit on a branch that follows the original, one commit per version, so that each new version arrives by merge and the history of commits and pull requests of the original stays out; the records of this project and the installed kit that runs it stay at the root | Replaced by D-040 |
| D-010 | 2026-12-02 | The repository of this project is in pt-BR; whatever is taken to brahm/project-kit is translated to English | Replaced by D-032 |
| D-009 | 2026-12-02 | The automatic review of the team mode is paid by an API key of the organisation, not by a member's personal plan | Replaced by D-031 |
| D-008 | 2026-12-02 | Session metrics stay out of the repository; publishing them added up per person is opt-in | Replaced by D-021 |
| D-007 | 2026-12-02 | The team mode requires an organisation with GitHub Team or a public repository, because it needs rulesets | Replaced by D-020 |
| D-006 | 2026-12-02 | One product decider and owners per technical area, recorded in docs/team.md | Replaced by D-013 |
| D-005 | 2026-12-02 | The team mode is designed for squads of 2 to 8 people | Replaced by D-017 |
| D-004 | 2026-12-02 | The squad version is a team mode of the same Project Kit, not a separate kit; the solo mode is a team of one person | Replaced by D-030 |
| D-001 | 2026-12-02 | The team mode of Project Kit, done when the inventory of the plan is built and validated in a pilot. | Replaced by D-030 |
