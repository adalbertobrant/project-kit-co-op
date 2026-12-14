# Installing Project Kit Co-op: the procedure for a coding agent

The maker pasted a prompt asking you to install this kit where you were
opened. The prompt is in [INSTALL.md](INSTALL.md), "From a prompt", in
English and Portuguese. It is the same for a new project, a project under
way and an update, and it names no folder and no repository: you find
them. Do it with `install.sh`, and leave nothing for the maker to do but
the steps that need their own terminal. Talk to the maker in their
language, and call them the maker.

Your shell has no terminal: `install.sh` and the scripts it runs ask
nothing and take their defaults. Give every value as an option, and ask
the maker what the installer says only they can say.

## 1. Can you run a shell?

| What you have | What to do |
| --- | --- |
| A shell on Linux, macOS, or Windows inside WSL; on the maker's computer or in the cloud | Go on with step 2 |
| Windows, with PowerShell, cmd or Git Bash (`uname` says `MINGW`, `MSYS` or `CYGWIN`) | The kit runs in WSL: see "Windows" below |
| No shell at all, only chat or file tools (a Claude or ChatGPT chat, a Project with no Code tab) | See "No shell" below |

### Windows

The kit's checks and hooks need bash and Python, so on Windows the project
lives in WSL and the agent runs there. Check with `wsl.exe -e true`.

- WSL works. Run every command of this page through
  `wsl.exe bash -lc '...'`, in the project's folder seen from WSL
  (`wsl.exe wslpath -a 'C:\...'`); for a new project with no folder yet,
  offer one in the WSL home (`~/projects/NAME`), which is faster than one
  under `C:`. At the end, tell the maker to open their agent inside WSL
  from then on: a CLI in the "Ubuntu" terminal, VS Code or Cursor with
  "Connect to WSL". An app that cannot open WSL folders uses its CLI in
  Ubuntu instead.
- No WSL. Ask the maker to run `wsl --install` in PowerShell as
  administrator, restart, open "Ubuntu" once to create their user, and
  paste the same prompt again. Change nothing.

### No shell

