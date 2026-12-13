#!/usr/bin/env bash
# Turns on, for this project's Gitea repository, what its Actions
# (.gitea/workflows) need (S-055), so that nobody has to click through the
# settings:
#
#   1. the Actions secret CLAUDE_CODE_OAUTH_TOKEN, the token of the owner's
#      Claude plan, made by `claude setup-token`, for the automatic review;
#   2. the protection of main: no push, the checks Checks, Project checks, Agreement and
#      Review pass; from two members of docs/team.toml on, one approval of
#      another person, dismissed by a later push, on a branch up to date
#      with main, which an admin cannot merge around; kit-data, the
#      dashboard's history, cannot be deleted or rewritten.
#
# Usage: scripts/setup-gitea.sh [--repo owner/name] [--replace-token]
#            [--no-token] [--no-rules] [--dir DIR] [--dry-run]
#
# Run it on your computer, at the root of the project, as an admin of the
# repository, with docs/team.toml saying service = "gitea". It talks to the
# API with GITEA_TOKEN, an access token of yours (scopes: repository and
# user, read and write), read from the variable or typed without being
# shown; it is kept nowhere. GITEA_URL is the address of the server when it
# is not the host of the remote origin. It can be run again at any time.

set -euo pipefail

DIR=$(dirname "$0")/.. REPO= REPLACE=0 TOKEN_STEP=1 RULES_STEP=1 DRY=0
while [ $# -gt 0 ]; do
    case "$1" in
        --repo) REPO=$2; shift 2 ;;
        --replace-token) REPLACE=1; shift ;;
        --no-token) TOKEN_STEP=0; shift ;;
        --no-rules) RULES_STEP=0; shift ;;
        --dir) DIR=$2; shift 2 ;;
        --dry-run) DRY=1; shift ;;
        -h|--help) sed -n '2,22p' "$0"; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
done
HERE=$(cd "$(dirname "$0")" && pwd)
cd "$DIR"
# The kit's own copy, beside this script: the tokens pass through it, never through a project's.
FORGE=(python3 "$HERE/forge.py")
say() { printf '%s\n' "$*"; }
die() { printf 'setup-gitea.sh: %s\n' "$*" >&2; exit 1; }
interactive() { [ -t 0 ] && [ "$DRY" = 0 ]; }

[ -f docs/team.toml ] && [ -d .gitea/workflows ] \
    || die 'this project has no docs/team.toml or .gitea/workflows: update the kit of this project first (update-from-template)'
[ "$("${FORGE[@]}" service)" = gitea ] || die 'docs/team.toml does not say service = "gitea": add it in a pull request first'
if [ -z "${GITEA_TOKEN:-}" ]; then
    interactive || die 'GITEA_TOKEN is not set: an access token of yours for the Gitea API'
    read -r -s -p 'An access token of yours on Gitea (scopes repository and user; it is not shown): ' GITEA_TOKEN || GITEA_TOKEN=
    say ''
    [ -n "$GITEA_TOKEN" ] || die 'no token given'
fi
export GITEA_TOKEN
"${FORGE[@]}" login >/dev/null || die 'Gitea refused the token, or did not answer (GITEA_URL names the server)'
if [ -z "$REPO" ]; then
    REPO=$("${FORGE[@]}" repo 2>/dev/null) || die 'no Gitea repository found here; give it with --repo owner/name'
fi
[[ "$REPO" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*/[A-Za-z0-9._-]+$ ]] || die "--repo \"$REPO\" is not owner/name"
say "Repository: $REPO"

# 1. The token of the owner's Claude plan (review-token.sh).
# shellcheck source=review-token.sh
. "$HERE/review-token.sh"

# 2. The protection of main, by the size of the team (D-017). The checks are
# named as Gitea names them: workflow / job (event). Agreement and Review run
# on pull_request_target, which only the base branch's workflow files start,
# so a pull request cannot post a check of the same name.
rules_step() {
    local args=(--check 'Checks / Backlog, dashboard, pages, records and licences (pull_request)'
                --check 'Agreement / Agreement (pull_request_target)' --check 'Review / Review (pull_request_target)')
    # The jobs of project.yml, the checks of the project's language, as Gitea names them.
    local job
    while IFS= read -r job; do [ -z "$job" ] || args+=(--check "$job"); done < <(python3 - .gitea/workflows/project.yml <<'PY' 2>/dev/null
import re, sys
text = open(sys.argv[1], encoding='utf-8').read()
flow = re.search(r'^name:[ \t]*(.+?)[ \t]*$', text, re.M)
jobs = text.split('\njobs:\n', 1)[1] if '\njobs:\n' in text else ''
for m in re.finditer(r'^  ([\w-]+):[ \t]*\n((?:    .*\n|[ \t]*\n)*)', jobs + '\n', re.M):
    name = re.search(r'^    name:[ \t]*(.+?)[ \t]*(?:#.*)?$', m.group(2), re.M)
    print(f'{flow.group(1).strip(chr(39) + chr(34)) if flow else "project"} / '
          f'{name.group(1).strip(chr(39) + chr(34)) if name else m.group(1)} (pull_request)')
PY
)
    local size team=''
    if ! size=$(python3 -I -c 'import pathlib, sys; sys.path.insert(0, sys.argv[1]); import team
print(len(team.load(pathlib.Path(sys.argv[2]))["member"]))' "$HERE" "$PWD/docs/team.toml" 2>&1); then
        say "Protection: not saved, the team is not known: $size"
        return
    fi
    if [ "$size" -ge 2 ]; then
        args+=(--approvals 1 --team)
        team=", one approval of another person ($size members in docs/team.toml), up to date with main"
    fi
    if [ "$DRY" = 1 ]; then say "would: protect main: no push, the checks Checks, Agreement and Review$team"; return; fi
    local out
    out=$("${FORGE[@]}" --repo "$REPO" protect 'coop-kit: main' "${args[@]}" 2>&1) \
        || { say "Protection: Gitea refused it: $out"; return; }
    say "Protection of main: ${out%%;*}. No push; a pull request is merged once Checks, Agreement and Review pass$team."
    case $out in
        *'kit-data not protected'*) say "  The branch kit-data is not protected:${out#*kit-data not protected:}" ;;
        *) say '  The branch kit-data, the history of the dashboard, cannot be deleted or rewritten.' ;;
    esac
}

[ "$TOKEN_STEP" = 0 ] || token_step
[ "$RULES_STEP" = 0 ] || rules_step
say 'Actions must be on in the repository settings (Settings > Repository > Actions), with a runner'
say '  whose label is ubuntu-latest; the dashboard is the artifact "dashboard" of each run of Dashboard.'
say 'Done.'
