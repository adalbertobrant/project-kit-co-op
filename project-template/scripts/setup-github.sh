#!/usr/bin/env bash
# Turns on, for this project's GitHub repository, what the automatic review
# needs (docs/kit.md, "The automatic review"), so that nobody has to click
# through the settings:
#
#   1. the secret CLAUDE_CODE_OAUTH_TOKEN, the token of the owner's Claude
#      Pro or Max plan, made by `claude setup-token`;
#   2. a ruleset on the default branch: changes arrive by pull request, the
#      checks `Review`, `Agreement`, those of checks.yml and those of project.yml must pass, and a change to
#      the files of .github/CODEOWNERS waits for an owner it names. From two
#      members of docs/team.toml on, a pull request also needs the approval
#      of another person and a branch up to date with main, with no bypass.
#      The required checks have a ruleset of their own, "coop-kit: main
#      checks", that nobody bypasses: a bypass covers every rule of its
#      ruleset, and the owner's would otherwise pass red checks too.
#      Another ruleset, "coop-kit: kit-data", keeps the branch where the CI
#      records the dashboard's history from being deleted or rewritten; in
#      an organization, only GitHub Actions and the admins write it;
#   3. a squash or a merge commit on main takes the title and the
#      description of the pull request, which scripts/history.py turns
#      into HISTORY.md and the timeline of the project log.
#
# Usage: scripts/setup-github.sh [--repo owner/name] [--check NAME]...
#            [--replace-token] [--no-token] [--no-rules] [--dir DIR] [--dry-run]
#
# Run it on your computer, at the root of the project, with the GitHub CLI
# (gh) signed in. It can be run again at any time: a secret that exists is
# kept unless --replace-token is given, and the rulesets, named
# "coop-kit: main" and "coop-kit: main checks", are updated in place; a run
# of an older kit moves the checks out of the first into the second. Each --check names a required
# check, in place of the default ones. --dir names the project when the
# script runs from elsewhere (the kit's install.sh does).
#
# The token is read from the variable CLAUDE_CODE_OAUTH_TOKEN, or typed at
# the terminal without being shown. It goes from memory to
# `scripts/forge.py secret --set`, which talks to GitHub, through a pipe:
# never to a file, never on a command line.
#
# Alone, a personal account cannot approve its own pull request, so the
# ruleset asks for no approval count, and the repository's admins (the
# owner) may merge a pull request that waits for a Code Owner with the
# bypass, knowing why. Run the script again when the team grows or shrinks.
# GitHub Free has no rulesets for private repositories: the script then
# says so, and the review still comments on every pull request.

set -euo pipefail

DIR=$(dirname "$0")/.. REPO= CHECKS= REPLACE=0 TOKEN_STEP=1 RULES_STEP=1 DRY=0
RULESET_NAME='coop-kit: main'
while [ $# -gt 0 ]; do
    case "$1" in
        --repo) REPO=$2; shift 2 ;;
        --check) CHECKS=$CHECKS$2$'\n'; shift 2 ;;
        --replace-token) REPLACE=1; shift ;;
        --no-token) TOKEN_STEP=0; shift ;;
        --no-rules) RULES_STEP=0; shift ;;
        --dir) DIR=$2; shift 2 ;;
        --dry-run) DRY=1; shift ;;
        -h|--help) sed -n '2,30p' "$0"; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
done
HERE=$(cd "$(dirname "$0")" && pwd)
cd "$DIR"
# The kit's own copy, beside this script: the token passes through it, never through a project's.
FORGE=(python3 "$HERE/forge.py")

say() { printf '%s\n' "$*"; }
die() { printf 'setup-github.sh: %s\n' "$*" >&2; exit 1; }
interactive() { [ -t 0 ] && [ "$DRY" = 0 ]; }

# A project made before kit 0.2.0 has no team file nor forge.py of its own: the protection of main
# would be guessed (B-020).
[ -f docs/team.toml ] && [ -f scripts/forge.py ] \
    || die 'this project has a kit older than 0.2.0 (no docs/team.toml or scripts/forge.py): update the kit of this project first (update-from-template)'
command -v gh >/dev/null || die 'the GitHub CLI is not installed: https://cli.github.com (then run: gh auth login)'
if ! gh auth status >/dev/null 2>&1; then
    if interactive; then
        say 'The GitHub CLI is not signed in. Signing in now (gh auth login):'
        gh auth login
    else
        die 'the GitHub CLI is not signed in: run gh auth login'
    fi
fi

if [ -z "$REPO" ]; then
    REPO=$("${FORGE[@]}" repo 2>/dev/null) \
        || die 'no GitHub repository found here; give it with --repo owner/name'
fi
[[ "$REPO" =~ ^[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9._-]+$ ]] || die "--repo \"$REPO\" is not owner/name"
say "Repository: $REPO"

# 1. The token of the owner's Claude plan, as a secret of the repository (review-token.sh).
# shellcheck source=review-token.sh
. "$HERE/review-token.sh"

