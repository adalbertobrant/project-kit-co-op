#!/usr/bin/env bash
# Installs Project Kit Co-op, in one command, wherever your coding agent
# works: a folder on your computer, a repository, or the files of a Claude
# Project with no repository.
#
#   install.sh [auto] [DIR] [options]  finds the agent, the folder, git, the
#                                      remote and the GitHub sign-in, says
#                                      what it will do, and does it; asks
#                                      only what it cannot find out
#   install.sh detect [DIR]            only says what it found, and the plan
#   install.sh new NAME [options]      a new project: the folder NAME (or .,
#                                      an empty current folder), filled from
#                                      the template, a private GitHub
#                                      repository, the automatic review on
#   install.sh existing [DIR] [opts]   the kit in a project under way (DIR, or
#                                      the current folder), without
#                                      overwriting any file of yours
#   install.sh update [DIR]            the newest kit for your user, and what
#                                      to do in the project DIR
#   install.sh github [DIR]            only the GitHub part: the secret of the
#                                      review and the rules of main
#   install.sh gitlab [DIR]            the same on GitLab: the CI's token, the
#                                      secret of the review, the protection
#                                      of main (scripts/setup-gitlab.sh)
#   install.sh gitea [DIR]             the same on Gitea: the secret of the
#                                      review, the protection of main
#                                      (scripts/setup-gitea.sh)
#   install.sh user [options]          only the rules and skills for your user
#                                      (user-level/install-user.sh)
#   install.sh join [DIR]              prepares you and this machine to work in
#                                      a team project you cloned (DIR), as a
#                                      member of its docs/team.toml, without
#                                      changing a file of the project
#   install.sh migrate [DIR]           takes a project of the original Project
#                                      Kit to the Co-op kit, on the branch
#                                      kit/migrate: the kit's files replaced,
#                                      the records converted, history kept
#   install.sh member add|remove|leader|payer LOGIN [DIR]
#                                      changes the team of the project DIR in
#                                      docs/team.toml and .github/CODEOWNERS,
#                                      for a pull request; protects main again
#                                      on GitHub when the team grows to two
#
# Options of new and existing:
#   --public              make the new repository public (default: private)
#   --github-owner NAME   create the repository under this account or
#                         organisation (default: the one gh is signed in as)
#   --no-github           do nothing on GitHub
#   --no-git              no git repository: the files only (a Claude Project
#                         with no repository, a folder you keep without git)
#   --no-rules            save the secret, but leave the rules of main alone
#   --user / --no-user    install (or not) the rules and skills for your user
#                         too; without either, asked when they are missing
#   --cross-review on|off a second review by the other provider (Codex or
#                         Claude Code) before each pull request; without it,
#                         asked only on a computer that has both CLIs
#                         (also with update)
#   --leader LOGIN        the leader of the team in docs/team.toml (default:
#                         the login gh is signed in as, or the git user)
#   --member LOGIN        another member of the team, once per person; from
#                         two members on, main needs another person's approval
#   --model NAME          the model that does most of the work (opus,
#                         sonnet, a model of another provider, a local one):
#                         picks the profile and the agent (docs/profiles.tsv)
#   --name, --summary, --owner, --repo-lang, --owner-lang, --dashboard-lang,
#   --timezone, --license, --dashboard-url, --tools, --profile, --copy
#                         passed to init-project.sh; a value not given comes
#                         from your defaults (install-user.sh), or is asked
#
# Every command can be run again: what is done is kept, what is missing is
# done. new, existing, migrate, join and auto first take the newest kit into
# ~/.coop-kit, so that a project starts from it; after that, updating a
# project is the team's choice. A project of the original Project Kit is left as it is: the Co-op
# kit does not go over it. Needs bash, Python 3.11 or later, git (but with
# --no-git), and for GitHub the CLI gh.
#
# In one line, on Linux, macOS or Windows (in WSL), with no copy of the kit:
#
#   curl -fsSL https://raw.githubusercontent.com/brahm/project-kit-co-op/main/install.sh | sh
#   curl -fsSL .../install.sh | sh -s -- new my-project
#
# Run that way, it keeps the kit in ~/.coop-kit (COOP_KIT_HOME), updating
# it when it is there, adds the command coop-kit to ~/.local/bin, and then
# does what the arguments say; with none, at a terminal, it runs auto here.

# ---------------------------------------------------------------------------
# The part up to the next line of dashes is POSIX sh: piped to sh, this
# script has no file and maybe no bash, so it fetches the kit and runs the
# kit's copy with bash, giving it the terminal for its questions.
here=
case $0 in
    */install.sh|install.sh) [ -f "$0" ] && here=$(cd "$(dirname "$0")" && pwd) ;;
esac
if [ -n "$here" ] && [ -f "$here/project-template/docs/kit.md" ]; then
    [ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
else
    set -eu
    say() { printf '%s\n' "$*"; }
    die() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }
    case ${COOP_KIT_UNAME:-$(uname -s)} in
        Linux)
            if grep -qi microsoft /proc/version 2>/dev/null; then
                case $PWD in /mnt/[a-z]/*) say 'Note: a project under /mnt/c is slower in WSL; one in your WSL home (cd ~) is faster.' ;; esac
            fi ;;
        Darwin) ;;
        MINGW*|MSYS*|CYGWIN*)
            die 'on Windows, run this in WSL. In PowerShell, once: wsl --install; then open "Ubuntu" from the Start menu and run the same command there.' ;;
        *) say "Note: $(uname -s) was not tested; going on." ;;
    esac
    missing=
    for tool in git bash python3; do command -v "$tool" >/dev/null 2>&1 || missing="$missing $tool"; done
    if [ -n "$missing" ]; then
        if [ "$(uname -s)" = Darwin ]; then hint='brew install git bash python (https://brew.sh), or: xcode-select --install'
        else hint="sudo apt install git bash python3 (or your system's package manager)"; fi
        die "missing:$missing. Install it ($hint) and run the same command again."
    fi
    kit=${COOP_KIT_HOME:-$HOME/.coop-kit}
    url=${COOP_KIT_URL:-https://github.com/brahm/project-kit-co-op}
    if [ -d "$kit/.git" ]; then
        git -C "$kit" pull -q --ff-only || say "Could not update $kit with git pull; using it as it is."
    elif [ -e "$kit" ]; then
        die "$kit exists and is not a copy of the kit; move it, or set COOP_KIT_HOME to another folder"
    else
        say "Fetching the kit into $kit ..."
        git clone -q --depth 1 "$url" "$kit" || die "could not fetch the kit from $url"
    fi
    # The command coop-kit, for next time: coop-kit new NAME, coop-kit update...
    bin=${COOP_KIT_BIN:-$HOME/.local/bin}
    mkdir -p "$bin"
    printf '#!/bin/sh\nexec bash "%s/install.sh" "$@"\n' "$kit" >"$bin/coop-kit"
    chmod +x "$bin/coop-kit"
    case ":$PATH:" in
        *":$bin:"*) ;;
        *)
            # The file a new terminal reads: zsh is the shell of macOS, bash of most Linux.
            case ${SHELL:-} in */zsh) rc=$HOME/.zshrc ;; */bash) rc=$HOME/.bashrc ;; *) rc=$HOME/.profile ;; esac
            if [ -n "${COOP_KIT_BIN:-}" ]; then
                say "Added the command coop-kit to $bin, which is not in your PATH."
            elif grep -qs 'coop-kit: the command' "$rc"; then
                say "Added the command coop-kit to $bin; open a new terminal to type coop-kit."
            else
                printf '\n# coop-kit: the command of Project Kit Co-op\nexport PATH="$HOME/.local/bin:$PATH"\n' >>"$rc"
                say "Added the command coop-kit to $bin, and that folder to your PATH in $rc: open a new terminal to type coop-kit."
            fi ;;
    esac
    # The questions need the terminal: stdin is the script itself, or nothing.
    # (In a subshell: sh leaves at once when the redirection of a builtin fails.)
    if (true </dev/tty) 2>/dev/null; then has_tty=1; else has_tty=; fi
    if [ $# -eq 0 ]; then
        if [ -z "$has_tty" ]; then
            say "The kit is in $kit. Run: coop-kit, in the project's folder (coop-kit detect says what it would do)."
            exit 0
        fi
        set -- auto
    fi
    if [ -n "$has_tty" ]; then exec bash "$kit/install.sh" "$@" </dev/tty; fi
    exec bash "$kit/install.sh" "$@"
fi
# ---------------------------------------------------------------------------

set -euo pipefail

say() { printf '%s\n' "$*"; }
step() { printf '\n==> %s\n' "$*"; }
die() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }
tty() { [ -t 0 ]; }
confirm() {  # confirm "question" default(y|n): true for yes; the default without a terminal
    local answer
    if tty; then read -r -p "$1 [$([ "$2" = y ] && echo Y/n || echo y/N)]: " answer || answer=; fi
    answer=${answer:-$2}
    [[ "$answer" =~ ^[yYsS] ]]
}

