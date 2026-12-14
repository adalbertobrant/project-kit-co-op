# Installing and updating the kit

(Português: [INSTALACAO.md](INSTALACAO.md).)

Project Kit Co-op is the starting point for projects that a team builds
with coding agents.
This install manual is for the maker who installs it, and covers the three cases:
a new project, a project already under way, and an update, which is
optional. The simplest way is a prompt to your coding
agent; underneath, everything is done by one script, `install.sh`, on your
own computer. Everything runs on your Claude Pro or Max plan, with no API
key. To run it on another provider's models or on a model on your
computer, see [OTHER-MODELS.md](OTHER-MODELS.md). The
[Guides](https://brahm.github.io/project-kit-co-op/en/guides/) page shows every
case step by step, with the commands to copy and a picture of each
screen where you act, and the
[Team manual](https://brahm.github.io/project-kit-co-op/en/manual/team/)
shows a team at work.

What gets installed is a harness for the agent, with the hooks, checks and
review that hold it, and the records that ground it in what the project
already knows. The [README](README.md#harness-and-grounding) explains both
terms. The hooks are part of what the installer sets up. In an agent or
app that runs none, the rest depends on the agent following the rules,
and on a repository on GitHub the CI still checks each pull request.

The kit is a starting point. Once a project has started from it, or
taken it in, the project grows from there: the team changes its rules,
adds features, or takes out what it does not want. It needs no newer kit
to keep working. When you ask for a code review or a security audit, the
agent looks for bugs and security problems in the whole project, the
kit's own files included. Updating stays possible ("Update", below), and
it is the team's choice. Start each new project from the newest kit:
`install.sh new`, `existing` and `auto` fetch it first.

## What you need

- `bash`, `git` and Python 3.11 or later, on Linux, macOS, or Windows in
  WSL (see "Windows" below).
- The GitHub CLI, [`gh`](https://cli.github.com), for the GitHub part (the
  repository, the secret and the rules of `main`). If it is not signed in,
  the installer runs `gh auth login` for you, and adds the `workflow`
  permission that pushing the kit's workflows needs.
- Claude Code, for `claude setup-token`, if you want the automatic review
  of each pull request to run on your Claude Pro or Max plan. Without it,
  the installer asks you to paste a token made on another computer, or
  skips that step.
- Optional: the `ocr` CLI (`npm install -g @alibaba-group/open-code-review`,
  with Node.js), which chooses the files and the rules of each code
  review exactly; without it the review uses git. It needs no API key.
- Optional: [`reuse`](https://reuse.software) for the licence check
  (`pipx install reuse`).
- Optional: [`uv`](https://docs.astral.sh/uv/), with which the project's
  sessions build a graph of the code (`scripts/code-graph.sh`, with
  Graphify) and ask it how the code fits together instead of reading it
  all. Nothing to install in the project, no hook, no service; without
  `uv` the agent reads the code directly.
- Optional: the CLIs of two providers, `claude` (Claude Code) and `codex`
  (Codex), each signed in with its plan, for the cross review: before
  each pull request the other provider also reviews the change. How to
  prepare them is in [Preparing for the cross review](#preparing-for-the-cross-review);
  the installer asks about it only when it finds both ready.
- Optional, instead of a Claude plan or beside it: another provider's
  models (OpenRouter, DeepSeek, GLM, Kimi, MiniMax) or a model on your
  computer (Ollama), with Claude Code, Pi or OpenCode. What each runs of
  the kit, and what it leaves out, is in [OTHER-MODELS.md](OTHER-MODELS.md).

## From a prompt (the simplest)

Open your coding agent where the project is: an empty folder for a new
project, the project you already have, or a Claude Project. Any of Claude
Code, Codex, Antigravity, Copilot, Cursor, OpenCode or Pi will do, in a
terminal or in a desktop app (the Code tab of the Claude app, the Codex
app, Cursor, VS Code), and so will a thread of a Claude Project. You name
no folder and no repository. Paste:

```text
Install Project Kit Co-op (https://github.com/brahm/project-kit-co-op) in this folder:
read https://raw.githubusercontent.com/brahm/project-kit-co-op/main/INSTALL-AGENT.md
and follow it. What I want to build: ...
```

(For a project under way, leave out the last sentence.) The agent fetches
the kit into `~/.coop-kit` and runs `install.sh detect`, which finds the
agent, whether it runs on your computer or in the cloud, the folder or
repository it was opened in (in a Claude Project with no repository, the
Project's files), git and its remote, and your GitHub sign-in. It asks
you once for what it cannot work out, runs `install.sh auto` with every
value, and then
starts the project from your brief, or adopts the kit in your code, in
the same conversation. To update, which is optional, paste the same
prompt in a project that has the kit: it runs `install.sh update` and the `update-from-template`
skill. A project of the original Project Kit is left as it is, and the
agent tells you so: moving it to the Co-op kit is `coop-kit migrate`
([below](#from-the-original-project-kit)).

The agent first checks where it runs:

- **On Windows** the kit lives in WSL. If WSL is there, the agent runs
  the installer through it and tells you to open the agent inside WSL
  from then on; if not, it asks you to run `wsl --install` and paste the
  prompt again (see "Windows" below).
- **In a chat with no terminal** (a Claude or ChatGPT chat, for example)
  nothing can be installed: the agent fills in the kit's Project
  instructions for you to paste (`desktop/project-instructions.md`),
  points you to the zipped skills for Claude, and tells you which agent
  to open for the full kit.
- **In a thread of a Claude Project with no repository**, the kit goes in
  as files in the Project's files, without git, and the agent gives you
  one line to add to the Project instructions, so that every thread
  follows it. Threads in the cloud run no hooks: they run the checks
  themselves.
- **In the cloud with a repository** (a Claude Project thread or a cloud
  session), the kit goes on a branch, and the agent gives you the command
  for the GitHub part, which needs your own terminal.
- **With a remote that is not GitHub** (GitLab, Gitea), everything is
  installed but the automatic review and the rules of `main`, which the
  GitHub part sets up. On GitLab and Gitea, `coop-kit gitlab` or
  `coop-kit gitea` sets them up afterwards ([The GitLab part](#the-gitlab-part),
  [The Gitea part](#the-gitea-part)).

Two steps stay with you, in a terminal of your own, because they are
interactive and the agent cannot type into them:

- `gh auth login -h github.com -s workflow`, only if `gh` is not signed in
  (the agent tells you).
- `scripts/setup-github.sh`, at the root of the project, to save the token
  of your Claude plan for the automatic review. It offers to run `claude
  setup-token` and reads the token without showing it, so the token never
  passes through the conversation. Do not paste it in the chat.

The procedure the agent follows is [INSTALL-AGENT.md](INSTALL-AGENT.md).
The sections below are the same steps by hand.

## Preparing for the cross review

The cross review is optional: before each pull request, the model of the
other provider also reviews the change, as a second opinion that the
agent checks like its own (`docs/kit.md` of the project, "The cross
review"). It needs a plan with each provider, a Claude Pro or Max plan
and a ChatGPT plan with Codex (Plus or Pro), and both command-line tools
signed in on the computer where you work. A thread or session in the
cloud starts each time on a new machine with neither sign-in, so the
cross review runs on your computer only. With one plan, skip this
section: nothing else in the kit needs it.

Do it once, before installing the kit or at any time after, in the
terminal where your agent runs (in WSL on Windows):

1. **Install Claude Code**, if it is not there (`claude --version`):

   ```sh
   curl -fsSL https://claude.ai/install.sh | bash   # or: brew install --cask claude-code
   ```

2. **Install Codex**, if it is not there (`codex --version`):

   ```sh
   npm install -g @openai/codex                     # or: brew install --cask codex
   ```

3. Sign in to each with its plan. Both open your browser.

   ```sh
   claude auth login      # the account of your Claude Pro or Max plan
   codex login            # choose "Sign in with ChatGPT"
   ```

   Sign Codex in with ChatGPT, not with an API key: the cross review
   refuses a Codex signed in with a key, because a key bills each review
   by use. It also ignores `ANTHROPIC_API_KEY`, `OPENAI_API_KEY` and
   `CODEX_API_KEY` in your shell for the same reason.
4. Check. In the project's folder, `coop-kit detect` prints
   `Cross review: ready` once both are signed in. Otherwise it says what
   is missing, such as `codex not signed in with ChatGPT (codex login)`.
5. Turn it on. The installer asks when it finds both ready
   (`coop-kit`, `coop-kit new NAME`, `coop-kit existing`). For a
   project that already has the kit, `coop-kit update --cross-review on`
   in its folder, or `cross_review = true` in its `docs/review.toml`.
   `--cross-review off` turns it off.

Each review takes a few minutes of the reviewer's plan. When a sign-in
expires, the review says so, skips the second opinion and goes on; sign
in again with the command of step 3.

## Getting the installer

One line, in a terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit-co-op/main/install.sh | sh
```

It checks `git`, `bash` and `python3` (and says how to install what is
missing), keeps the kit in `~/.coop-kit` (or `COOP_KIT_HOME`), updating
it when it is already there, adds the command `coop-kit` to
`~/.local/bin` (and that folder to your PATH, in the file a new terminal
reads), and installs in the current folder (`install.sh auto`): it says
what it found (an empty folder, a project under way, a project with the
kit; git, the remote, the GitHub sign-in) and what it will do, asks only
what it cannot find out, and does it after you agree. In your home
folder it asks the name of a new project and makes its folder there.
Your system's language and time zone answer two of its questions: a
computer in Brazilian Portuguese gets reports and a dashboard in
Portuguese. `coop-kit detect` only says it. To choose the command yourself, add it
after `sh -s --`:

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit-co-op/main/install.sh | sh -s -- new my-project
```

Below, `install.sh` stands for the command `coop-kit`, or for
`install.sh` in a clone of the kit (`git clone
https://github.com/brahm/project-kit-co-op coop-kit`) if you prefer one.
`coop-kit new`, `coop-kit existing` and `coop-kit` alone first bring
`~/.coop-kit` to the newest kit, so that each project starts from it. A
clone of your own stays as it is: run `git pull` in it before a new
project.

## What the installer finds

With no command, `install.sh` looks before it asks (`install.sh auto` is
the same). `install.sh detect` prints what it found and the command it
would run, and changes nothing. An illustrative output:

```console
$ coop-kit detect
Agent:        you, at a terminal
Where:        on this computer
Folder:       /home/ana/projects/my-site (has files)
Git:          repository, remote on github (ana/my-site)
GitHub CLI:   signed in
Team:         you alone, as the leader (--member LOGIN adds another person)
Cross review: not offered: it needs both claude and codex installed here
Plan:         install.sh existing /home/ana/projects/my-site
```

A line `Note:` says what was left out and why, and a line `To ask:` what
only you can say, such as the name of a project made in the files of a
Claude Project. A line `Models:` appears when Claude Code is pointed to
another provider or to a model on your computer
([OTHER-MODELS.md](OTHER-MODELS.md)).

| It finds | It does |
| --- | --- |
| An empty folder, or a name with no folder yet | A new project (`install.sh new`, below) |
| A folder with files | The kit in a project under way (`install.sh existing`, below) |
| A folder with `docs/kit.md` | An update (`install.sh update`, below) |
| A folder with files and no git, on your computer | Asks whether to make it a repository (`git init`); if you say no, the files only (`--no-git`) |
| A thread of a Claude Project with no repository | The files only, in the Project's files, and the line to add to the Project instructions |
| The cloud, or Cowork | The same, in the repository cloned there, or the files only when there is no git. No GitHub part: run `install.sh github` later, in a terminal of your own |
| A remote on GitLab, Gitea or another host | Everything but the GitHub part |
| `gh` missing or not signed in | The GitHub part is skipped: `gh auth login -h github.com -s workflow`, then `install.sh github`. (`install.sh new` and `existing`, when you name the command at a terminal, sign in for you instead) |

## Windows

The kit runs in WSL, the Linux inside Windows. Once, in PowerShell:

```powershell
wsl --install
```

Restart if asked, open "Ubuntu" from the Start menu, install the tools
(`sudo apt install git python3`, and `gh` as https://cli.github.com
says), and run the line above there. Keep your projects in your WSL home
(`cd ~`): under `/mnt/c` they work, but more slowly. Claude Code, VS Code
and the other agents open WSL folders directly. The installer refuses Git
Bash, MSYS and Cygwin and says this.

## A new project

```sh
install.sh new my-project
```

In order, it:

1. Copies the template to the folder `my-project` and runs
   `init-project.sh` in it. The name, the maker's name, languages, time zone and
   licence come from your defaults (see "Your rules for every project" below) or the options
   you give; whatever is still missing is asked.
2. Makes the first commit, on `main`.
3. Creates the GitHub repository `your-account/my-project`, private, and
   pushes `main` to it.
4. Turns the automatic review on (`scripts/setup-github.sh`, below): it
   offers to run `claude setup-token`, asks you to paste the token
   without showing it, saves it as the secret `CLAUDE_CODE_OAUTH_TOKEN`,
   and protects `main`.
5. Offers to install the kit's rules and skills for all your projects, if
   they are not there yet.

Then open your agent in the folder and say what you want to build:

```sh
cd my-project && claude
```

It sees that the project has not been started and plans it with you (the
`start-project` skill).

Useful options: `--member LOGIN` once for each other person of the team
(from two members on, `main` needs another person's approval), `--leader
LOGIN` when the leader is not you, `--public` for a public repository, `--github-owner ORG`
to create it under an organisation, `--no-github` to stay on your computer,
`--no-git` to keep the files without a git repository, `--cross-review on`
for a second review by the other provider, `--model sonnet` (or the
model that will do most of the work) to pick the profile of the rules
(`docs/kit.md`, "Profiles"), `--summary "a tool
that ..."`, `--tools claude,codex` for the agents you use (`claude`,
`codex`, `pi`, `opencode`, `antigravity`, `copilot`, `cursor`; all by default), `--copy` if
links are a problem. `install.sh --help` lists them all.

If something fails halfway (no network, a typo in the token), fix it and
run the same command again: the steps already done are kept.

## A project under way

In the folder of the project, or naming it:

```sh
install.sh existing            # or: install.sh existing path/to/project
```

It never overwrites a file of yours:

| Your file | What the installer does |
| --- | --- |
| Does not exist | Adds the kit's |
| `AGENTS.md` | Adds the kit's rules at its end, between marker lines |
| `CLAUDE.md` | Adds the import of `AGENTS.md`, if it has none |
| `.claude/settings.json` | Adds the kit's permissions and hooks to yours |
| `.gitignore`, `.gitattributes`, `.github/CODEOWNERS` | Adds the lines it lacks |
| A workflow with the kit's name (`checks.yml`) | Adds the kit's as `kit-checks.yml` |
| Any other file (`README.md`, `docs/README.md`, ...) | Keeps yours, and lists it |

A folder without git gets the files only with `--no-git`; otherwise
`install.sh auto` offers to make it a repository first.
When your working tree is clean, the kit goes on a new branch,
`coop-kit`; nothing is committed. If the repository is on GitHub, the
GitHub part runs too; it asks before protecting `main`, because from then
on `main` changes only through pull requests.

Then open your agent in the project and say "adopt the kit in this
project". It reads your code and README as the brief, writes the goals,
decisions, inventory and roadmap from what exists, merges the files the
installer kept with the kit's, makes the checks pass on your code, and
opens a pull request.

## The GitHub part alone

For a project made otherwise, for one installed in the cloud or while
`gh` was not signed in, or to replace the token when it expires (about a
year):

```sh
install.sh github                       # in the project: what is missing
scripts/setup-github.sh --replace-token # in a project of the kit: a new token
```

What it sets on the repository:

- The secret `CLAUDE_CODE_OAUTH_TOKEN`. The token goes from your
  terminal to `gh secret set` through a pipe: never to a file, never on a
  command line. A secret that exists is kept unless you pass
  `--replace-token`.
- The ruleset `coop-kit: main` on the default branch: changes arrive by
  pull request; the checks `Review` and those of `checks.yml` must pass;
  a change to `.github/` or to the review's script waits for the maker,
  as Code Owner. No approval count is asked for, because a personal
  account cannot approve its own pull request; when a change waits for
  you as Code Owner, you merge it with the bypass, which works only
  through a pull request, never by a direct push.

GitHub Free has no rulesets for private repositories. The script then
says so and goes on: the review still comments on every pull request, but
cannot stop a merge. Make the repository public, or move to GitHub Pro,
and run it again.

## The GitLab part

GitLab and Gitea were checked on stand-ins of their APIs, not yet on
a real server ([docs/parity.md](docs/parity.md)). If something does not
work as this section says, [open an issue](https://github.com/brahm/project-kit-co-op/issues): what you ran and
what it printed.

On GitLab, `.gitlab-ci.yml` runs the same checks, the agreement, the
automatic review and the dashboard. At the root of the project, with
`glab` signed in as a maintainer:

```sh
coop-kit gitlab                                   # the CI's token, the review's, main protected
scripts/setup-gitlab.sh --ci-project GROUP/NAME   # a team: the CI file kept apart
```

It saves the CI's token (a project access token where the plan has
them, else one you paste) and the review's as masked variables of the
jobs that run the target branch's scripts, protects `main`, and
schedules the dashboard. A merge request runs its own CI file, which
could read those variables, unless the file is kept in a project only
the leader changes: in a team, keep it there. On Free, GitLab requires
no approval and the `Agreement` job holds the merge. The
details are in `docs/kit.md`, "GitLab".

## The Gitea part

On Gitea, `.gitea/workflows` runs the same checks, the agreement, the
review and the dashboard (as an artifact: Gitea has no Pages). Add
`service = "gitea"` to `docs/team.toml`, turn Actions on in the
repository, and at the root of the project, as an admin:

```sh
GITEA_TOKEN=... coop-kit gitea     # or typed when asked; GITEA_URL if the server is not the remote's host
```

It saves the review's secret and protects `main` with the checks
`Checks`, `Agreement` and `Review`, and in a team one approval. The
details are in `docs/kit.md`, "Gitea".

## A team

The leader adds each person, in a pull request, and each person prepares
their own machine:

```sh
coop-kit member add LOGIN     # the leader, in the project: docs/team.toml and CODEOWNERS
coop-kit join                 # the new member, in their clone, once the change is merged
```

`member` also takes `remove`, `leader` (another member leads) and
`payer` (whose account pays the automatic review). When the team grows
from one to two, it asks whose account pays the review, which needs the
agreement of all. Once that pull request is merged, `coop-kit github`
protects `main` for the team: another person's approval, and code
owners with a second owner (D-049). `join`
checks that you are in `docs/team.toml`, installs the merge driver of
the records in your clone and offers the rules for your user; it changes
no file of the project. Whoever pays the review saves its secret with
`coop-kit github`.

The [Team manual](https://brahm.github.io/project-kit-co-op/en/manual/team/)
follows a team of four on an example project, from adding the first
collaborator to handing over an item in progress.

## Your rules for every project

```sh
install.sh user
```

Adds the kit's working rules to `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`
and `~/.pi/agent/AGENTS.md` (between marker lines), copies the skills, and
asks once for your defaults for new projects: your name, languages, time
zone, licence and GitHub account. `install.sh new` and `existing` use
those defaults, so they ask less. It never overwrites a file of yours;
edit the defaults where it wrote them. `install.sh user --help` lists the
options. OpenCode reads Claude Code's files while it has no
`~/.config/opencode/AGENTS.md` of its own; with one, `install.sh user
--tools opencode` adds the rules there too.

## Update

Updating is optional. A project made from the kit keeps working as it
is, and grows from where it started. Update it when a later version of
the kit brought something the team wants.

```sh
install.sh update                       # in a project, or: install.sh update path/to/project
```

`coop-kit` with no command, in a project that has the kit, does the
same.

1. Updates your copy of the kit (`git pull` in `~/.coop-kit`, or in your
   clone).
2. If the kit's rules are installed on your computer, replaces its rules and its
   skills with the new version, keeping your defaults.
3. In a project, compares its kit version (`docs/kit.md`) with the
   newest, and says what to do.

The project itself is updated by its agent, when the team chooses: say
"update the kit". It reads the kit's `HISTORY.md` from the project's
version on and merges the new kit into the project's files with
`scripts/update-kit.py`, keeping what was fitted to the project, the
checks of its language and the rules of its own (the
`update-from-template` skill). Where the kit and the project changed the
same lines, it shows both for you to choose. Then it runs the checks and
opens a pull request, with the update alone in it.

## From the original Project Kit

```sh
coop-kit migrate                        # in the project, or: coop-kit migrate path/to/project
```

1. Stops unless the project has the original Project Kit (its
   `docs/kit.md` names that template), with every change committed.
2. Makes the branch `kit/migrate`, so the history stays and the move
   comes as one pull request.
3. Replaces the files that come from the kit (the rules, the skills,
   `scripts/`, the workflows, the agents' hooks) with the Co-op kit's,
   adds the new ones, such as `docs/team.toml`, and lists each.
4. Converts the records to the formats of the Co-op kit
   (`scripts/records.py migrate`). The team has one person until you add
   the others (`coop-kit member add`).

Then say "finish the migration to the Co-op kit" to the project's
agent: it brings back what the original kit had fitted to the project,
from `git diff main -- FILE`, runs the checks and opens the pull
request.

## Starting from GitHub's "Use this template"

If you prefer the button, make a repository of the template folder once:

```sh
cp -R coop-kit/project-template my-template && cd my-template
git init -b main && git add -A && git commit -m "Agent project template"
gh repo create my-template --private --source . --push
```

and mark it "Template repository" in its settings. A project made with the
button is filled by the agent when you first open it; run
`scripts/setup-github.sh` in it to turn the review on. Do not use the
button on the kit's repository itself: that copies the whole kit.