# 2. The ruleset of the default branch.
rules_step() {
    if [ -z "$CHECKS" ]; then
        # One name per line: a job's name may hold commas.
        CHECKS=Review$'\n'
        # The job of the template's checks.yml, when the project still has it.
        local rules_job='Backlog, dashboard, pages, records and licences'
        if grep -qsF "name: $rules_job" .github/workflows/checks.yml .github/workflows/kit-checks.yml; then
            CHECKS=$CHECKS$rules_job$'\n'
        fi
        [ ! -f .github/workflows/agreement.yml ] || CHECKS=${CHECKS}Agreement$'\n'
        # The jobs of project.yml, the checks of the project's language: a job's name, or its id.
        if [ -f .github/workflows/project.yml ]; then
            CHECKS=$CHECKS$(python3 - .github/workflows/project.yml <<'PY'
import re, sys
text = open(sys.argv[1], encoding='utf-8').read()
jobs = text.split('\njobs:\n', 1)[1] if '\njobs:\n' in text else ''
for m in re.finditer(r'^  ([\w-]+):[ \t]*\n((?:    .*\n|[ \t]*\n)*)', jobs + '\n', re.M):
    name = re.search(r'^    name:[ \t]*(.+?)[ \t]*(?:#.*)?$', m.group(2), re.M)
    name = name.group(1).strip('\'"') if name else m.group(1)
    # GitHub names the check of a matrix or of a called workflow otherwise: requiring
    # this name would hold every pull request. The owner names it with --check.
    if '${{' in name or re.search(r'^    (strategy|uses):', m.group(2), re.M):
        print(f'Not required: the job "{name}" of project.yml (a matrix, an expression or a called '
              'workflow); give the name GitHub shows for its check with --check.', file=sys.stderr)
        continue
    print(name)
PY
)$'\n'
        fi
    fi
    [ -f .github/CODEOWNERS ] || say 'Note: there is no .github/CODEOWNERS here, so no file waits for the owner (docs/kit.md).'
    local args=() check size team=''
    while IFS= read -r check; do [ -z "$check" ] || args+=(--check "$check"); done <<<"$CHECKS"
    # The size of the team sets the protection (D-017): alone as before; from
    # two on, another person approves, on a branch up to date, with no bypass.
    # The kit's team.py, beside this script, checks the project's file: its own copy may be older.
    if ! size=$(python3 -I -c 'import pathlib, sys; sys.path.insert(0, sys.argv[1]); import team
print(len(team.load(pathlib.Path(sys.argv[2]))["member"]))' "$HERE" "$PWD/docs/team.toml" 2>&1); then
        say "Ruleset: not saved, the team is not known: $size"
        return
    fi
    if [ "$size" -ge 2 ]; then
        args+=(--approvals 1 --team)
        team=" and the approval of another person ($size members in docs/team.toml), with no bypass;"
        team+=" a change to the files of CODEOWNERS waits for their owner, or for the leader's, the deputy"
    fi
    if [ "$DRY" = 1 ]; then
        say "would: save the ruleset \"$RULESET_NAME\" requiring: ${CHECKS//$'\n'/; }$team"
        return
    fi
    local out action
    out=$("${FORGE[@]}" --repo "$REPO" protect "$RULESET_NAME" "${args[@]}" 2>&1) && action=$out || rules_failed "$out"
    [ -n "${RULES_FAILED:-}" ] && return
    say "Ruleset \"$RULESET_NAME\": ${action%%;*}. Changes to the default branch need a pull request"
    say "  whose checks pass (${CHECKS//$'\n'/; }), in the ruleset \"$RULESET_NAME checks\" that nobody bypasses${team:-; a change to the files of CODEOWNERS waits for the owner}."
    case $action in
        *'kit-data not protected'*) say "  The branch kit-data, the history of the dashboard, is not protected: GitHub refused${action#*kit-data not protected}."
                                    say '  Run this script again to try once more.' ;;
        *) say '  The branch kit-data, the history of the dashboard, cannot be deleted or rewritten.' ;;
    esac
    case $action in
        *'merge messages not set'*) local why=${action#*merge messages not set}
            say "  The messages of a merge are not set: GitHub refused${why%%; kit-data not protected*}. In Settings, General,"
            say '  Pull Requests, set both default commit messages to "Pull request title and description".' ;;
        *) say '  A squash or a merge commit takes the title and the description of the pull request (scripts/history.py).' ;;
    esac
}
rules_failed() {
    RULES_FAILED=1
    if grep -qiE 'upgrade to github pro|make this repository public' <<<"$1"; then
        say 'Ruleset: not available. GitHub Free has no rules for private repositories.'
        say '  The review still runs and comments on every pull request, but cannot stop a merge.'
        say '  To have it stop one, make the repository public or move to GitHub Pro, and run this script again.'
    else
        say "Ruleset: GitHub refused it: $1"
        say '  Set it by hand as docs/kit.md, "The automatic review", says, or run this script again.'
    fi
    # $size is the team's, from rules_step.
    if [ "${size:-1}" -ge 2 ]; then
        say ''
        say "WARNING: the team has $size members, and nothing on GitHub stops a merge into main without"
        say '  the approval of another person until the ruleset is saved.'
        say ''
    fi
}

[ "$TOKEN_STEP" = 0 ] || token_step
[ "$RULES_STEP" = 0 ] || rules_step
say 'Done.'