KIT=$here
TEMPLATE=$KIT/project-template
KIT_VERSION=$(sed -nE 's/^\| Kit version \| ([^ ]+) \|$/\1/p' "$TEMPLATE/docs/kit.md")

usage() { awk 'NR > 1 { if (!/^#/) exit; print }' "$KIT/install.sh"; }   # the header, whole
COMMAND=auto
case "${1:-}" in
    new|existing|update|migrate|github|gitlab|gitea|user|auto|detect|join|-h|--help|help) COMMAND=$1; shift ;;
    member)
        COMMAND=member
        case "${2:-}" in add|remove|leader|payer) ;; *) printf 'install.sh: member needs add, remove, leader or payer\n' >&2; exit 2 ;; esac
        [ $# -ge 3 ] || { printf 'install.sh: member %s needs a login\n' "$2" >&2; exit 2; }
        MEMBER_ACTION=$2 MEMBER_LOGIN=$3; shift 3 ;;
esac
case "$COMMAND" in
    -h|--help|help) usage; exit 0 ;;
    user) exec "$KIT/user-level/install-user.sh" "$@" ;;
esac

# A project starts from the newest kit: before new, existing, migrate, join or
# auto, the kit in COOP_KIT_HOME is pulled, and this script runs again from
# the new copy. A clone of your own and COOP_KIT_NO_PULL=1 (the tests) stay
# as they are; update pulls by itself.
case "$COMMAND" in
    new|existing|migrate|join|auto)
        if [ -z "${COOP_KIT_NO_PULL:-}" ] && [ "$KIT" -ef "${COOP_KIT_HOME:-$HOME/.coop-kit}" ] \
            && head=$(git -C "$KIT" rev-parse -q --verify HEAD 2>/dev/null); then
            if git -C "$KIT" pull -q --ff-only 2>/dev/null; then
                [ "$(git -C "$KIT" rev-parse HEAD)" = "$head" ] \
                    || COOP_KIT_NO_PULL=1 exec bash "$KIT/install.sh" "$COMMAND" "$@"
            else
                say "Could not update $KIT with git pull; using the kit $KIT_VERSION as it is."
            fi
        fi ;;
esac

ORIG_ARGS=("$@")
TARGET= PUBLIC=0 GITHUB=1 RULES=1 USER_STEP=ask GH_OWNER= NO_GIT=0 CROSS=ask MIGRATE=0 MODEL=
INIT_ARGS=() MEMBERS=()
GIVEN=' '    # the options of init-project.sh given here (no associative array: macOS has bash 3.2)
while [ $# -gt 0 ]; do
    case "$1" in
        --public) PUBLIC=1; shift ;;
        --github-owner) GH_OWNER=$2; shift 2 ;;
        --no-github) GITHUB=0; shift ;;
        --no-git) NO_GIT=1; GITHUB=0; shift ;;
        --no-rules) RULES=0; shift ;;
        --user) USER_STEP=yes; shift ;;
        --no-user) USER_STEP=no; shift ;;
        --cross-review)
            case "${2:-}" in on|off) CROSS=$2 ;; *) die '--cross-review needs on or off' ;; esac
            shift 2 ;;
        --copy) INIT_ARGS+=(--copy); shift ;;
        --member) [ $# -ge 2 ] || die "$1 needs a value"; MEMBERS+=("$2"); shift 2 ;;
        --model) [ $# -ge 2 ] || die "$1 needs a value"; MODEL=$2; shift 2 ;;
        --name|--summary|--owner|--leader|--repo-lang|--owner-lang|--dashboard-lang|--timezone|--license|--dashboard-url|--tools|--profile)
            [ $# -ge 2 ] || die "$1 needs a value"
            INIT_ARGS+=("$1" "$2"); GIVEN="$GIVEN$1 "; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        -*) die "unknown option: $1 (install.sh --help)" ;;
        *) [ -z "$TARGET" ] || die "one folder only, not \"$TARGET\" and \"$1\""; TARGET=$1; shift ;;
    esac
done

need_tools() {
    [ "$NO_GIT" = 1 ] || command -v git >/dev/null || die 'git is not installed'
    command -v python3 >/dev/null || die 'Python 3 is not installed (3.11 or later)'
    python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' || die 'Python 3.11 or later is needed'
}

# GitHub: the CLI, signed in, with the scope that lets git push workflows.
need_gh() {
    command -v gh >/dev/null || die 'the GitHub CLI is not installed: https://cli.github.com, or run with --no-github'
    if ! gh auth status >/dev/null 2>&1; then
        tty || die 'the GitHub CLI is not signed in: run gh auth login'
        say 'The GitHub CLI is not signed in. Signing in now:'
        gh auth login -h github.com -s workflow
    fi
    # A push that adds .github/workflows needs the "workflow" scope.
    local status; status=$(gh auth status -h github.com 2>&1 || true)
    if grep -q 'Token scopes' <<<"$status" && ! grep -q "'workflow'" <<<"$status"; then
        tty || die 'gh needs the "workflow" scope to push the workflows: run gh auth refresh -s workflow'
        say 'gh needs the "workflow" scope to push the workflows of the kit. Adding it:'
        gh auth refresh -h github.com -s workflow
    fi
}

# Your defaults for new projects, written by install-user.sh, fill the
# values of init-project.sh that were not given; then the system's language
# and time zone, so that a beginner at a terminal is asked less.
use_defaults() {
    local file=$HOME/.claude/CLAUDE.md line value
    [ -f "$file" ] || file=${CODEX_HOME:-$HOME/.codex}/AGENTS.md
    [ -f "$file" ] && read_defaults "$file"
    system_defaults
}

system_defaults() {
    local zone=${TZ:-}
    case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in
        pt_BR*)
            given --owner-lang || { INIT_ARGS+=(--owner-lang 'Brazilian Portuguese'); GIVEN="$GIVEN--owner-lang "; }
            given --dashboard-lang || { INIT_ARGS+=(--dashboard-lang pt-BR); GIVEN="$GIVEN--dashboard-lang "; } ;;
    esac
    [ -n "$zone" ] || zone=$(readlink /etc/localtime 2>/dev/null | sed -n 's#.*/zoneinfo/##p')
    if ! given --timezone && [[ "$zone" =~ ^[A-Za-z]+(/[A-Za-z0-9_+-]+)+$ ]]; then
        INIT_ARGS+=(--timezone "$zone"); GIVEN="$GIVEN--timezone "
    fi
}

