#!/usr/bin/env bash
# The step of setup-github.sh and setup-gitlab.sh that saves the token of
# the owner's Claude plan, CLAUDE_CODE_OAUTH_TOKEN, as a secret of the
# repository's CI, read from the variable or typed without being shown, and
# passed to `forge.py secret --set` through a pipe. With the token there,
# the pull requests have the automatic review, and `ci_review = true` in
# docs/review.toml lets a small change go without a review on the computer
# first (docs/review.md). Sourced, not run: it uses their REPO, REPLACE, DRY,
# FORGE, say and interactive.

ci_review_on() {
    local file=docs/review.toml
    [ -f "$file" ] && ! grep -qs '^ci_review = true' "$file" || return 0
    if [ "$DRY" = 1 ]; then say "would: set ci_review = true in $file"; return; fi
    python3 - "$file" <<'PY'
import re, sys
path = sys.argv[1]
text = open(path, encoding='utf-8').read()
text, n = re.subn(r'^ci_review\s*=.*$', 'ci_review = true', text, flags=re.M)
open(path, 'w', encoding='utf-8').write(text if n else text.rstrip('\n') + '\nci_review = true\n')
PY
    say "$file: ci_review = true, the automatic review stands in for the local one on a small change (commit it)."
}

token_step() {
    if [ "$REPLACE" = 0 ] && "${FORGE[@]}" --repo "$REPO" secret CLAUDE_CODE_OAUTH_TOKEN 2>/dev/null; then
        say 'Secret CLAUDE_CODE_OAUTH_TOKEN: already set, kept (--replace-token to replace it).'
        ci_review_on
        return
    fi
    local token=${CLAUDE_CODE_OAUTH_TOKEN:-}
    if [ -z "$token" ]; then
        if ! interactive; then
            say 'Secret CLAUDE_CODE_OAUTH_TOKEN: skipped (no terminal to type it; run this script again in one,'
            say '  or set the variable CLAUDE_CODE_OAUTH_TOKEN for it).'
            return
        fi
        say ''
        say 'The automatic review runs on your Claude Pro or Max plan. It needs the token'
        say 'that "claude setup-token" prints, after you sign in with that account.'
        if command -v claude >/dev/null; then
            local answer
            read -r -p 'Run "claude setup-token" now? [Y/n]: ' answer || answer=n   # Ctrl-D: no
            if [[ ! "$answer" =~ ^[nN] ]]; then
                claude setup-token || say '(claude setup-token did not finish; paste a token you already have, or leave empty)'
            fi
        else
            say 'Claude Code is not installed here: run "claude setup-token" where it is.'
        fi
        read -r -s -p 'Paste the token (it is not shown; empty to skip): ' token || token=
        say ''
    fi
    token=$(printf '%s' "$token" | tr -d '[:space:]')
    if [ -z "$token" ]; then
        say 'Secret CLAUDE_CODE_OAUTH_TOKEN: skipped, no token given.'
        return
    fi
    if [[ "$token" != sk-ant-oat* ]]; then
        say 'This does not look like a token of "claude setup-token" (they start with sk-ant-oat).'
        local answer=n
        if interactive; then read -r -p 'Save it anyway? [y/N]: ' answer || answer=n; fi
        [[ "$answer" =~ ^[yY] ]] || { say 'Secret CLAUDE_CODE_OAUTH_TOKEN: not saved.'; return; }
    fi
    if [ "$DRY" = 1 ]; then
        say 'would: save the secret CLAUDE_CODE_OAUTH_TOKEN'
        return
    fi
    printf '%s' "$token" | "${FORGE[@]}" --repo "$REPO" secret CLAUDE_CODE_OAUTH_TOKEN --set >/dev/null
    say 'Secret CLAUDE_CODE_OAUTH_TOKEN: saved. It lasts about a year; then run this script with --replace-token.'
    ci_review_on
}
