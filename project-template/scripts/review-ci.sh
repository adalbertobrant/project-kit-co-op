#!/usr/bin/env bash
# The automatic review of a pull request in a CI other than GitHub's: the
# GitLab job and the Gitea workflow run this file from the base branch
# (S-054, S-055). It does what .github/workflows/review.yml does with
# claude-code-action, through the Claude Code CLI: the base branch's rules,
# prompt, schema and scripts choose the files and judge the answer, the
# model reads the checkout and nothing else, and the result is one comment
# on the pull request, updated on each push. Exit 1 when the review blocks.
#
# Usage: BASE=BRANCH DEFAULT=BRANCH PR=N REPO=OWNER/NAME COMMIT=SHA BASE_TREE=DIR \
#            bash DIR/scripts/review-ci.sh
#
# Run at the root of the pull request's checkout, with origin/BASE fetched
# and BASE_TREE a worktree of it. The service's token must be in the
# environment for scripts/forge.py, and CLAUDE_CODE_OAUTH_TOKEN or
# ANTHROPIC_API_KEY for the model; without either, it skips with a notice.

set -euo pipefail
: "${BASE:?}" "${DEFAULT:?}" "${PR:?}" "${REPO:?}" "${COMMIT:?}" "${BASE_TREE:?}"
# The result stays on the head commit, but what it reviewed depends on the base: a pull request
# reviewed against another branch and then retargeted to the default one would keep a review that
# never saw the change. It fails here, and the next push reviews against the default branch (B-055).
if [ "$BASE" != "$DEFAULT" ]; then
    echo "This pull request targets $BASE, not $DEFAULT: the review only judges changes against $DEFAULT." \
        'Retarget it and push again.' >&2
    exit 1
fi
MARK='<!-- automatic-review -->'
# Every token a CI may hold: none reaches the model, and none may reach the comment.
TOKENS=(GITLAB_TOKEN COOP_KIT_TOKEN CI_JOB_TOKEN CI_REGISTRY_PASSWORD CI_DEPENDENCY_PROXY_PASSWORD
        CI_DEPLOY_PASSWORD GITEA_TOKEN GITHUB_TOKEN ACTIONS_RUNTIME_TOKEN)
SECRETS=(ANTHROPIC_API_KEY CLAUDE_CODE_OAUTH_TOKEN "${TOKENS[@]}")

if [ -z "${ANTHROPIC_API_KEY:-}${CLAUDE_CODE_OAUTH_TOKEN:-}" ]; then
    echo 'Automatic review skipped: CLAUDE_CODE_OAUTH_TOKEN is not set (docs/kit.md).'
    exit 0
fi
T=$(mktemp -d)
# The rules, the prompt, the schema and the scripts of the base branch: a pull
# request cannot change how it is reviewed. A base without them is not reviewed, since
# the pull request's copies would run beside the tokens.
for f in .opencodereview/rule.json .opencodereview/prompt.md .opencodereview/schema.json scripts/review.py scripts/review-report.py; do
    cp "$BASE_TREE/$f" "$T/" 2>/dev/null || { echo "Automatic review skipped: the base branch has no $f yet."; exit 0; }
done
unset_tokens=()
for v in "${TOKENS[@]}"; do unset_tokens+=(-u "$v"); done
# npm runs away from the checkout, whose .npmrc could name another registry, and without a secret.
npm_install() { (cd "$T" && env "${unset_tokens[@]}" -u ANTHROPIC_API_KEY -u CLAUDE_CODE_OAUTH_TOKEN \
    npm install --global --no-fund --no-audit "$@" >/dev/null 2>&1); }
# No ocr CLI: git chooses the files, and nothing the review does not need is installed beside the key.
command -v claude >/dev/null || npm_install "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION:?}" \
    || { echo 'The Claude Code CLI could not be installed.' >&2; exit 1; }
env "${unset_tokens[@]}" -u ANTHROPIC_API_KEY -u CLAUDE_CODE_OAUTH_TOKEN REVIEW_ROOT="$PWD" \
    python3 -I "$T/review.py" prepare --base "origin/$BASE" --rule "$T/rule.json" --out "$T/plan"