read_defaults() {
    local file=$1 line value
    while IFS=$'\t' read -r line value; do
        if ! given "$line" && [ -n "$value" ]; then INIT_ARGS+=("$line" "$value"); GIVEN="$GIVEN$line "; fi
    done < <(python3 - "$file" <<'PY'
import re, sys
text = open(sys.argv[1], encoding='utf-8').read()
m = (re.search(r'project-kit-co-op: owner defaults, begin -->(.*?)<!--', text, re.S)
     or re.search(r'agent-project-kit: owner defaults, begin -->(.*?)<!--', text, re.S))  # the original's
if not m:
    sys.exit()
keys = {'Owner': '--owner', 'Language of the repository': '--repo-lang', 'Time zone': '--timezone',
        'Licence': '--license'}
for line in m.group(1).splitlines():
    k, _, v = line.lstrip('- ').partition(': ')
    v = v.strip()
    if v and 'ask me' not in v:
        if k == 'Language of reports and of the dashboard':
            lang = re.match(r'(.*?) \(dashboard code (\S+)\)$', v)
            if lang:
                print(f'--owner-lang\t{lang.group(1)}\n--dashboard-lang\t{lang.group(2)}')
        elif k.startswith('Language of the repository'):
            print(f'--repo-lang\t{v}')
        elif k in keys:
            print(f'{keys[k]}\t{v}')
PY
)
}

given() { [[ "$GIVEN" == *" $1 "* ]]; }
# The profile by the model that does most of the work, from the table of
# the template in DIR; guided when no model is named. Says the agent the
# table gives for it.
choose_profile() {  # choose_profile DIR
    given --profile && return 0
    local model=$MODEL fit profile agent guide
    if [ -z "$model" ] && tty; then
        read -r -p 'Which model will do most of the work (opus, sonnet, a model of another provider, a local one)? Empty if you are not sure: ' model
    fi
    fit=$(python3 - "$1/docs/profiles.tsv" "$model" <<'PY'
import re, sys
path, model = sys.argv[1], sys.argv[2].strip().lower()
try:
    lines = open(path, encoding='utf-8').read().splitlines()
except OSError:          # a template before 1.1.0 has no table
    lines = []
for line in lines:
    cells = line.split('\t')
    if not model or line.startswith('#') or len(cells) < 4 or cells[0] == 'match':
        continue
    if re.search(cells[0], model):
        print('\t'.join(cells[1:4]))
        break
PY
)
    if [ -z "$fit" ]; then
        profile=guided; say 'Profile: guided, the default when no model is named (docs/kit.md, "Profiles").'
    else
        IFS=$'\t' read -r profile agent guide <<<"$fit"
        say "Profile: $profile, for $model (docs/profiles.tsv). The agent for this case: $agent$([ "$guide" = - ] || printf ' (%s)' "$guide")."
    fi
    INIT_ARGS+=(--profile "$profile"); GIVEN="$GIVEN--profile "
}
init() {  # init DIR: runs its init-project.sh with the values gathered (an empty array is unbound in bash 3.2)
    choose_profile "$1"
    [ "$NO_GIT" = 0 ] || INIT_ARGS+=(--copy)   # no links in a folder that may be a network mount
    # The leader is a person: the login gh is signed in as, not the owner of
    # the repository, which may be an organisation.
    if [ "$GITHUB" = 1 ] && ! given --leader; then INIT_ARGS+=(--leader "$(gh api user --jq .login)"); GIVEN="$GIVEN--leader "; fi
    # The kit's commit, the base of the project's first update; none when the template has changes not committed.
    local commit=
    [ -n "$(git -C "$KIT" status --porcelain -- project-template 2>/dev/null)" ] \
        || commit=$(git -C "$KIT" rev-parse HEAD 2>/dev/null) || commit=
    (cd "$1" && KIT_INSTALLER=1 KIT_COMMIT=$commit ./init-project.sh ${INIT_ARGS[@]+"${INIT_ARGS[@]}"}) || return 1
    team_step "$1"
}
team_step() {  # team_step DIR: the members given with --member, and a warning where nothing holds the merge
    local m size
    for m in ${MEMBERS[@]+"${MEMBERS[@]}"}; do (cd "$1" && python3 scripts/team.py add "$m") || return 1; done
    size=$(cd "$1" && python3 scripts/team.py size) || return 1
    [ "$size" -ge 2 ] || return 0
    [ "$GITHUB" = 0 ] || return 0
    say ''
    say "WARNING: the team has $size members, and nothing here stops a merge into main without"
    say '  the approval of another person: the kit protects main with install.sh github, gitlab or gitea.'
    say '  On another service, protect main there by hand, as docs/kit.md says.'
    say ''
}
gh_account() { if [ -n "$GH_OWNER" ]; then echo "$GH_OWNER"; else gh api user --jq .login; fi; }
push() {  # push DIR BRANCH: through gh's credentials, without changing your git settings
    git -C "$1" -c credential.helper= -c 'credential.helper=!gh auth git-credential' push -u origin "$2"
}
user_step() {
    # The original Project Kit's rules count: both kits write them once.
    local marker='(project-kit-co-op|agent-project-kit): working rules, begin'
    case "$USER_STEP" in
        no) return ;;
        ask) if grep -qsE "$marker" "$HOME/.claude/CLAUDE.md" "${CODEX_HOME:-$HOME/.codex}/AGENTS.md"; then return; fi
             confirm 'Also install the rules and skills of the kit for your user (all your projects)?' n || return 0 ;;
    esac
    step 'The rules and skills for your user'
    "$KIT/user-level/install-user.sh"
}
# The cross review (docs/kit.md of the project, "The cross review") needs the
# CLIs of two providers signed in where the agent runs: the maker's computer.
# How to prepare it: INSTALL.md, "Preparing for the cross review".
on_computer() { [ "${CLAUDE_CODE_REMOTE:-}" != true ] && [ -z "${CLAUDE_CODE_IS_COWORK:-}" ]; }
# What points the CLIs to another provider or to a key billed by use; the
# cross review leaves them out (scripts/review.py), and so does the check.
OTHER_PROVIDER=(ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN ANTHROPIC_BASE_URL ANTHROPIC_MODEL CLAUDE_CODE_USE_BEDROCK
    CLAUDE_CODE_USE_VERTEX CLAUDE_CODE_USE_FOUNDRY OPENAI_API_KEY OPENAI_BASE_URL CODEX_API_KEY)