The kit's checks and hooks cannot run here, but its rules and skills can.
Ask the questions of step 3 that apply (what the project is, the maker's
name and languages), fill in the text of
[desktop/project-instructions.md](https://raw.githubusercontent.com/brahm/project-kit-co-op/main/desktop/project-instructions.md)
with the answers, and give it to the maker to paste in the Project's
instructions, as that page says. In Claude, also point them to the zipped
skills of `desktop/claude-skills/` (Settings > Capabilities > Skills).
Then tell them the full kit, with its checks, installs from an agent with
a terminal (the Code tab of the Claude app, the Codex app, Cursor, VS Code
with Copilot, or any CLI), with this same prompt. Do not copy the
template by hand: the installer merges what a project under way already
has and writes each agent's settings, and a copy by hand gets that wrong.

## 2. Fetch the kit and look

- The tools. `bash`, `python3` (3.11 or later); `git` unless the
  project has none; `gh` for the GitHub part. If one is missing, install
  it when you can without a password (Homebrew on macOS); otherwise give
  the maker the command for their system and stop. `uv` is optional: with
  it, the project's sessions can ask `scripts/code-graph.sh` how the code
  fits together instead of reading it all.
- The kit. Fetch it with the installer itself, which keeps it in
  `~/.coop-kit` (updating it when it is there) and adds the command
  `coop-kit` for the maker's next projects:

  ```sh
  curl -fsSL https://raw.githubusercontent.com/brahm/project-kit-co-op/main/install.sh | sh
  ```

  With no terminal and no arguments it only fetches. From here on, `$KIT`
  is `${COOP_KIT_HOME:-$HOME/.coop-kit}`.
- What is here. Run `"$KIT/install.sh" detect` in the folder you were
  opened in. It names the agent, where it runs (the maker's computer,
  Cowork, or the cloud), the folder (the repository you are in; in the
  cloud, the repository cloned there or else the files of the Claude
  Project), whether it has git and a remote (GitHub, GitLab, Gitea,
  another host), the GitHub sign-in, and the plan: the command it would
  run, with its notes and what only the maker can say (`To ask`). A line
  `Models:` says that you run on another provider's models or on the
  maker's computer: tell the maker, in your summary, what that leaves
  out ([OTHER-MODELS.md](OTHER-MODELS.md)).
- The maker's defaults. The section between the lines
  `project-kit-co-op: owner defaults` in `~/.claude/CLAUDE.md`, when it
  is there: the maker's name, languages, time zone, licence, GitHub account.

What the plan means, by case:

| Detected | What happens |
| --- | --- |
| The folder has `docs/kit.md` | An update: see "Updating" below |
| The folder has the original Project Kit (`Plan: none`) | Nothing: the Co-op kit does not go over it. Tell the maker the project stays on the original (`agent-kit`), or moves to the Co-op kit with `install.sh migrate`, on a branch of its own; run it only when the maker asks, then follow its last lines |
| An empty folder | A new project; with git and `gh` signed in, a private GitHub repository too |
| A folder with files | A project under way: the kit goes on a branch `coop-kit`, without overwriting anything |
| A folder with files and no git, on the computer | The installer makes it a repository (`git init`) unless the maker says `--no-git` |
| A thread of a Claude Project, with no repository | The kit goes in as files (`--no-git`) in the Project's files; the maker adds one line to the Project instructions, which the installer prints |
| The cloud (a Claude Project thread or a cloud session) with a repository | The kit goes on a branch of it; the GitHub part is left for the maker's own terminal |
| Cowork, on a folder of the maker's computer | As in the cloud: a branch when the folder is a repository, the files only (`--no-git`) when it is not; the GitHub part is left for the maker's own terminal |
| A remote that is not GitHub (GitLab, Gitea, another host) | Everything but the automatic review and the rules of `main`, which are made for GitHub |
| `gh` missing or not signed in | The GitHub part is skipped: ask the maker to run `gh auth login -h github.com -s workflow` in their own terminal, then `install.sh github` |

## 3. Ask once

In one message, each question with the answer you will assume. Ask only
what neither `detect` nor the defaults answered:

- Every item `detect` printed as `To ask`.
- New project: what it is (one line, for `--summary`; the rest of what
  they say is the brief of step 5), its name when there is no folder to
  name it, public or private (private), and the GitHub account or
  organisation (the signed-in one).
- Project under way: whether `main` may be protected, so that from then
  on it changes only through pull requests whose checks pass (yes); and,
  when it has no git, whether it may become a repository (yes).
- Both: values missing from the defaults (the maker's name, languages,
  time zone, licence), and whether to also install the kit's rules and
  skills for all their projects (no, unless they ask).
- On the maker's computer, whether they have a Claude plan and a ChatGPT
  plan and want the cross review: before each pull request the other
  provider also reviews the change (no). When `detect` says `ready`,
  pass `--cross-review on`. When it says `not ready`, install what is
  missing as [INSTALL.md](INSTALL.md#preparing-for-the-cross-review)
  says, ask the maker to run the sign-in it names (`claude auth login`,
  `codex login`) in their own terminal, since each opens their browser,
  and pass `--cross-review on` anyway: it starts working once both are
  signed in. In the cloud or in Cowork, do not ask: it cannot run there.

If the maker told you to decide, go on with what you assumed. The kit
sets up every agent it supports, so the maker can change agents later;
pass `--tools` with your own name only if they want just one.

When the folder is a clone of a team's Co-op project (it has
`docs/team.toml` with the kit) and the maker is joining it, the whole
installation is `"$KIT/install.sh" join .`: it changes no file of the
project. If it says they are not a member yet, tell them the leader runs
`coop-kit member add THEIR_LOGIN` first.

## 4. Run the installer

```sh
"$KIT/install.sh" auto . --no-user [--summary "..."] [--name ...] [--public] \
    [--github-owner ORG] [--no-git] [--no-rules] [--cross-review on|off] \
    [--leader LOGIN] [--member LOGIN ...] [--model YOUR-MODEL] \
    [--owner ... --owner-lang ... --dashboard-lang en|pt-BR --repo-lang ... --timezone ... --license ...]
```

Give the folder `detect` chose, when it is not `.`. Give `--model` the
name of the model you run on: it picks the profile of the rules from
`docs/profiles.tsv`. Send the output to a
file and read its end. It does what `detect` said: pushes the first
commit (new project), or puts the kit on a branch `coop-kit` (project
under way), or copies the files (no git); it saves nothing as a secret,
because the token needs a terminal. If it stops, fix the cause and run
the same command again; what is done is kept. For the maker's rules and
skills, for every project, if wanted and on their computer:
`"$KIT/user-level/install-user.sh"` with `--owner`, `--owner-lang`,
`--dashboard-lang`, `--repo-lang`, `--timezone`, `--license` and `--github`.

In a Claude Project with no repository, give the maker the line the
installer printed for the Project instructions, and say where it goes.

## 5. Hand over the token, and go on

When the project is on GitHub, the automatic review needs the token of
the maker's Claude plan. It must never pass through this conversation:
ask the maker to run, in a terminal of their own, at the root of the
project,

```sh
scripts/setup-github.sh
```

which offers to run `claude setup-token` and reads the token without
showing it. If the maker pastes a token in the chat anyway, do not repeat
it or write it anywhere. Tell them to make a new one with
`claude setup-token`, since the one they pasted is now in a conversation.
If you ran in the cloud or in Cowork, the GitHub part also waits for
their terminal:
`curl -fsSL https://raw.githubusercontent.com/brahm/project-kit-co-op/main/install.sh | sh -s -- github`,
at the root of their copy of the project.

Do not wait for it. Read the project's `AGENTS.md` and follow the
`start-project` skill (`.claude/skills/start-project/SKILL.md`): with the
maker's brief for a new project, or adopting the kit for a project under
way. Your session loaded its settings before the kit was there, so the
kit's hooks and skills start working in the maker's next session; until
then, read the skill files yourself. A Claude Project thread runs no hooks
at all: there, run `python3 scripts/status.py` and `scripts/check-all.sh`
yourself. Then report: what was found, what was installed, what you
assumed, and the commands left for the maker, if they have not run them
yet.

## Updating

An update is optional for the team: the project keeps working on the
kit it has, and grows from there as the team shapes it. The prompt,
pasted in a project with the kit, asks for one, so run it; do not tell
the owner that a project must keep up with the kit.

When the kit is already there, `"$KIT/install.sh" auto .` runs the
update; if the project's kit version is older, follow its
`update-from-template` skill with `$KIT` as the template.