# A fresh folder: a .review committed as links would send the writes below elsewhere.
rm -rf .review
mkdir .review .review/base
for f in AGENTS.md docs/review.md .claude/skills/open-code-review .claude/skills/security-review .claude/skills/security-audit; do
    git archive "origin/$BASE" "$f" 2>/dev/null | tar -x -C .review/base 2>/dev/null \
        || { [ ! -e "$f" ] || cp -R --parents "$f" .review/base/; }
done
cp "$T/plan/plan.json" "$T/plan/rules.md" .review/
git diff --no-ext-diff --no-textconv --no-color "origin/$BASE...HEAD" >.review/change.diff
git log --format='%h %s%n%n%b' "origin/$BASE..HEAD" >.review/commits.txt

# forge.py of the base branch, run there so that the pull request's team.toml picks nothing.
forge() { (cd "$BASE_TREE" && python3 -I -c 'import sys; sys.path.insert(0, "scripts"); import forge
if sys.argv[1] == "read":
    print(forge.ci_comments(sys.argv[2], int(sys.argv[3]), sys.argv[4]))
else:
    body = open(sys.argv[5], encoding="utf-8").read().split("\n", 1)[1]
    forge.comment(sys.argv[2], int(sys.argv[3]), sys.argv[4], body)' "$@"); }

# The same change as the last review saw, and it did not block: that review stands (B-021, B-043).
fingerprint=$(env "${unset_tokens[@]}" -u ANTHROPIC_API_KEY -u CLAUDE_CODE_OAUTH_TOKEN REVIEW_ROOT="$PWD" \
    python3 -I "$T/review.py" print .review/change.diff | cut -c1-40)
forge read "$REPO" "$PR" "$MARK" >"$T/last.md" || : >"$T/last.md"
if FINGERPRINT="$fingerprint" python3 -I - "$T/last.md" <<'PY'
import json, os, re, sys
found = re.findall(r'<!-- review-data (\{[^<>]*\}) -->', open(sys.argv[1], encoding='utf-8').read())
last = json.loads(found[-1]) if found else {}
same = os.environ['FINGERPRINT'] and last.get('fingerprint') == os.environ['FINGERPRINT']
sys.exit(0 if same and not (last.get('critical') or last.get('high')) else 1)
PY
then
    echo 'The change is the one the last review saw (the same fingerprint): that review stands.'
    exit 0
fi

python3 -I - "$T/prompt.md" >"$T/prompt.txt" <<'PY'
import os, sys
text = open(sys.argv[1], encoding='utf-8').read()
print(text.replace('$PR', os.environ['PR']).replace('$REPO', os.environ['REPO']))
PY
# The model reads the checkout but .git, and nothing else; it has no shell and no token of the CI.
# Only the user's settings, from an empty home: the hooks of the checkout's .claude/settings.json
# are commands of the pull request, and would run beside this script's tokens.
env "${unset_tokens[@]}" HOME="$(mktemp -d)" claude -p --setting-sources user --output-format json --json-schema "$(cat "$T/schema.json")" --strict-mcp-config \
    --allowedTools 'Read(./**),Grep,Glob' \
    --disallowedTools 'Bash,Write,Edit,MultiEdit,NotebookEdit,WebFetch,WebSearch,Task,Read(./.git/**),Read(//proc/**),Read(//etc/**),Read(//tmp/**),Read(//root/**),Read(//run/**),Read(//var/**)' \
    <"$T/prompt.txt" >"$T/answer.json" || true
python3 -I - "$T/answer.json" >"$T/review.json" <<'PY'
import json, sys
try:
    print(json.dumps(json.load(open(sys.argv[1], encoding='utf-8')).get('structured_output') or {}))
except (ValueError, AttributeError):
    print('{}')
PY
secret_args=()
for v in "${SECRETS[@]}"; do secret_args+=(--secret-env "$v"); done
engine=$(python3 -I -c 'import json; print(json.load(open(".review/plan.json"))["engine"])')
status=0
python3 -I "$T/review-report.py" "$T/review.json" --out "$T/review.md" --repo "$REPO" --commit "$COMMIT" \
    --engine "$engine" "${secret_args[@]}" || status=$?
forge write "$REPO" "$PR" "$MARK" "$T/review.md"
if [ "$status" != 0 ]; then
    echo 'The automatic review blocks this pull request: see its comment.'
    exit 1
fi