plan_env() { local a=() v; for v in "${OTHER_PROVIDER[@]}"; do a+=(-u "$v"); done; env "${a[@]}" "$@"; }
claude_ready() {  # signed in with an account, not only an API key in the shell
    command -v claude >/dev/null && plan_env claude auth status 2>/dev/null | grep -q '"loggedIn": *true'
}
codex_ready() {   # signed in with ChatGPT, not with an API key
    command -v codex >/dev/null && plan_env codex login status 2>&1 | grep -qi chatgpt
}
both_clis() { claude_ready && codex_ready; }
# Where the models come from when the shell points Claude Code to another
# provider or to a model on this computer (OTHER-MODELS.md); nothing for Claude's own.
models_note() {
    local url=${ANTHROPIC_BASE_URL:-} host
    host=$(sed -nE 's#^[a-zA-Z]+://([^/:@]+@)?(\[[^]]*\]|[^/:]+).*#\2#p' <<<"$url" | tr 'A-Z' 'a-z')
    case "$host" in
        ''|anthropic.com|*.anthropic.com) ;;
        localhost|127.*|'[::1]'|0.0.0.0|host.docker.internal)
            echo "a model on this computer ($host), through ANTHROPIC_BASE_URL (OTHER-MODELS.md)" ;;
        *) echo "$host, through ANTHROPIC_BASE_URL: billed by that provider, not your Claude plan (OTHER-MODELS.md)" ;;
    esac
}
cross_note() {
    local missing=
    if ! on_computer; then echo 'not here: it needs the CLIs of two providers on your own computer'; return; fi
    if ! command -v claude >/dev/null; then missing="$missing, claude not installed"
    elif ! claude_ready; then missing="$missing, claude not signed in (claude auth login)"; fi
    if ! command -v codex >/dev/null; then missing="$missing, codex not installed"
    elif ! codex_ready; then missing="$missing, codex not signed in with ChatGPT (codex login)"; fi
    if [ -z "$missing" ]; then echo 'ready: claude and codex are signed in here; off unless turned on (--cross-review on)'
    else echo "not ready:${missing#,} (INSTALL.md, \"Preparing for the cross review\")"; fi
}
cross_step() {  # cross_step DIR: writes the choice in DIR/docs/review.toml
    local file=$1/docs/review.toml value=$CROSS
    if [ "$value" = ask ]; then
        on_computer && both_clis && tty || return 0
        ! grep -qs '^cross_review = true' "$file" || return 0
        confirm 'Turn on the cross review? Before each pull request, the other provider (Codex or Claude Code, signed in here with your plan) also reviews the change.' n \
            || return 0
        value=on
    fi
    # A link in the repository may lead elsewhere: the kit writes only inside it.
    if ! python3 -c 'import os, sys; sys.exit(not os.path.realpath(sys.argv[1]).startswith(os.path.realpath(sys.argv[2]) + os.sep))' \
            "$file" "$1"; then
        say 'Cross review: not written, docs/review.toml leads outside the project.'
        return 0
    fi
    [ -f "$file" ] || cp "$TEMPLATE/docs/review.toml" "$file"
    python3 - "$file" "$([ "$value" = on ] && echo true || echo false)" <<'PY'
import re, sys
path, value = sys.argv[1], sys.argv[2]
text = open(path, encoding='utf-8').read()
text, n = re.subn(r'^cross_review\s*=.*$', f'cross_review = {value}', text, flags=re.M)
open(path, 'w', encoding='utf-8').write(text if n else text.rstrip('\n') + f'\ncross_review = {value}\n')
PY
    say "Cross review: $value (docs/review.toml)."
    if [ "$value" = on ] && ! { on_computer && both_clis; }; then
        say "Note: the cross review is $(cross_note); until it is ready, it is skipped with a notice."
    fi
}
github_step() {  # github_step DIR REPO
    step "GitHub: the automatic review of $2"
    local args=(--repo "$2")
    [ "$RULES" = 1 ] || args+=(--no-rules)
    "$TEMPLATE/scripts/setup-github.sh" --dir "$1" "${args[@]}"
}
origin_repo() {  # the owner/name of the GitHub remote origin of DIR, or nothing
    git -C "$1" config --get remote.origin.url 2>/dev/null \
        | sed -nE 's#^(https?://|git@|ssh://git@)github\.com[:/]([^/]+/[^/]+)$#\2#p' | sed 's/\.git$//' || true
}

empty_folder() {  # empty_folder DIR: nothing in it but what an agent or the system leaves in a new folder
    local dir=$1
    [ -z "$(ls -A "$dir" | grep -vxE '\.git|\.claude|\.DS_Store' || true)" ] || return 1
    # A git repository without commits, and Claude Code's own settings of the folder.
    if [ -e "$dir/.git" ] && git -C "$dir" rev-parse -q --verify HEAD >/dev/null; then return 1; fi
    if [ -d "$dir/.claude" ] && [ -n "$(ls -A "$dir/.claude" | grep -vx settings.local.json || true)" ]; then return 1; fi
    return 0
}

# A project of the original Project Kit: its docs/kit.md names another
# template. The Co-op kit does not go over it; the migration takes it over.
original_project() { [ -f "$1/docs/kit.md" ] && ! grep -q '^| Template | .*brahm/project-kit-co-op' "$1/docs/kit.md"; }
refuse_original() {
    ! original_project "$1" || die "$1 has the original Project Kit (docs/kit.md names its template): the Co-op kit does not go over it. Keep it on the original (agent-kit), or wait for coop-kit migrate, which takes a project of the original over in a later version."
}

