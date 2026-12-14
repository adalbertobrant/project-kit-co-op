#!/usr/bin/env bash
# Fills the placeholders of this template and sets up the files each coding
# agent reads. Run it once, at the root of the new project, then delete it
# (it deletes itself and TEMPLATE.md unless --keep is given). A coding
# agent runs it by itself when it finds it here (the start-project skill),
# giving every value as an option.
#
# Usage:
#   ./init-project.sh --name "Acme" --summary "a tool that does X" \
#       --owner "Ana" [--leader ana] [--repo owner/acme] [--repo-lang English] \
#       [--owner-lang "Brazilian Portuguese"] [--dashboard-lang pt-BR] \
#       [--timezone America/Sao_Paulo] [--license MIT] \
#       [--dashboard-url URL] [--tools all|claude,codex,pi,opencode,antigravity,copilot,cursor] \
#       [--year YYYY] [--profile guided|frontier] [--copy] [--keep] [--render]
#
# Values not given are asked for at a terminal, and otherwise take their
# default: the name of the folder, the git user, the `origin` remote.
# --leader is the owner's login on the repository service, the one member
# of docs/team.toml: by default the owner of --repo, or the git user.
# --profile guided (the default) adds the steps of docs/guided.md to every
# task; frontier runs on the rules alone (docs/kit.md, "Profiles").
# --copy copies the skills for each agent instead of linking them (use it
# on Windows). --render only fills the template and the agents' files, for
# scripts/update-kit.py, which fills each version of the kit with the values
# docs/kit.toml keeps. Needs bash, sed and python3.

set -euo pipefail
cd "$(dirname "$0")"

NAME= SUMMARY= OWNER= LEADER= REPO= REPO_LANG= OWNER_LANG= DASH_LANG= TZ_= LICENSE= DASH_URL= TOOLS=all COPY=0 KEEP=0 YEAR= RENDER=0 PROFILE=guided
while [ $# -gt 0 ]; do
    case "$1" in
        --name) NAME=$2; shift 2 ;;
        --summary) SUMMARY=$2; shift 2 ;;
        --owner) OWNER=$2; shift 2 ;;
        --leader) LEADER=$2; shift 2 ;;
        --repo) REPO=$2; shift 2 ;;
        --repo-lang) REPO_LANG=$2; shift 2 ;;
        --owner-lang) OWNER_LANG=$2; shift 2 ;;
        --dashboard-lang) DASH_LANG=$2; shift 2 ;;
        --timezone) TZ_=$2; shift 2 ;;
        --license) LICENSE=$2; shift 2 ;;
        --dashboard-url) DASH_URL=$2; shift 2 ;;
        --tools) TOOLS=$2; shift 2 ;;
        --year) YEAR=$2; shift 2 ;;
        --profile) PROFILE=$2; shift 2 ;;
        --copy) COPY=1; shift ;;
        --keep) KEEP=1; shift ;;
        --render) RENDER=1; shift ;;
        -h|--help) sed -n '2,26p' "$0"; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
done

ask() {  # ask VAR "question" default
    local current=${!1}
    if [ -z "$current" ]; then
        if [ -t 0 ]; then read -r -p "$2 [$3]: " current; fi
        printf -v "$1" '%s' "${current:-$3}"
    fi
}
# Defaults taken from the place the script runs in, so that an agent or a
# person in a hurry has less to type.
DIR_NAME=$(basename "$PWD")
[ "$DIR_NAME" != project-template ] || DIR_NAME='My project'
GIT_USER=$(git config user.name 2>/dev/null || true)
GIT_REPO=$(git remote get-url origin 2>/dev/null \
    | sed -nE 's#^(https?://|git@|ssh://git@)github\.com[:/]([^/]+/[^/]+)$#\2#p' | sed 's/\.git$//' || true)