cmd_new() {
    [ -n "$TARGET" ] || die 'name the folder of the new project: install.sh new my-project'
    need_tools
    local dir name repo=
    if [ -d "$TARGET" ]; then           # "." when an agent runs it in the folder it was opened in
        dir=$(cd "$TARGET" && pwd)
    else
        dir=$(mkdir -p "$(dirname "$TARGET")" && cd "$(dirname "$TARGET")" && pwd)/$(basename "$TARGET")
    fi
    name=$(basename "$dir")
    [ "$GITHUB" = 0 ] || [[ "$name" =~ ^[A-Za-z0-9._-]+$ ]] \
        || die "\"$name\" cannot be the name of a GitHub repository: use letters, digits, dots, hyphens or underscores"
    refuse_original "$dir"
    if [ -d "$dir" ] && [ ! -f "$dir/docs/kit.md" ] && ! empty_folder "$dir"; then
        die "$dir already has files; to add the kit to them: install.sh existing $TARGET"
    fi
    if [ "$GITHUB" = 1 ]; then
        need_gh
        repo=$(gh_account)/$name
    fi

    if [ ! -f "$dir/docs/kit.md" ]; then
        step "The project $name, from the template (kit $KIT_VERSION)"
        mkdir -p "$dir"
        cp -R "$TEMPLATE/." "$dir/"
        if [ "$NO_GIT" = 0 ]; then
            git -C "$dir" init -q -b main
            git -C "$dir" symbolic-ref HEAD refs/heads/main   # a folder that was already an empty repository
        fi
    fi
    if [ -f "$dir/init-project.sh" ]; then
        use_defaults
        given --name || INIT_ARGS+=(--name "$name")
        [ -z "$repo" ] || INIT_ARGS+=(--repo "$repo")
        init "$dir"
    elif [ ${#MEMBERS[@]} -gt 0 ]; then
        team_step "$dir" || die 'a member was not added (docs/team.toml)'   # a run again after a failed one
    fi
    cross_step "$dir"
    if [ "$NO_GIT" = 0 ] && ! git -C "$dir" rev-parse -q --verify HEAD >/dev/null; then
        git -C "$dir" add -A
        git -C "$dir" commit -q -m "Start from Project Kit Co-op $KIT_VERSION" \
            || die 'git could not commit: set your name and e-mail (git config --global user.name / user.email)'
        say "First commit made in $dir."
    fi

    if [ "$GITHUB" = 1 ]; then
        step "GitHub: the repository $repo"
        if gh repo view "$repo" >/dev/null 2>&1; then
            say "$repo already exists: using it."
        else
            gh repo create "$repo" "$([ "$PUBLIC" = 1 ] && echo --public || echo --private)" >/dev/null
            say "Created $repo ($([ "$PUBLIC" = 1 ] && echo public || echo private))."
        fi
        if [ -z "$(origin_repo "$dir")" ]; then
            local url="https://github.com/$repo.git"
            [ "$(gh config get git_protocol -h github.com 2>/dev/null)" != ssh ] || url="git@github.com:$repo.git"
            git -C "$dir" remote add origin "$url"
        fi
        push "$dir" main || die "the push to $repo failed (see above); fix it and run the same command again"
        say "Pushed main to $repo."
        github_step "$dir" "$repo"
    fi
    user_step
    if [ "$NO_GIT" = 1 ]; then files_note "$dir"; return; fi
    cat <<MSG

The project is ready in $dir.
Next: open your coding agent there (cd "$dir", then claude, codex, ...)
and say, in your own words, what you want to build. It plans the project
by itself and reports what it assumed.
MSG
}

cmd_existing() {
    local dir=${TARGET:-.}
    [ -d "$dir" ] || die "$dir is not a folder"
    dir=$(cd "$dir" && pwd)
    need_tools
    local repo=
    if [ "$NO_GIT" = 0 ]; then
        git -C "$dir" rev-parse --show-toplevel >/dev/null 2>&1 \
            || die "$dir is not a git repository; run git init there first, or add --no-git to keep it without one"
        [ "$(git -C "$dir" rev-parse --show-toplevel)" = "$dir" ] || die "run it at the root of the repository: $(git -C "$dir" rev-parse --show-toplevel)"
        repo=$(origin_repo "$dir")
    fi
    [ "$MIGRATE" = 1 ] || refuse_original "$dir"
    if [ "$GITHUB" = 1 ]; then
        if [ -z "$repo" ]; then
            say 'No GitHub remote "origin" here: the GitHub part is skipped (run install.sh github later).'
            GITHUB=0
        else
            need_gh
        fi
    fi

    if [ -f "$dir/docs/kit.md" ] && [ "$MIGRATE" = 0 ]; then
        [ ${#MEMBERS[@]} -eq 0 ] || die "the kit is already in $dir: add a member with coop-kit member add LOGIN"
        say "The kit is already in $dir (docs/kit.md). To take a newer version: install.sh update $dir"
    else
        # A branch of its own, so that the kit arrives by pull request.
        if [ "$NO_GIT" = 1 ] || [ "$MIGRATE" = 1 ]; then
            :
        elif [ -z "$(git -C "$dir" status --porcelain)" ] && git -C "$dir" rev-parse -q --verify HEAD >/dev/null; then
            if git -C "$dir" rev-parse -q --verify refs/heads/coop-kit >/dev/null; then
                git -C "$dir" switch -q coop-kit
            else
                git -C "$dir" switch -q -c coop-kit
            fi
            say 'On the branch coop-kit.'
        else
            say 'The working tree has changes (or no commit yet): the kit is added on the current branch.'
        fi

        step "The kit $KIT_VERSION, filled in a copy of the template"
        local work; work=$(mktemp -d)
        cp -R "$TEMPLATE/." "$work/"
        use_defaults
        given --name || INIT_ARGS+=(--name "$(basename "$dir")")
        [ -z "$repo" ] || INIT_ARGS+=(--repo "$repo")
        init "$work" || { rm -rf "$work"; die 'init-project.sh failed'; }

        if [ "$MIGRATE" = 1 ]; then step "Into $dir, the kit's files in place of the original's"
        else step "Into $dir, without overwriting anything"; fi
        MIGRATE=$MIGRATE python3 - "$work" "$dir" <<'PY'
import json, os, pathlib, re, shutil, sys

src, dst = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
added, merged, renamed, kept, replaced = [], [], [], [], []
# A migration from the original Project Kit (S-078) replaces the files that come from the kit
# (docs/kit.md, "The files that come from the kit"); the project's own pages and records stay.
KIT_FILE = re.compile(r'(AGENTS|CLAUDE|CONTRIBUTING)\.md|\.(claude|pi|opencode|opencodereview|codex|gemini|cursor)/.*|\.agents/hooks\.json'
                      r'|scripts/.*|\.github/(workflows|hooks)/.*|docs/(README|engineering|writing-style|kit)\.md'
                      r'|docs/[^/]+/README\.md')
migrate = os.environ.get('MIGRATE') == '1'
BEGIN, END = '<!-- project-kit-co-op: {}, begin -->', '<!-- project-kit-co-op: {}, end -->'


def block(path, name, body):
    """Puts BODY between marker lines at the end of PATH, or in place of an earlier copy."""
    text = path.read_text(encoding='utf-8')
    begin, end = BEGIN.format(name), END.format(name)
    new = f'{begin}\n{body.rstrip()}\n{end}\n'
    if begin in text and end in text:
        head, rest = text.split(begin, 1)
        text = head + new + rest.split(end, 1)[1].lstrip('\n')
    else:
        text = text.rstrip() + '\n\n' + new if text.strip() else new
    path.write_text(text, encoding='utf-8')


def lines(path, new_lines, comment):
    """Adds the lines that PATH lacks, under COMMENT."""
    text = path.read_text(encoding='utf-8')
    have = {l.strip() for l in text.splitlines()}
    missing = [l for l in new_lines if l.strip() and not l.startswith('#') and l.strip() not in have]
    if missing:
        path.write_text(text.rstrip('\n') + f'\n\n{comment}\n' + '\n'.join(missing) + '\n', encoding='utf-8')
    return bool(missing)


def settings(path, kit):
    """Merges the permissions and hooks of the kit's .claude/settings.json into the project's."""
    mine = json.loads(path.read_text(encoding='utf-8') or '{}')
    allow = mine.setdefault('permissions', {}).setdefault('allow', [])
    allow += [p for p in kit['permissions']['allow'] if p not in allow]
    for event, entries in kit.get('hooks', {}).items():
        have = mine.setdefault('hooks', {}).setdefault(event, [])
        commands = {h.get('command') for e in have for h in e.get('hooks', [])}
        have += [e for e in entries if not any(h['command'] in commands for h in e['hooks'])]
    path.write_text(json.dumps(mine, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')


def copy(s, d):
    d.parent.mkdir(parents=True, exist_ok=True)
    if s.is_symlink():
        os.symlink(os.readlink(s), d)
    elif s.is_dir():
        shutil.copytree(s, d, symlinks=True)
    else:
        shutil.copy2(s, d)


def same(a, b):
    return a.is_file() and b.is_file() and not a.is_symlink() and not b.is_symlink() \
        and a.read_bytes() == b.read_bytes()


def walk(s_dir):
    """The kit's files, with a skill folder or a linked folder taken whole."""
    for s in sorted(s_dir.iterdir()):
        if s.name == '__pycache__':     # left by init-project.sh's run of the scripts
            continue
        rel = s.relative_to(src)
        if s.is_symlink() or rel.parent.as_posix() == '.claude/skills':
            yield s
        elif s.is_dir():
            yield from walk(s)
        else:
            yield s


root = os.path.realpath(dst)


def outside(p):
    """Whether writing P would land outside the project: a link on its way leads elsewhere."""
    real = os.path.realpath(p)
    return real != root and not real.startswith(root + os.sep)


for s in walk(src):
    rel = s.relative_to(src)
    d = dst / rel
    name = rel.as_posix()
    # A repository can hold links to anywhere (.claude -> ~/.claude): the kit writes only inside it.
    if outside(d) or (name.startswith('.github/workflows/') and outside(d.with_name('kit-' + d.name))):
        kept.append(name + ' (a link leads outside the project: left alone)')
        continue
    if not os.path.lexists(d):
        copy(s, d)
        added.append(name)
    elif same(s, d):
        pass
    elif migrate and KIT_FILE.fullmatch(name) and not os.path.islink(d) and not s.is_dir():
        os.remove(d)
        copy(s, d)
        replaced.append(name)
    elif name == 'AGENTS.md':
        block(d, 'project rules', s.read_text(encoding='utf-8'))
        merged.append(name + ' (the rules of the kit added at its end)')
    elif name == 'CLAUDE.md':
        if '@AGENTS.md' not in d.read_text(encoding='utf-8'):
            block(d, 'pointer', s.read_text(encoding='utf-8').replace('# Claude\n', '', 1))
            merged.append(name + ' (now imports AGENTS.md)')
    elif name == '.claude/settings.json':
        try:
            settings(d, json.loads(s.read_text(encoding='utf-8')))
            merged.append(name + ' (permissions and hooks added)')
        except (ValueError, AttributeError):
            kept.append(name + ' (not plain JSON: add the hooks of the kit by hand)')
    elif name in ('.gitignore', '.gitattributes', '.github/CODEOWNERS'):
        if lines(d, s.read_text(encoding='utf-8').splitlines(), '# Added by Project Kit Co-op'):
            merged.append(name + ' (lines added)')
    elif name.startswith('.github/workflows/'):
        alt = d.with_name('kit-' + d.name)
        if not os.path.lexists(alt):
            copy(s, alt)
            renamed.append(f'{name} -> {alt.relative_to(dst).as_posix()} (yours has the same name)')
        elif not same(s, alt):
            kept.append(alt.relative_to(dst).as_posix())
    else:
        kept.append(name)

report = [('Added', added), ('Replaced (the original kit\'s; what was fitted in it is in git: git diff main -- FILE)', replaced),
          ('Merged', merged), ('Added under another name', renamed),
          ('Kept yours (the kit has its own version: the agent merges them when it adopts the kit)', kept)]
for title, items in report:
    if items:
        print(f'{title}:')
        print(''.join(f'  {i}\n' for i in items), end='')
PY
        rm -rf "$work"
    fi
    cross_step "$dir"

    if [ "$GITHUB" = 1 ]; then
        if [ "$RULES" = 1 ] && ! confirm 'Protect main on GitHub? From then on, main changes only through pull requests whose checks pass.' y; then
            RULES=0
        fi
        github_step "$dir" "$repo"
    fi
    user_step
    if [ "$NO_GIT" = 1 ]; then files_note "$dir"; return; fi
    if [ "$MIGRATE" = 1 ]; then
        step 'The records, in the formats of the Co-op kit'
        (cd "$dir" && python3 scripts/records.py migrate) || die 'records.py migrate stopped: fix what it names, then run it again'
        cat <<MSG

The project in $dir now has the Co-op kit $KIT_VERSION on the branch kit/migrate,
not yet committed: see git status. Next: open your coding agent there and say
"finish the migration to the Co-op kit" (or "termine a migração para o kit Co-op").
It brings back what the original kit had fitted to the project from the files
listed as replaced (git diff main -- FILE), makes the checks pass, and opens one
pull request with the migration alone.
MSG
        return
    fi
    cat <<MSG

The kit is in $dir, not yet committed: see git status.
Next: open your coding agent there and say "adopt the kit in this project"
(or "adote o kit neste projeto"). It reads the code, writes the goals,
the plan and the decisions from what exists, merges the files listed
above as kept, makes the checks pass, and opens a pull request.
MSG
}

cmd_migrate() {  # S-078: a project of the original Project Kit, on a branch of its own
    local dir=${TARGET:-.}
    [ -d "$dir" ] || die "$dir is not a folder"
    dir=$(cd "$dir" && pwd)
    [ "$NO_GIT" = 0 ] || die 'migrate needs git: the migration comes as a branch, and the history stays'
    [ "$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" = "$dir" ] || die "$dir is not the root of a git repository"
    original_project "$dir" || die "$dir has no project of the original Project Kit (its docs/kit.md would name another template)"
    [ -z "$(git -C "$dir" status --porcelain)" ] || die "$dir has changes not committed: commit or stash them first"
    git -C "$dir" switch -q -c kit/migrate 2>/dev/null || die "the branch kit/migrate already exists in $dir: finish it, or delete it"
    say 'On the branch kit/migrate.'
    # The name and the summary the original's rules give, unless given here.
    local first
    first=$(sed -n 's/^You are working on \(.*\)$/\1/p' "$dir/AGENTS.md" 2>/dev/null | head -n 1)
    if [ -n "$first" ] && ! given --name; then INIT_ARGS+=(--name "${first%%,*}"); fi
    MIGRATE=1 GITHUB=0
    cmd_existing
}

cmd_update() {
    [ ${#MEMBERS[@]} -eq 0 ] || die 'update does not change the team: coop-kit member add LOGIN does'
    need_tools
    # COOP_KIT_NO_PULL=1 keeps the copy as it is (the tests).
    if [ -z "${COOP_KIT_NO_PULL:-}" ] && git -C "$KIT" rev-parse -q --verify HEAD >/dev/null 2>&1; then
        step 'The kit'
        if git -C "$KIT" pull -q --ff-only; then
            KIT_VERSION=$(sed -nE 's/^\| Kit version \| ([^ ]+) \|$/\1/p' "$TEMPLATE/docs/kit.md")
            say "The kit in $KIT is at version $KIT_VERSION."
        else
            say "Could not update $KIT with git pull; it stays at $KIT_VERSION."
        fi
    fi
    if grep -qs 'project-kit-co-op: working rules, begin' "$HOME/.claude/CLAUDE.md" \
        "${CODEX_HOME:-$HOME/.codex}/AGENTS.md" "$HOME/.pi/agent/AGENTS.md" "$HOME/.config/opencode/AGENTS.md"; then
        step 'The rules and skills for your user'
        "$KIT/user-level/install-user.sh" --replace-skills
    fi
    local dir=${TARGET:-.}
    refuse_original "$dir"
    if [ -f "$dir/docs/kit.md" ]; then
        local have
        have=$(sed -nE 's/^\| Kit version \| ([^ ]+) \|$/\1/p' "$dir/docs/kit.md")
        step "The project in $(cd "$dir" && pwd)"
        [ "$CROSS" = ask ] || cross_step "$dir"
        if [ "$have" = "$KIT_VERSION" ]; then
            say "It has the kit $have, the newest."
        else
            say "It has the kit $have; the newest is $KIT_VERSION. Taking it is the team's choice: the project"
            say 'works as it is, and grows from here as the team shapes it.'
            say 'To take it, open your coding agent there and say "update the kit" (or "atualize o kit"): it reads'
            say 'what changed in HISTORY.md and brings it in without losing what was fitted to the project'
            say '(the update-from-template skill).'
        fi
    elif [ -n "$TARGET" ]; then
        die "$TARGET has no docs/kit.md: it is not a project of the kit (install.sh existing $TARGET)"
    fi
}

cmd_member() {  # the team of the project, in its files, for a pull request
    local dir=${TARGET:-.} before after repo
    [ -f "$dir/docs/team.toml" ] || die "$dir has no docs/team.toml: it is not a project of the Co-op kit"
    dir=$(cd "$dir" && pwd)
    before=$(cd "$dir" && python3 scripts/team.py size) || die 'docs/team.toml does not pass: python3 scripts/team.py check'
    (cd "$dir" && python3 scripts/team.py "$MEMBER_ACTION" "$MEMBER_LOGIN") || exit 1
    after=$(cd "$dir" && python3 scripts/team.py size)
    # The second member: the team chooses whose account pays the automatic review (S-034, D-031).
    if [ "$before" -lt 2 ] && [ "$after" -ge 2 ]; then
        local payer; payer=$(cd "$dir" && python3 scripts/team.py payer)
        say ''
        say "The automatic review runs on $payer's account. With a team, you choose whose account pays it,"
        say '  and the change needs the agreement of all (the class review_account).'
        if tty; then
            local who; read -r -p "Whose account pays it? [$payer] " who || who=
            [ -z "$who" ] || [ "$who" = "$payer" ] || (cd "$dir" && python3 scripts/team.py payer "$who") || exit 1
        fi
    fi
    say ''
    say 'Commit docs/team.toml and .github/CODEOWNERS on a branch, and open a pull request: the change'
    say '  holds once it is merged. Whoever pays the review then saves its secret: coop-kit github.'
    # The rules of main change only after the merge: GitHub reads CODEOWNERS from main, and saved
    # before it, the team's rules would wait on an approval nobody can give yet (S3 audit, D-049).
    if [ "$before" -lt 2 ] && [ "$after" -ge 2 ]; then
        say 'Once the pull request is merged, run coop-kit github: main then needs the approval of another'
        say '  person, and code owners with a second owner (D-049).'
    elif [ "$before" -ge 2 ] && [ "$after" -lt 2 ]; then
        say 'The team is one person again: once the pull request is merged, run coop-kit github, which gives'
        say '  main the protection of one member.'
    fi
}

# A collaborator and a machine, ready for a team project they cloned (S-029):
# the tools, who they are in docs/team.toml, the merge driver of the records,
# and the rules for their user. It changes no file of the project.
cmd_join() {
    local dir=${TARGET:-.} me status
    [ -f "$dir/docs/team.toml" ] || die "$dir has no docs/team.toml: clone the team's project and run this in it"
    dir=$(cd "$dir" && pwd)
    refuse_original "$dir"
    git -C "$dir" rev-parse --show-toplevel >/dev/null 2>&1 || die "$dir is not a clone: a team works through git"
    need_tools
    status=$(git -C "$dir" status --porcelain)
    step "Joining the team of $dir"
    command -v gh >/dev/null || say 'Note: without the GitHub CLI (gh), set COOP_KIT_MEMBER to your login in your shell.'
    me=$(cd "$dir" && python3 scripts/team.py who) \
        || die "you are not a member of docs/team.toml yet: ask the leader to run coop-kit member add YOUR_LOGIN, and merge it"
    say "You are $me in docs/team.toml."
    (cd "$dir" && python3 scripts/records.py install) || die 'the merge driver of the records was not installed'
    say 'The merge driver of the records is installed in this clone: two branches that add rows join by themselves.'
    user_step
    if [ "$(cd "$dir" && python3 scripts/team.py payer)" = "$me" ]; then
        say ''
        say 'Your account pays the automatic review: save its secret with coop-kit github (your token never'
        say '  passes through a conversation).'
    fi
    [ "$(git -C "$dir" status --porcelain)" = "$status" ] || die 'joining changed a file of the project, which it must not'
    say ''
    say "Ready. Open your coding agent in $dir: the session starts with the state of the project and your queue."
}

cmd_github() {
    local dir=${TARGET:-.} repo
    dir=$(cd "$dir" && pwd)
    refuse_original "$dir"
    need_gh
    repo=$(origin_repo "$dir")
    [ -n "$repo" ] || die "$dir has no GitHub remote origin"
    github_step "$dir" "$repo"
}

cmd_gitlab() {
    local dir=${TARGET:-.}
    dir=$(cd "$dir" && pwd)
    refuse_original "$dir"
    step 'GitLab: the CI, the automatic review and the protection of main'
    "$TEMPLATE/scripts/setup-gitlab.sh" --dir "$dir"
}

cmd_gitea() {
    local dir=${TARGET:-.}
    dir=$(cd "$dir" && pwd)
    refuse_original "$dir"
    step 'Gitea: the automatic review and the protection of main'
    "$TEMPLATE/scripts/setup-gitea.sh" --dir "$dir"
}

# Without git the files are the project. A Claude Project's cloud threads
# read the CLAUDE.md of a repository, not of its files, so they learn of the
# kit from the Project instructions.
files_note() {  # files_note DIR
    cat <<MSG

The kit is in $1, without git: no branch, no pull request, no GitHub part.
MSG
    if [ "$1" = "$PROJECT_FILES" ]; then
        cat <<MSG
Add this line to the Project instructions (Project settings > Memory), so
that every thread follows the kit:

  This project follows Project Kit Co-op. Its files are in $1: before any
  task, read $1/AGENTS.md and run python3 scripts/status.py there.

MSG
    fi
    say 'Next: tell your agent what you want to build (or "adopt the kit in this project").'
}

# What can be found out without asking: the agent, where it runs, the
# folder, git, the remote and the GitHub sign-in. Sets the variables below
# and PLAN, the options auto adds, and ASK, what only the maker can say.
PROJECT_FILES=${COOP_KIT_PROJECT_FILES:-/mnt/project-files}
AGENT= WHERE= DIR= STATE= GIT= REMOTE= HOST= GH= CROSS_NOTE= MODELS_NOTE= PLAN=() ASK=() NOTES=()
detect() {
    if [ -n "${CLAUDECODE:-}${CLAUDE_CODE_SESSION_ID:-}" ]; then
        if [ -n "${CLAUDE_CODE_IS_COWORK:-}" ]; then AGENT='Claude Cowork'
        elif [ "${CLAUDE_CODE_REMOTE:-}" = true ] && [ -d "$PROJECT_FILES" ]; then AGENT='Claude, a thread of a Claude Project in the cloud'
        elif [ "${CLAUDE_CODE_REMOTE:-}" = true ]; then AGENT='Claude Code, a cloud session'
        elif [ "${CLAUDE_CODE_ENTRYPOINT:-}" = claude-desktop ]; then AGENT='Claude desktop, the Code tab'
        else AGENT='Claude Code'; fi
    elif [ -n "${CODEX_THREAD_ID:-}${CODEX_SHELL:-}${CODEX_CI:-}" ]; then AGENT=Codex
    elif [ -n "${ANTIGRAVITY_AGENT:-}" ]; then AGENT=Antigravity
    elif [ "${GEMINI_CLI:-}" = 1 ]; then AGENT='Gemini CLI'
    elif [ -n "${CURSOR_AGENT:-}${CURSOR_TRACE_ID:-}" ]; then AGENT=Cursor
    elif [ -n "${COPILOT_CLI:-}${COPILOT_AGENT_SESSION_ID:-}" ]; then AGENT='GitHub Copilot'
    elif [ "${PI_CODING_AGENT:-}" = true ]; then AGENT=Pi
    elif [ -n "${OPENCODE:-}" ]; then AGENT=OpenCode
    elif [ -n "${AI_AGENT:-}" ]; then AGENT=$AI_AGENT
    elif tty; then AGENT='you, at a terminal'
    else AGENT='an agent the kit does not name (it works the same)'; fi

    if [ "${CLAUDE_CODE_REMOTE:-}" = true ]; then WHERE=cloud
    elif [ -n "${CLAUDE_CODE_IS_COWORK:-}" ]; then WHERE=cowork
    else WHERE=computer; fi

    # The folder: the one given, else the repository the agent is in, else,
    # in the cloud, the one repository cloned there or the Project's files.
    if [ -n "$TARGET" ]; then DIR=$TARGET
    elif top=$(git rev-parse --show-toplevel 2>/dev/null); then DIR=$top
    elif [ "$WHERE" = cloud ]; then
        local repos=() d
        for d in */.git; do [ -e "$d" ] && repos+=("${d%/.git}"); done
        if [ ${#repos[@]} = 1 ]; then DIR=${repos[0]}
        elif [ ${#repos[@]} -gt 1 ]; then DIR=.; ASK+=("which repository of this session gets the kit: ${repos[*]} (give it as the folder)")
        elif [ -d "$PROJECT_FILES" ]; then DIR=$PROJECT_FILES
        else DIR=.; fi
    else DIR=.; fi
    [ -d "$DIR" ] || { STATE=new-folder; DIR=$(cd "$(dirname "$DIR")" 2>/dev/null && pwd)/$(basename "$DIR"); }
    [ "$STATE" = new-folder ] || DIR=$(cd "$DIR" && pwd)

    if [ "$STATE" = new-folder ]; then :
    elif original_project "$DIR"; then STATE=original
    elif [ -f "$DIR/docs/kit.md" ]; then STATE=kit
    elif empty_folder "$DIR" 2>/dev/null; then STATE=empty
    else STATE=files; fi

    if [ "$STATE" != new-folder ] && git -C "$DIR" rev-parse --show-toplevel >/dev/null 2>&1; then
        GIT=repository
        local url; url=$(git -C "$DIR" config --get remote.origin.url 2>/dev/null || true)
        REMOTE=$(origin_repo "$DIR")
        if [ -n "$REMOTE" ]; then HOST=github
        elif [ -n "$url" ]; then HOST=$(sed -nE 's#^([a-z+]+://)?([^@/]*@)?([^/:]+).*#\3#p' <<<"$url"); fi
    else GIT=none; fi
    if ! command -v gh >/dev/null; then GH='not installed'
    elif gh auth status >/dev/null 2>&1; then GH='signed in'
    else GH='not signed in'; fi
    CROSS_NOTE=$(cross_note)
    MODELS_NOTE=$(models_note)
    [ "$AGENT" != Pi ] || NOTES+=("Pi loads the kit's skills and extension once you trust the project when it asks")

    # The plan.
    case "$STATE" in
        kit) PLAN=(update); return ;;
        original) PLAN=(none)
                  NOTES+=("the original Project Kit is here: the Co-op kit does not go over it; coop-kit migrate takes it over")
                  return ;;
        empty|new-folder) PLAN=(new) ;;
        files) PLAN=(existing) ;;
    esac
    if [ "$GIT" = none ]; then
        if [ "$WHERE" = computer ] && command -v git >/dev/null; then
            [ "$STATE" != files ] || NOTES+=("this folder has no git repository: git init first (or say --no-git to keep it without one)")
        else
            PLAN+=(--no-git)
            NOTES+=("no git repository here: the kit goes in as files")
        fi
    fi
    if [ "$WHERE" != computer ]; then
        PLAN+=(--no-github --no-user)
        [ "$GIT" = none ] || NOTES+=("the GitHub part needs your own terminal: later, at the root of the project, install.sh github")
    elif [ "$GIT" = repository ] && [ -n "$HOST" ] && [ "$HOST" != github ]; then
        PLAN+=(--no-github)
        case $HOST in
            gitlab.*) NOTES+=("the remote is on $HOST: later, at the root of the project, install.sh gitlab turns on its CI and the rules of main") ;;
            *) NOTES+=("the remote is on $HOST: on Gitea, add service = \"gitea\" to docs/team.toml and run install.sh gitea; elsewhere the automatic review and the rules of main are not set, and the rest of the kit works as it is") ;;
        esac
    elif [ "$GH" != 'signed in' ] && { [ "$HOST" = github ] || [ "${PLAN[0]}" = new ]; }; then
        PLAN+=(--no-github)
        NOTES+=("gh is $GH: the GitHub part is skipped (gh auth login -h github.com -s workflow, then install.sh github)")
    fi
    if [ "${PLAN[0]}" = new ] && [ "$DIR" = "$PROJECT_FILES" ] && ! given --name; then
        ASK+=("the name of the project (--name)")
    fi
    if [ "$DIR" = "$HOME" ] || [ "$DIR" = / ]; then
        ASK+=("a folder for the project: $DIR is not one (coop-kit new NAME makes one here)")
    fi
}

report() {
    local where=on\ this\ computer state='has files' n
    [ "$WHERE" != cloud ] || where='in the cloud, not on your computer'
    [ "$WHERE" != cowork ] || where='Cowork, on a folder of your computer'
    case "$STATE" in kit) state='has the kit' ;; original) state='has the original Project Kit' ;; empty) state=empty ;; new-folder) state='to be made' ;; esac
    say "Agent:        $AGENT"
    say "Where:        $where"
    say "Folder:       $DIR ($state)"
    say "Git:          $GIT${HOST:+, remote on $HOST}${REMOTE:+ ($REMOTE)}"
    say "GitHub CLI:   $GH"
    [ "$STATE" = original ] || say "Team:         $(team_note)"
    say "Cross review: $CROSS_NOTE"
    [ -z "$MODELS_NOTE" ] || say "Models:       $MODELS_NOTE"
    if [ "$STATE" = original ]; then say "Plan:         none, the original Project Kit stays"
    else say "Plan:         install.sh ${PLAN[*]} $DIR"; fi
    for n in ${NOTES[@]+"${NOTES[@]}"}; do say "Note:         $n"; done
    for n in ${ASK[@]+"${ASK[@]}"}; do say "To ask:       $n"; done
}

team_note() {  # the team of DIR, or the one the plan will write
    local out
    if [ -f "$DIR/docs/team.toml" ]; then
        # Read as data: a folder only looked at must not run its own scripts.
        out=$(python3 -I - "$DIR/docs/team.toml" 2>/dev/null <<'PY'
import sys, tomllib
with open(sys.argv[1], 'rb') as f:
    team = tomllib.load(f)
n = len(team['member'])
leader = ''.join(c for c in str(team['leader']) if c.isprintable())   # a looked-at file: no terminal codes
print(f"{n} member{'s' if n > 1 else ''}, led by {leader}")
PY
) && echo "$out" || echo 'docs/team.toml does not parse (python3 scripts/team.py check)'
    elif [ "$STATE" = kit ]; then echo 'not recorded yet: docs/team.toml comes with the update of the kit'
    elif [ ${#MEMBERS[@]} -gt 0 ]; then echo "you lead it, with ${MEMBERS[*]}"
    else echo 'you alone, as the leader (--member LOGIN adds another person)'; fi
}

cmd_detect() { detect; report; }

cmd_auto() {
    detect
    step 'What the installer found'
    report
    refuse_original "$DIR"
    if [ ${#ASK[@]} -gt 0 ]; then
        if [[ " ${ASK[*]} " == *'a folder for the project'* ]] && [ -z "$TARGET" ] && tty; then
            local name; read -r -p "$DIR is not a project. Name of a new project, made in a folder here: " name || name=
            [[ "$name" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die 'a name of letters, digits, dots, dashes or underscores is needed'
            exec bash "$KIT/install.sh" auto ${ORIG_ARGS[@]+"${ORIG_ARGS[@]}"} "$DIR/$name"
        elif [[ " ${ASK[*]} " == *'(--name)'* ]] && tty; then
            local name; read -r -p 'Name of the project: ' name || name=
            [ -n "$name" ] || die 'no name given'
            INIT_ARGS+=(--name "$name"); GIVEN="$GIVEN--name "
        else
            die "only you can say: ${ASK[*]}. Give it, and run again."
        fi
    fi
    if [ "$STATE" = files ] && [ "$GIT" = none ] && [[ " ${PLAN[*]} " != *' --no-git '* ]]; then
        if confirm "Make $DIR a git repository (git init)? Without one, the kit goes in as files only." y; then
            git -C "$DIR" init -q -b main
        else
            PLAN+=(--no-git)
        fi
    fi
    if tty; then confirm 'Go on?' y || exit 0; fi
    # The plan's options, after those given here, which win (--no-* only turn things off).
    local o; for o in "${PLAN[@]:1}"; do
        case "$o" in --no-git) NO_GIT=1; GITHUB=0 ;; --no-github) GITHUB=0 ;; --no-user) USER_STEP=no ;; esac
    done
    TARGET=$DIR
    case "${PLAN[0]}" in
        new) cmd_new ;;
        existing) cmd_existing ;;
        update) cmd_update ;;
    migrate) cmd_migrate ;;
    esac
}

case "$COMMAND" in
    new) cmd_new ;;
    existing) cmd_existing ;;
    update) cmd_update ;;
    migrate) cmd_migrate ;;
    github) cmd_github ;;
    gitlab) cmd_gitlab ;;
    gitea) cmd_gitea ;;
    member) cmd_member ;;
    join) cmd_join ;;
    auto) cmd_auto ;;
    detect) cmd_detect ;;
    *) die "unknown command: $COMMAND (install.sh --help)" ;;
esac