ask NAME 'Project name' "$DIR_NAME"
ask SUMMARY 'What the project is, in one line (completes "NAME is ...")' 'a new project'
ask OWNER 'Owner (who decides and approves)' "${GIT_USER:-the owner}"
ask REPO 'Its repository on GitHub, as account/name (empty if none yet)' "$GIT_REPO"
# The login the CLI of GitHub is signed in as, as the installer gives it; then the owner of the
# repository, which may be an organisation; then the git user "Ana Lima" as ana-lima.
GUESS=
[ -n "$LEADER" ] || ! command -v gh >/dev/null || GUESS=$(gh api user --jq .login 2>/dev/null </dev/null || true)
[ -n "$GUESS" ] || GUESS=${REPO%%/*}
[ -n "$GUESS" ] || GUESS=$(printf '%s' "${GIT_USER:-$OWNER}" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-*//; s/-*$//')
ask LEADER "Your user name on GitHub (or GitLab, Gitea)" "$GUESS"
ask REPO_LANG 'Language of the repository' 'English'
ask OWNER_LANG 'Language of reports and dashboard' "$REPO_LANG"
ask DASH_LANG 'Dashboard language code (en or pt-BR)' 'en'
ask TZ_ 'Time zone of the owner' 'UTC'
ask LICENSE 'Licence of the code (an SPDX id, such as MIT)' 'MIT'
ask DASH_URL 'Web address where the dashboard is published (empty for none)' ''

TODAY=$(date +%F)
YEAR=${YEAR:-$(date +%Y)}
[ -n "$DASH_URL" ] || DASH_URL='none yet (set it here when the owner creates one)'

# Check the values before any file changes: a bad one found later would
# leave the project half filled, with no placeholders left to run again on.
python3 - "$DASH_LANG" "$TZ_" "$REPO" "$LICENSE" "$LEADER" "$YEAR" "$PROFILE" \
    "$NAME" "$SUMMARY" "$OWNER" "$REPO_LANG" "$OWNER_LANG" "$DASH_URL" <<'PY'
import re, runpy, sys, zoneinfo
lang, tz, repo, licence, leader, year, profile = sys.argv[1:8]
labels = runpy.run_path('scripts/dashboard.py')['LABELS']
# A value goes into the comments of the scripts too (their SPDX header): a line break would end the
# comment and make the rest of the value code (S-038).
problems = [f'a value has a line break or another control character: {v!r}' for v in sys.argv[1:]
            if re.search(r'[\x00-\x1f\x7f]', v)]
if lang not in labels:
    problems.append(f'--dashboard-lang must be one of {", ".join(sorted(labels))}, not "{lang}"')
try:
    zoneinfo.ZoneInfo(tz)
except (zoneinfo.ZoneInfoNotFoundError, ValueError):
    problems.append(f'--timezone "{tz}" is not a time zone name such as America/Sao_Paulo or UTC')
if repo and not re.fullmatch(r'[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?/[A-Za-z0-9._-]+', repo):
    problems.append(f'--repo "{repo}" is not owner/name')
if not re.fullmatch(r'[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?', leader):
    problems.append(f'--leader "{leader}" is not a login such as ana or ana-lima')
if not re.fullmatch(r'[A-Za-z0-9.+-]+(?: (?:AND|OR|WITH) [A-Za-z0-9.+-]+)*', licence):
    problems.append(f'--license "{licence}" is not an SPDX identifier such as MIT or Apache-2.0')
if not re.fullmatch(r'\d{4}', year):
    problems.append(f'--year "{year}" is not a year such as 2026')
if profile not in ('guided', 'frontier'):
    problems.append(f'--profile must be guided or frontier, not "{profile}"')
if problems:
    sys.exit('init-project.sh changed nothing:\n  ' + '\n  '.join(problems))
PY

# Replace the placeholders in every text file of the template.
export NAME SUMMARY OWNER LEADER REPO REPO_LANG OWNER_LANG DASH_LANG TZ_ LICENSE DASH_URL TODAY YEAR
python3 - <<'PY'
import os, pathlib
subs = {'{{PROJECT_NAME}}': 'NAME', '{{PROJECT_SUMMARY}}': 'SUMMARY', '{{OWNER}}': 'OWNER', '{{LEADER}}': 'LEADER',
        '{{REPO}}': 'REPO', '{{REPO_LANGUAGE}}': 'REPO_LANG', '{{OWNER_LANGUAGE}}': 'OWNER_LANG',
        '{{DASHBOARD_LANG}}': 'DASH_LANG', '{{TIMEZONE}}': 'TZ_', '{{LICENSE}}': 'LICENSE',
        '{{DASHBOARD_URL}}': 'DASH_URL', '{{TODAY}}': 'TODAY', '{{YEAR}}': 'YEAR'}
skip = {'init-project.sh', 'TEMPLATE.md'}
for path in pathlib.Path('.').rglob('*'):
    if not path.is_file() or path.is_symlink() or '.git' in path.parts or path.name in skip:
        continue
    try:
        text = path.read_text(encoding='utf-8')
    except UnicodeDecodeError:
        continue
    new = text
    for key, var in subs.items():
        new = new.replace(key, os.environ[var])
    if new != text:
        path.write_text(new, encoding='utf-8')
PY

# Gemini CLI no longer serves the Google AI plans; Antigravity took its place.
TOOLS=${TOOLS//gemini/antigravity}

# Give each agent the shared skills and a pointer to AGENTS.md.
want() { [ "$TOOLS" = all ] || [[ ",$TOOLS," == *",$1,"* ]]; }
link_skills() {  # link_skills DIR
    mkdir -p "$(dirname "$1")"
    rm -rf "$1"
    if [ "$COPY" = 1 ]; then
        cp -R .claude/skills "$1"
    else
        local up; up=$(dirname "$1" | sed 's|[^/][^/]*|..|g')
        ln -s "$up/.claude/skills" "$1"
    fi
}
if ! want claude; then
    rm -f CLAUDE.md
fi
# Codex, Antigravity and Cursor find the skills in .agents/skills; Copilot
# finds them in .claude/skills. Each picks a skill by its description.
if want codex || want antigravity || want cursor; then link_skills .agents/skills; fi
# Each agent gets the state report when a session starts (scripts/status.py),
# as Claude Code does, so that the skill the state calls for runs unasked.
if want codex; then                               # Codex reads AGENTS.md itself
    # Records each session for the dashboard, as the Stop hook of Claude Code
    # does, and refuses a pull request whose change has no code review
    # recorded (scripts/review.py gate), as its PreToolUse hook does.
    mkdir -p .codex
    printf '%s\n' '{' '  "hooks": {' '    "SessionStart": [' \
        '      { "hooks": [ { "type": "command", "timeout": 30,' \
        '          "command": "python3 \"$(git rev-parse --show-toplevel)/scripts/status.py\" 2>&1 || true" } ] }' \
        '    ],' '    "PreToolUse": [' \
        '      { "matcher": "Bash", "hooks": [ { "type": "command", "timeout": 30,' \
        '          "command": "f=\"$(git rev-parse --show-toplevel)/scripts/review.py\"; [ -f \"$f\" ] || exit 0; python3 \"$f\" gate" } ] }' \
        '    ],' '    "Stop": [' \
        '      { "hooks": [ { "type": "command", "timeout": 60,' \
        '          "command": "python3 \"$(git rev-parse --show-toplevel)/scripts/sessions.py\" record 2>/dev/null || true" } ] }' \
        '    ]' '  }' '}' > .codex/hooks.json
fi
# Pi reads AGENTS.md itself, and its extension (.pi/extensions, loaded once
# the project is trusted) prints the state and refuses a pull request
# without a code review. OpenCode reads AGENTS.md and .claude/skills itself,
# and its plugin (.opencode/plugins) does the same as Pi's extension.
if want pi; then link_skills .pi/skills; else rm -rf .pi; fi
want opencode || rm -rf .opencode
if want antigravity; then                         # Antigravity reads AGENTS.md itself
    # A hook that fails or prints no JSON stops the tool, so each one prints
    # its JSON whatever happens; only the gate's "deny" refuses a pull request.
    mkdir -p .agents
    printf '%s\n' '{' '  "project-kit-co-op": {' '    "SessionStart": [' \
        '      { "type": "command", "timeout": 30,' \
        '        "command": "python3 \"$(git rev-parse --show-toplevel)/scripts/status.py\" --hook antigravity 2>/dev/null || echo {}" }' \
        '    ],' '    "PreToolUse": [' \
        '      { "matcher": "run_command", "hooks": [ { "type": "command", "timeout": 30,' \
        '          "command": "f=\"$(git rev-parse --show-toplevel)/scripts/review.py\"; [ -f \"$f\" ] && python3 \"$f\" gate --format antigravity 2>/dev/null || echo \"{\\\"decision\\\": \\\"allow\\\"}\"" } ] }' \
        '    ]' '  }' '}' > .agents/hooks.json
fi
if want copilot; then
    mkdir -p .github
    printf '# Copilot\n\nThe rules of this project are in [AGENTS.md](../AGENTS.md). Read it first and follow it.\n' \
        > .github/copilot-instructions.md
    # Refuses a pull request without a code review. Copilot denies the tool
    # on any failure of the hook, so only the gate's refusal (2) denies. Each
    # hook lets everything through when the script is missing (an old branch).
    mkdir -p .github/hooks
    printf '%s\n' '{' '  "version": 1,' '  "hooks": {' '    "preToolUse": [' \
        '      { "type": "command", "timeoutSec": 30, "cwd": ".",' \
        '        "bash": "[ ! -f scripts/review.py ] || python3 scripts/review.py gate --format copilot || [ $? -ne 2 ]" }' \
        '    ]' '  }' '}' > .github/hooks/review-gate.json
    printf '%s\n' '{' '  "version": 1,' '  "hooks": {' '    "sessionStart": [' \
        '      { "type": "command", "timeoutSec": 30, "cwd": ".",' \
        '        "bash": "[ ! -f scripts/status.py ] || python3 scripts/status.py --hook copilot 2>/dev/null || true" }' \
        '    ]' '  }' '}' > .github/hooks/status.json
fi
if want cursor; then
    mkdir -p .cursor/rules
    printf -- '---\ndescription: Project rules\nalwaysApply: true\n---\n\nFollow [AGENTS.md](../../AGENTS.md), the rules of this project.\n' \
        > .cursor/rules/project.mdc
    # Refuses a pull request without a code review.
    printf '%s\n' '{' '  "version": 1,' '  "hooks": {' '    "sessionStart": [' \
        '      { "command": "[ ! -f scripts/status.py ] || python3 scripts/status.py --hook cursor 2>/dev/null || true" }' \
        '    ],' '    "beforeShellExecution": [' \
        '      { "command": "[ ! -f scripts/review.py ] || python3 scripts/review.py gate --format cursor" }' \
        '    ]' '  }' '}' > .cursor/hooks.json
fi

# The values the template was filled with, for scripts/update-kit.py, which
# fills each new version of the kit with them (docs/kit.md).
export TOOLS COPY PROFILE
python3 - <<'PY'
import json, os, pathlib
keys = [('name', 'NAME'), ('summary', 'SUMMARY'), ('owner', 'OWNER'), ('leader', 'LEADER'), ('repo', 'REPO'),
        ('repo_language', 'REPO_LANG'), ('owner_language', 'OWNER_LANG'), ('dashboard_language', 'DASH_LANG'),
        ('timezone', 'TZ_'), ('license', 'LICENSE'), ('dashboard_url', 'DASH_URL'), ('year', 'YEAR')]
pathlib.Path('docs/kit.toml').write_text(
    '# The values init-project.sh filled the template with. scripts/update-kit.py fills\n'
    '# each new version of the kit with them; change one here, and the next update uses it.\n'
    '[project]\n' + ''.join(f'{k} = {json.dumps(os.environ[v], ensure_ascii=False)}\n' for k, v in keys)
    + f'\n[agents]\ntools = {json.dumps(os.environ["TOOLS"])}\ncopy_skills = {"true" if os.environ["COPY"] == "1" else "false"}\n'
    + f'\n[kit]\n# guided or frontier (docs/kit.md, "Profiles"): change it here when the model changes.\n'
    + f'profile = {json.dumps(os.environ["PROFILE"])}\n'
    # The commit of the kit the project was made from (KIT_COMMIT, given by install.sh): the base of the
    # next update, which a version alone does not name, as one version spans the commits of a phase.
    + (f'# The commit of the kit this project has; scripts/update-kit.py writes it.\ncommit = {json.dumps(os.environ["KIT_COMMIT"])}\n'
       if os.environ.get('KIT_COMMIT') else ''),
    encoding='utf-8')
PY
[ "$RENDER" = 0 ] || exit 0

# The automatic review decides whether a change may be merged, and a pull
# request runs its own copy of the workflow: changes to it, and to the
# team, wait for the leader's review (docs/kit.md, "The automatic review").
if [ -n "$REPO" ]; then
    python3 scripts/team.py codeowners --write
else
    echo 'No GitHub repository given: run scripts/team.py codeowners --write when there is one (docs/kit.md).'
fi

# Every agent, Pi included, and every person: a warning before a push whose
# change has no code review recorded; alone with no remote, the checks,
# which refuse the push while they fail. An existing pre-push hook is kept.
if hooks=$(git rev-parse --git-path hooks 2>/dev/null) && [ ! -e "$hooks/pre-push" ]; then
    mkdir -p "$hooks"
    printf '#!/bin/sh\n# Written by init-project.sh (scripts/review.py check, docs/kit.md "Guarantees").\n# Only exit 3, the checks failing alone with no remote, refuses the push; an error of the hook lets it through.\npython3 scripts/review.py check; [ $? -ne 3 ]\n' \
        >"$hooks/pre-push"
    chmod +x "$hooks/pre-push"
fi

# The files of the kit as they are now: an update of the kit merges from them (docs/kit.md).
python3 scripts/update-kit.py --manifest
python3 scripts/check-backlog.py
python3 scripts/dashboard.py --check
if command -v reuse >/dev/null; then
    reuse download --all >/dev/null 2>&1 && echo "Licence text of $LICENSE put in LICENSES/" \
        || echo "reuse could not download the licence text; run: reuse download --all"
fi

left=$(grep -rIl --exclude=init-project.sh --exclude=TEMPLATE.md --exclude-dir=.git '{{[A-Z_]*}}' . || true)
[ -z "$left" ] || { echo 'Placeholders still to fill in:'; echo "$left"; }

if [ "$KEEP" = 0 ]; then
    rm -f TEMPLATE.md "$0"
fi
# The kit's install.sh does the next steps itself and says what is left.
[ -z "${KIT_INSTALLER:-}" ] || exit 0
cat <<MSG

Done. Next:
  1. Open your coding agent here and say what you want to build. It plans
     the project by itself (the start-project skill): goals, decisions,
     inventory, roadmap, verification, and the rules, skills and checks
     fitted to your technology. Or fill those pages of docs/ by hand, and
     then delete the "not started" section of AGENTS.md and the example
     rows (F-001 to F-007, B-001, L-001).
  2. Check that LICENSES/ has the licence text (reuse download --all).
  3. To have every pull request reviewed before the merge, once the
     project is on GitHub, run scripts/setup-github.sh: it saves the token
     of your Claude plan (claude setup-token) as a secret and protects
     main (docs/kit.md, "The automatic review").
MSG
