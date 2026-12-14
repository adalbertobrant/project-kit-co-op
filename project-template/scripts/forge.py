#!/usr/bin/env python3
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}
"""The one place where the kit's scripts talk to the repository service.

Usage:
  scripts/forge.py service                              the service in use: github, gitlab or gitea
  scripts/forge.py [--repo OWNER/NAME] repo             the repository of this folder
  scripts/forge.py login                                the login the service's CLI is signed in as
  scripts/forge.py [--repo R] prs                       the pull requests changed last, as JSON
  scripts/forge.py [--repo R] approvals PR              who approves pull request PR now
  scripts/forge.py [--repo R] approve PR [--commit SHA] approve pull request PR as this login, at SHA
  scripts/forge.py [--repo R] review PR                 post standard input on PR as a review that
                                                        only comments
  scripts/forge.py [--repo R] failures SHA              the checks that failed in the pull request
                                                        merged as SHA, one TSV row each
  scripts/forge.py [--repo R] secret NAME [--set]       exit 0 if the secret exists;
                                                        --set saves standard input as its value
  scripts/forge.py [--repo R] protect NAME --check C... [--approvals N] [--team]
                                                        write the protection of the default branch;
                                                        --team: up to date with it, and no bypass
GitLab only, for setup-gitlab.sh:
  scripts/forge.py [--repo R] ci-token [--set]          save the CI's token as COOP_KIT_TOKEN: a new
                                                        project access token, or with --set the one on
                                                        standard input; prints its account
  scripts/forge.py [--repo R] ci-project GROUP/NAME     run the CI from .gitlab-ci.yml of that project
  scripts/forge.py [--repo R] schedule                  the weekday pipeline of the dashboard

The other scripts import it (`prs`, `ci_comments`, `approvals`, `comment`,
`opened`, `open_prs`, `merged`, `files`, `label`, `agent`) or run it
(`setup-github.sh`), and none of them runs the service's CLI itself. A
secret goes from standard input to the CLI through a pipe, never on a
command line. `protect` prints `created` or `updated`; when the service
refuses it exits 1 with the service's message, which the caller reads.

The service is `service` in docs/team.toml, else the host of the remote
origin (D-054). GitHub goes through `gh`, GitLab through `glab api`, and
Gitea through its REST API with the token of GITEA_TOKEN, at GITEA_URL or
the host of the remote. A merge request is a pull request here, and the
GitLab and Gitea functions answer as the GitHub ones they replace.
"""
import argparse
import datetime
import json
import os
import pathlib
import re
import subprocess
import sys
import tomllib
import urllib.error
import urllib.parse
import urllib.request

CLI = 'gh'
SERVICES = ('github', 'gitlab', 'gitea')
CI_ACCOUNT = 'github-actions[bot]'
GITHUB_ACTIONS = 15368                  # the id of the GitHub Actions app
# https://github.com/OWNER/NAME(.git) or git@github.com:OWNER/NAME(.git), the forms of a GitHub remote.
REMOTE = re.compile(r'github\.com[:/]([A-Za-z0-9-]+/[A-Za-z0-9._-]+?)(?:\.git)?/?$')


class ForgeError(RuntimeError):
    """The service or its CLI refused or did not answer; the message is the service's."""


def _run(args, stdin=None, timeout=60, cli=CLI, env=None):
    try:
        done = subprocess.run([cli, *args], input=stdin, capture_output=True, text=True, timeout=timeout,
                              env=None if env is None else {**os.environ, **env})
    except (OSError, subprocess.SubprocessError) as e:
        raise ForgeError(f'{cli} did not run: {e}') from e
    if done.returncode:
        raise ForgeError((done.stderr or done.stdout).strip() or f'{cli} failed')
    return done.stdout


def _remote():
    """(host, path) of the remote origin, lower-case host and path without .git, or ('', '')."""
    try:
        url = subprocess.run(['git', 'remote', 'get-url', 'origin'], capture_output=True, text=True).stdout.strip()
    except OSError:
        return '', ''
    # https://[user[:token]@]HOST[:port]/PATH(.git), ssh://git@HOST[:port]/PATH, git@HOST:PATH
    found = re.match(r'(?:[a-z+]+://)?(?:[^@/]+@)?([^:/]+)(?::\d*)?[:/](.+?)(?:\.git)?/?$', url)
    return (found[1].lower(), found[2]) if found else ('', '')


def _team():
    """docs/team.toml at the top of this repository, or {} when it cannot be read."""
    try:
        top = subprocess.run(['git', 'rev-parse', '--show-toplevel'], capture_output=True, text=True).stdout.strip()
        return tomllib.loads((pathlib.Path(top or '.') / 'docs' / 'team.toml').read_text(encoding='utf-8'))
    except (OSError, tomllib.TOMLDecodeError):
        return {}


def service():
    """github, gitlab or gitea: `service` in docs/team.toml at the top of this repository, else
    by the host of the remote origin, where only gitlab.com and gitlab.* mean GitLab (D-054). An
    unknown value is refused by `team.py check`, and reads as GitHub here."""
    named = _team().get('service')
    if named in SERVICES:
        return named
    host = _remote()[0]
    return 'gitlab' if host == 'gitlab.com' or host.startswith('gitlab.') else 'github'


def repo_here():
    """The owner/name of the repository of the current folder: its origin remote, else the CLI."""
    # The remote answers without the service; `gh repo view` needs its GraphQL API (B-044).
    try:
        url = subprocess.run(['git', 'remote', 'get-url', 'origin'], capture_output=True, text=True).stdout.strip()
    except OSError:
        url = ''                    # no git: the CLI may still know
    found = REMOTE.search(url)
    if found:
        return found.group(1)
    out = _run(['repo', 'view', '--json', 'nameWithOwner', '-q', '.nameWithOwner']).strip()
    if not out:
        raise ForgeError('no repository found here; give it with --repo owner/name')
    return out


def login():
    """The login the service's CLI is signed in as."""
    return _run(['api', 'user', '--jq', '.login']).strip()


def prs(repo, count=10):
    """The pull requests changed most recently, newest first: number, title, state, date, url."""
    out = json.loads(_run(['api', '-X', 'GET', 'search/issues', '-f', f'q=repo:{repo} is:pr',
                           '-f', 'sort=updated', '-f', 'order=desc', '-f', f'per_page={count}']))
    rows = []
    for it in out['items']:
        merged = (it.get('pull_request') or {}).get('merged_at')
        rows.append({'number': it['number'], 'title': it['title'], 'state': 'merged' if merged else it['state'],
                     'date': (merged or it['updated_at'])[:10], 'url': it['html_url']})
    return rows


def ci_comments(repo, pr, marker):
    """The bodies of the comments the CI's own account left on pull request PR that start with MARKER."""
    # Only that account counts: anyone can write a comment that looks like the CI's.
    jq = f'.[] | select(.user.login == "{CI_ACCOUNT}" and (.body | startswith({json.dumps(marker)}))) | .body'
    return _run(['api', f'repos/{repo}/issues/{int(pr)}/comments', '--paginate', '--jq', jq])


def comment(repo, pr, marker, body, create=True):
    """Updates the CI's own comment on PR that starts with MARKER to MARKER and BODY, or posts it;
    with CREATE false, only updates. 'created', 'updated' or ''."""
    jq = (f'.[] | select(.user.login == "{CI_ACCOUNT}" and (.body | startswith({json.dumps(marker)}))) | .id')
    found = _run(['api', f'repos/{repo}/issues/{int(pr)}/comments', '--paginate', '--jq', jq]).split()
    text = json.dumps({'body': f'{marker}\n{body}'})
    if found:
        _run(['api', '-X', 'PATCH', f'repos/{repo}/issues/comments/{int(found[0])}', '--input', '-'], stdin=text)
        return 'updated'
    if not create:
        return ''
    _run(['api', '-X', 'POST', f'repos/{repo}/issues/{int(pr)}/comments', '--input', '-'], stdin=text)
    return 'created'


def draft(repo, head, base, title, body, ready=False):
    """Opens a draft pull request of HEAD into BASE, or one ready for review with READY; its address."""
    text = json.dumps({'head': head, 'base': base, 'title': title, 'body': body, 'draft': not ready})
    return _run(['api', '-X', 'POST', f'repos/{repo}/pulls', '--input', '-', '--jq', '.html_url'], stdin=text).strip()


def approve(repo, pr, commit=None):
    """Approves pull request PR as the login of the CLI; the service refuses the author's own. With
    COMMIT, the approval is of that commit, the one the person saw, and is refused when the pull
    request moved since: an approval of an older commit still counts for its head on the service."""
    if commit:
        head = _run(['api', f'repos/{repo}/pulls/{int(pr)}', '--jq', '.head.sha']).strip()
        if head != commit:
            raise ForgeError(f'#{int(pr)} has new commits since the page showed it ({head[:12]}): look at them first')
    _run(['api', '-X', 'POST', f'repos/{repo}/pulls/{int(pr)}/reviews', '-f', 'event=APPROVE',
          *(['-f', f'commit_id={commit}'] if commit else [])])


def review(repo, pr, body):
    """Posts BODY on pull request PR as one review that comments: it neither approves nor asks for
    changes, which stay a person's act (review-peer-change)."""
    text = json.dumps({'event': 'COMMENT', 'body': body})
    _run(['api', '-X', 'POST', f'repos/{repo}/pulls/{int(pr)}/reviews', '--input', '-'], stdin=text)


def opened(repo, pr, known=None):
    """The date pull request PR was last opened for review, YYYY-MM-DD: created, or later reopened or
    taken out of draft, so that an old draft is not late on the day it asks (B-036); today while it is
    a draft, which waits for nobody (S3 audit). KNOWN, a row of open_prs, saves asking for the pull
    request itself."""
    if known:
        draft, created = str(known['draft']).lower(), known['opened']
    else:
        draft, created = _run(['api', f'repos/{repo}/pulls/{int(pr)}', '--jq', r'"\(.draft) \(.created_at)"']).split()
    if draft == 'true':
        return datetime.date.today().isoformat()
    events = _run(['api', f'repos/{repo}/issues/{int(pr)}/events', '--paginate', '--jq',
                   '.[] | select(.event == "ready_for_review" or .event == "reopened") | .created_at']).split()
    return max([created, *events])[:10]


def agent(repo, pr):
    """The agent the description of pull request PR names in its `Agent:` line (CONTRIBUTING.md), or ''."""
    body = _run(['api', f'repos/{repo}/pulls/{int(pr)}', '--jq', '.body // ""'])
    found = re.search(r'^Agent:[ \t]*(\S.*?)\s*$', body, re.M)
    return found[1][:60] if found else ''


def merged(repo, since):
    """The pull requests merged since the day SINCE (YYYY-MM-DD), in one search, newest first: number,
    title, created and merged (times), and agent (the `Agent:` line of the description, or '')."""
    jq = '.items[] | {number, title, created: .created_at, merged: .pull_request.merged_at, body: (.body // "")}'
    out = _run(['api', '-X', 'GET', 'search/issues', '-f', f'q=repo:{repo} is:pr is:merged merged:>={since}',
                '-f', 'per_page=100', '--paginate', '--jq', jq])
    rows = []
    for line in out.splitlines():
        if line.strip():
            row = json.loads(line)
            found = re.search(r'^Agent:[ \t]*(\S.*?)\s*$', row.pop('body') or '', re.M)
            rows.append({**row, 'agent': found[1][:60] if found else ''})
    return rows


def failures(repo, sha, most=50):
    """The pull request merged as commit SHA: (number, agent, the names of the checks that failed on
    any of its first MOST commits), or None when SHA merged no pull request. A check that failed and
    then passed counts: what repeats is the mistake, not the last state (S-061)."""
    found = _run(['api', f'repos/{repo}/commits/{sha}/pulls', '--jq',
                  '[.[] | select(.merged_at != null)][0] | select(. != null) | {number, body: (.body // "")}'])
    if not found.strip():
        return None
    pr = json.loads(found)
    agent_line = re.search(r'^Agent:[ \t]*(\S.*?)\s*$', pr['body'], re.M)
    commits = _run(['api', f'repos/{repo}/pulls/{int(pr["number"])}/commits', '--paginate', '--jq', '.[].sha']).split()
    names = set()
    for commit in commits[:most]:
        names |= set(_run(['api', f'repos/{repo}/commits/{commit}/check-runs', '--paginate', '--jq',
                           '.check_runs[] | select(.conclusion == "failure") | .name']).splitlines())
    return pr['number'], (agent_line[1][:60].replace('\t', ' ') if agent_line else ''), sorted(n for n in names if n.strip())


def open_prs(repo, base):
    """The open pull requests into the branch BASE: number, title, url (its page on the service),
    author, opened (YYYY-MM-DD), draft, head (the name of its branch), sha (its last commit) and own
    (that branch is in this repository, not in a fork)."""
    jq = ('.[] | {number, title, url: .html_url, author: .user.login, opened: .created_at[:10], draft, '
          'head: .head.ref, sha: .head.sha, own: (.head.repo.full_name == .base.repo.full_name)}')
    out = _run(['api', '-X', 'GET', f'repos/{repo}/pulls', '-f', 'state=open', '-f', f'base={base}',
                '-f', 'per_page=100', '--paginate', '--jq', jq])
    return [json.loads(line) for line in out.splitlines() if line.strip()]


def files(repo, pr):
    """The paths pull request PR changes."""
    out = _run(['api', f'repos/{repo}/pulls/{int(pr)}/files', '--paginate', '--jq', '.[].filename'])
    return [line for line in out.splitlines() if line]


def label(repo, pr, name, on=True):
    """Puts the label NAME on pull request PR, or takes it off; the service creates a label it lacks."""
    if on:
        _run(['api', '-X', 'POST', f'repos/{repo}/issues/{int(pr)}/labels', '-f', f'labels[]={name}'])
    elif name in _run(['api', f'repos/{repo}/issues/{int(pr)}/labels', '--jq', '.[].name']).splitlines():
        _run(['api', '-X', 'DELETE', f'repos/{repo}/issues/{int(pr)}/labels/{name}'])


def approved(reviews):
    """The logins whose latest review approves, from reviews in the order they were given."""
    state = {}
    for r in reviews:
        # A comment leaves the earlier verdict standing; a request for changes or a dismissal ends an approval.
        if r.get('state') in ('APPROVED', 'CHANGES_REQUESTED', 'DISMISSED'):
            state[(r.get('user') or {}).get('login')] = r['state']
    return sorted(login for login, s in state.items() if login and s == 'APPROVED')


def approvals(repo, pr):
    """Who approves pull request PR now."""
    out = _run(['api', f'repos/{repo}/pulls/{int(pr)}/reviews', '--paginate', '--jq', '.[]'])
    return approved(json.loads(line) for line in out.splitlines() if line.strip())


def has_secret(repo, name):
    return any(line.split('\t')[0] == name for line in _run(['secret', 'list', '--repo', repo]).splitlines())


def set_secret(repo, name, value):
    _run(['secret', 'set', name, '--repo', repo], stdin=value)


def ruleset(name, checks, approvals_needed=0, team=False):
    """The protection of the default branch, as a GitHub ruleset. TEAM, two collaborators or more:
    nobody bypasses the approval of another person, and that approval stands in for the code owner's.
    The required checks are in a ruleset of their own (checks_ruleset): a bypass covers every rule
    of its ruleset, so the admin who may merge a pull request that waits for the owner would also
    merge one whose checks are red. CHECKS is kept for the callers; this ruleset holds none."""
    return {
        'name': name,
        'target': 'branch',
        'enforcement': 'active',
        'conditions': {'ref_name': {'include': ['~DEFAULT_BRANCH'], 'exclude': []}},
        # Alone, the owner cannot approve their own pull request: the admins
        # may merge one that waits for them, through the pull request only.
        'bypass_actors': [] if team else [{'actor_id': 5, 'actor_type': 'RepositoryRole', 'bypass_mode': 'pull_request'}],
        'rules': [
            {'type': 'deletion'},
            {'type': 'non_fast_forward'},
            {'type': 'pull_request', 'parameters': {
                'required_approving_review_count': approvals_needed,
                # .github/ and the review's judge wait for their owner. In a team
                # the deputy is their second owner (D-049): otherwise a pull
                # request could rewrite the workflow of its own Agreement check.
                'require_code_owner_review': True,
                # In a team, an approval holds for the commits it saw: a later
                # push asks for it again, so main only takes what was agreed.
                'dismiss_stale_reviews_on_push': team,
                'require_last_push_approval': team,
                'required_review_thread_resolution': False}},
        ],
    }


def checks_name(name):
    """The name of the ruleset of the required checks, beside the ruleset NAME."""
    return f'{name} checks'


def checks_ruleset(name, checks, team=False):
    """The required checks of the default branch, in a ruleset that nobody bypasses. TEAM: the branch
    must also be up to date with it."""
    return {
        'name': checks_name(name),
        'target': 'branch',
        'enforcement': 'active',
        'conditions': {'ref_name': {'include': ['~DEFAULT_BRANCH'], 'exclude': []}},
        'bypass_actors': [],
        'rules': [
            {'type': 'required_status_checks', 'parameters': {
                'strict_required_status_checks_policy': team,
                # Only GitHub Actions satisfies them: a status of the same name
                # that anyone with write access posts does not.
                'required_status_checks': [{'context': c, 'integration_id': GITHUB_ACTIONS} for c in checks]}},
        ],
    }


DATA_RULESET = 'coop-kit: kit-data'


def data_ruleset(org=True):
    """The protection of the branch kit-data, which the record job of checks.yml writes. ORG, a
    repository of an organization: only GitHub Actions, and the admins who push it once after
    records.py migrate, change it. GitHub takes an app as a bypass only there, so a personal
    repository gets what needs no bypass: nobody deletes or rewrites the branch, and a commit
    someone adds stays in its history."""
    return {
        'name': DATA_RULESET,
        'target': 'branch',
        'enforcement': 'active',
        'conditions': {'ref_name': {'include': ['refs/heads/kit-data'], 'exclude': []}},
        'bypass_actors': [{'actor_id': GITHUB_ACTIONS, 'actor_type': 'Integration', 'bypass_mode': 'always'},
                          {'actor_id': 5, 'actor_type': 'RepositoryRole', 'bypass_mode': 'always'}] if org else [],
        'rules': ([{'type': 'creation'}, {'type': 'update'}] if org else [])
                 + [{'type': 'deletion'}, {'type': 'non_fast_forward'}],
    }


def save(repo, body):
    """Writes the ruleset BODY, found by its name; 'created' or 'updated'."""
    found = _run(['api', f'repos/{repo}/rulesets?includes_parents=false',
                  '--jq', f'.[] | select(.name == {json.dumps(body["name"])}) | .id']).split()
    if found:
        _run(['api', '-X', 'PUT', f'repos/{repo}/rulesets/{int(found[0])}', '--input', '-'], stdin=json.dumps(body))
        return 'updated'
    _run(['api', '-X', 'POST', f'repos/{repo}/rulesets', '--input', '-'], stdin=json.dumps(body))
    return 'created'


# A squash or a merge commit on main takes the title and the description of the pull request.
MERGE_MESSAGES = {'squash_merge_commit_title': 'PR_TITLE', 'squash_merge_commit_message': 'PR_BODY',
                  'merge_commit_title': 'PR_TITLE', 'merge_commit_message': 'PR_BODY'}


def protect(repo, name, checks, approvals_needed=0, team=False):
    """Writes the protection NAME of the default branch, its required checks, the messages of a
    merge (MERGE_MESSAGES) and the protection of kit-data; what happened to the first ('created'
    or 'updated'), and a note for each of the others that was refused (B-041)."""
    if checks:      # first: main without its checks, even for a moment, would let a red change merge
        save(repo, checks_ruleset(name, checks, team))
    action = save(repo, ruleset(name, checks, approvals_needed, team))
    try:            # S-093: the commit on main carries the title and the description (scripts/history.py)
        _run(['api', '-X', 'PATCH', f'repos/{repo}', '--input', '-'], stdin=json.dumps(MERGE_MESSAGES))
    except ForgeError as e:
        action += f'; merge messages not set: {e}'
    try:
        save(repo, data_ruleset(_run(['api', f'repos/{repo}', '--jq', '.owner.type']).strip() == 'Organization'))
    except ForgeError as e:
        return f'{action}; kit-data not protected: {e}'
    return action


# GitLab, through `glab api` (S-054). A merge request's iid is the number
# of its pull request; notes are its comments.

def _gl(path, method='GET', body=None):
    """The JSON answer of GitLab to METHOD PATH, with BODY as JSON on standard input."""
    args = ['api', '-X', method, path]
    if body is not None:
        args += ['-H', 'Content-Type: application/json', '--input', '-']
    out = _run(args, stdin=None if body is None else json.dumps(body), cli='glab')
    return json.loads(out) if out.strip() else None


def _gl_all(path, most=None):
    """Every item of the list at PATH, a page of 100 at a time, or the first MOST."""
    items, page = [], 1
    while True:
        part = _gl(f'{path}{"&" if "?" in path else "?"}per_page=100&page={page}')
        items += part
        if len(part) < 100 or (most and len(items) >= most):
            return items[:most] if most else items
        page += 1


def _gl_project(repo):
    return 'projects/' + urllib.parse.quote(repo, safe='')


def _gl_mr(repo, pr):
    return f'{_gl_project(repo)}/merge_requests/{int(pr)}'


def _gl_bots(repo, cache={}):
    """Whether a note's author is the CI: the account `ci_account` of docs/team.toml names, or a
    bot of this project's access token, which setup-gitlab.sh makes where the plan has them and the
    CI posts with. Anyone can name a user like a bot, so the bot is asked for too."""
    named = _team().get('ci_account')

    def check(author):
        if named and author.get('username') == named:
            return True
        key = (repo, author.get('id'))
        if key not in cache:
            pid = _gl(_gl_project(repo))['id']
            cache[key] = (str(author.get('username', '')).startswith(f'project_{pid}_bot')
                          and bool(_gl(f'users/{int(author["id"])}').get('bot')))
        return cache[key]
    return check


def _gitlab_repo_here():
    path = _remote()[1]
    if not path:
        raise ForgeError('no repository found here; give it with --repo group/name')
    return path


def _gitlab_login():
    return _gl('user')['username']


def _gitlab_prs(repo, count=10):
    out = _gl(f'{_gl_project(repo)}/merge_requests?order_by=updated_at&sort=desc&per_page={int(count)}')
    return [{'number': m['iid'], 'title': m['title'],
             'state': {'opened': 'open', 'locked': 'open'}.get(m['state'], m['state']),
             'date': (m.get('merged_at') or m['updated_at'])[:10], 'url': m['web_url']} for m in out]


def _gl_ci_notes(repo, pr, marker):
    ci = _gl_bots(repo)
    return [n for n in _gl_all(f'{_gl_mr(repo, pr)}/notes?sort=asc')
            if not n.get('system') and n['body'].startswith(marker) and ci(n['author'])]


def _gitlab_ci_comments(repo, pr, marker):
    return ''.join(n['body'] + '\n' for n in _gl_ci_notes(repo, pr, marker))


def _gitlab_comment(repo, pr, marker, body, create=True):
    found = _gl_ci_notes(repo, pr, marker)
    if found:
        _gl(f'{_gl_mr(repo, pr)}/notes/{int(found[0]["id"])}', 'PUT', {'body': f'{marker}\n{body}'})
        return 'updated'
    if not create:
        return ''
    _gl(f'{_gl_mr(repo, pr)}/notes', 'POST', {'body': f'{marker}\n{body}'})
    return 'created'


def _gitlab_draft(repo, head, base, title, body, ready=False):
    return _gl(f'{_gl_project(repo)}/merge_requests', 'POST', {
        'source_branch': head, 'target_branch': base, 'description': body,
        'title': title if ready else f'Draft: {title}'})['web_url']


def _gitlab_approve(repo, pr, commit=None):
    if commit:
        head = _gl(_gl_mr(repo, pr))['sha']
        if head != commit:
            raise ForgeError(f'!{int(pr)} has new commits since the page showed it ({head[:12]}): look at them first')
    _gl(f'{_gl_mr(repo, pr)}/approve', 'POST', {'sha': commit} if commit else {})


def _gitlab_review(repo, pr, body):
    _gl(f'{_gl_mr(repo, pr)}/notes', 'POST', {'body': body})


def _gitlab_opened(repo, pr, known=None):
    if known:
        draft, created = known['draft'], known['opened']
    else:
        mr = _gl(_gl_mr(repo, pr))
        draft, created = mr.get('draft'), mr['created_at']
    if draft:
        return datetime.date.today().isoformat()
    events = [n['created_at'] for n in _gl_all(f'{_gl_mr(repo, pr)}/notes?sort=asc') if n.get('system')
              and (n['body'] == 'reopened' or n['body'].startswith('marked this merge request as **ready**'))]
    return max([created, *events])[:10]


def _gitlab_agent(repo, pr):
    found = re.search(r'^Agent:[ \t]*(\S.*?)\s*$', _gl(_gl_mr(repo, pr)).get('description') or '', re.M)
    return found[1][:60] if found else ''


def _gitlab_merged(repo, since):
    rows = []
    for m in _gl_all(f'{_gl_project(repo)}/merge_requests?state=merged&order_by=updated_at&updated_after={since}T00:00:00Z'):
        if (m.get('merged_at') or '')[:10] >= since:
            found = re.search(r'^Agent:[ \t]*(\S.*?)\s*$', m.get('description') or '', re.M)
            rows.append({'number': m['iid'], 'title': m['title'], 'created': m['created_at'],
                         'merged': m['merged_at'], 'agent': found[1][:60] if found else ''})
    return sorted(rows, key=lambda r: r['merged'], reverse=True)


def _gitlab_failures(repo, sha, most=50):
    found = [m for m in _gl(f'{_gl_project(repo)}/repository/commits/{sha}/merge_requests') if m['state'] == 'merged']
    if not found:
        return None
    mr = found[0]
    agent_line = re.search(r'^Agent:[ \t]*(\S.*?)\s*$', mr.get('description') or '', re.M)
    names = set()
    # Each pipeline of the merge request, the newest MOST: a job that failed and then passed counts.
    for pipeline in _gl_all(f'{_gl_mr(repo, mr["iid"])}/pipelines', most):
        names |= {j['name'] for j in _gl_all(f'{_gl_project(repo)}/pipelines/{int(pipeline["id"])}/jobs?scope[]=failed')
                  if not j.get('allow_failure')}
    return mr['iid'], (agent_line[1][:60].replace('\t', ' ') if agent_line else ''), sorted(n for n in names if n.strip())


def _gitlab_open_prs(repo, base):
    return [{'number': m['iid'], 'title': m['title'], 'url': m['web_url'], 'author': m['author']['username'],
             'opened': m['created_at'][:10], 'draft': bool(m.get('draft')), 'head': m['source_branch'],
             'sha': m['sha'], 'own': m['source_project_id'] == m['target_project_id']}
            for m in _gl_all(f'{_gl_project(repo)}/merge_requests?state=opened&target_branch={urllib.parse.quote(base)}')]


def _gitlab_files(repo, pr):
    return [d['new_path'] for d in _gl_all(f'{_gl_mr(repo, pr)}/diffs')]


def _gitlab_label(repo, pr, name, on=True):
    _gl(_gl_mr(repo, pr), 'PUT', {('add_labels' if on else 'remove_labels'): name})


def _gitlab_approvals(repo, pr):
    return sorted(a['user']['username'] for a in _gl(f'{_gl_mr(repo, pr)}/approvals').get('approved_by') or [])


GITLAB_SCOPE = 'coop-kit'      # the environment of the jobs that get the secrets


def _gitlab_has_secret(repo, name):
    try:
        _gl(f'{_gl_project(repo)}/variables/{urllib.parse.quote(name)}?filter[environment_scope]={GITLAB_SCOPE}')
    except ForgeError as e:
        if '404' in str(e):
            return False
        raise
    return True


def _gitlab_set_secret(repo, name, value):
    # Masked, so that a job's log hides it, and only for the jobs of the environment coop-kit,
    # which run the base branch's scripts. Not protected, since the merge request pipelines
    # that review need it; so a merge request that runs its own .gitlab-ci.yml can read it,
    # which the CI file kept in another project prevents (gitlab_ci_project).
    body = {'value': value, 'masked': True, 'protected': False, 'environment_scope': GITLAB_SCOPE}
    if _gitlab_has_secret(repo, name):
        _gl(f'{_gl_project(repo)}/variables/{urllib.parse.quote(name)}?filter[environment_scope]={GITLAB_SCOPE}',
            'PUT', body)
    else:
        _gl(f'{_gl_project(repo)}/variables', 'POST', {'key': name, **body})


def _gl_protect_branch(repo, branch, push, merge):
    """Protects BRANCH, replacing its protection; 'created' or 'updated'."""
    path = f'{_gl_project(repo)}/protected_branches'
    action = 'updated' if any(b['name'] == branch for b in _gl_all(path)) else 'created'
    if action == 'updated':
        _gl(f'{path}/{urllib.parse.quote(branch, safe="")}', 'DELETE')
    _gl(path, 'POST', {'name': branch, 'push_access_level': push, 'merge_access_level': merge,
                       'allow_force_push': False, 'code_owner_approval_required': True})
    return action


def _gitlab_protect(repo, name, checks, approvals_needed=0, team=False):
    """No push to the default branch, merged by developers once its pipeline passed and its
    threads are resolved; in a team, only when up to date with it. GitLab holds the whole
    pipeline, so CHECKS are not named one by one. The approval rule and the code owners need
    GitLab Premium: on Free the note says so, and the Agreement job holds the merge."""
    project = _gl(_gl_project(repo))
    _gl(_gl_project(repo), 'PUT', {'only_allow_merge_if_pipeline_succeeds': True,
                                   'only_allow_merge_if_all_discussions_are_resolved': True,
                                   **({'merge_method': 'rebase_merge'} if team else {})})
    action = _gl_protect_branch(repo, project['default_branch'], 0, 30)
    notes = []
    if approvals_needed:
        try:
            rules = _gl(f'{_gl_project(repo)}/approval_rules')
            body = {'name': name, 'approvals_required': approvals_needed}
            old = next((r for r in rules if r['name'] == name), None)
            if old:
                _gl(f'{_gl_project(repo)}/approval_rules/{int(old["id"])}', 'PUT', body)
            else:
                _gl(f'{_gl_project(repo)}/approval_rules', 'POST', body)
            _gl(f'{_gl_project(repo)}/approvals', 'POST', {'reset_approvals_on_push': team})
        except ForgeError as e:
            notes.append(f'approvals not required by GitLab ({e}): the Agreement job holds the merge')
    try:
        _gl_protect_branch(repo, 'kit-data', 30, 0)      # the CI's token pushes it, with the Developer role
    except ForgeError as e:
        notes.append(f'kit-data not protected: {e}')
    return '; '.join([action, *notes])


# What only GitLab needs from setup-gitlab.sh: the CI's token, the CI file
# kept in another project (Free plan), and the schedule of the dashboard.

def gitlab_ci_token(repo, token=None):
    """Saves the token the CI posts and records with as COOP_KIT_TOKEN: TOKEN, of an account the
    leader chose, or else a new project access token (Developer, a year, so that it cannot change the
    project's settings nor its protection), which GitLab.com gives
    only on a paid plan. The login of the token's account; the token never leaves memory."""
    if token is None:
        expires = (datetime.date.today() + datetime.timedelta(days=364)).isoformat()
        made = _gl(f'{_gl_project(repo)}/access_tokens', 'POST', {
            'name': 'coop-kit CI', 'scopes': ['api', 'write_repository'], 'access_level': 30, 'expires_at': expires})
        token, login = made['token'], _gl(f'users/{int(made["user_id"])}')['username']
    else:
        login = json.loads(_run(['api', 'user'], cli='glab', env={'GITLAB_TOKEN': token}))['username']
    _gitlab_set_secret(repo, 'COOP_KIT_TOKEN', token)
    return login


def gitlab_ci_project(repo, keeper, text):
    """Points the CI of REPO at .gitlab-ci.yml in the project KEEPER, which only the leader changes,
    so that a merge request cannot rewrite its own checks (AC-6); writes TEXT there when the file is
    missing. 'created' or 'kept' for the file."""
    path = f'{_gl_project(keeper)}/repository/files/.gitlab-ci.yml'
    branch = _gl(_gl_project(keeper))['default_branch']
    try:
        _gl(f'{path}?ref={urllib.parse.quote(branch)}')
        action = 'kept'
    except ForgeError as e:
        if '404' not in str(e):
            raise
        _gl(path, 'POST', {'branch': branch, 'content': text, 'commit_message': f'The CI of {repo} (coop-kit)'})
        action = 'created'
    _gl(_gl_project(repo), 'PUT', {'ci_config_path': f'.gitlab-ci.yml@{keeper}'})
    return action


def gitlab_schedule(repo, cron='17 9 * * 1-5'):
    """The weekday pipeline that publishes the dashboard (B-041); 'created' or 'kept'."""
    name = 'coop-kit: dashboard'
    if any(s['description'] == name for s in _gl_all(f'{_gl_project(repo)}/pipeline_schedules')):
        return 'kept'
    branch = _gl(_gl_project(repo))['default_branch']
    _gl(f'{_gl_project(repo)}/pipeline_schedules', 'POST',
        {'description': name, 'ref': branch, 'cron': cron, 'cron_timezone': 'UTC', 'active': True})
    return 'created'


# Gitea, through its REST API (S-055), which follows GitHub's in most paths.

GITEA_CI = -2          # the id of the user the token of Gitea Actions acts as (gitea-actions)
GITEA_WIP = ('WIP:', '[WIP]')


def _gt(path, method='GET', body=None):
    """The JSON answer of the Gitea API to METHOD PATH, with BODY as JSON."""
    token = os.environ.get('GITEA_TOKEN')
    if not token:
        raise ForgeError('GITEA_TOKEN is not set: the Gitea API needs a token (docs/kit.md)')
    base = os.environ.get('GITEA_URL') or f'https://{_remote()[0]}'
    request = urllib.request.Request(f'{base.rstrip("/")}/api/v1/{path}', method=method,
                                     data=None if body is None else json.dumps(body).encode(),
                                     headers={'Authorization': f'token {token}', 'Content-Type': 'application/json',
                                              'Accept': 'application/json'})
    try:
        with urllib.request.urlopen(request, timeout=60) as answer:
            out = answer.read()
    except urllib.error.HTTPError as e:
        raise ForgeError(f'{e.code} {e.read().decode(errors="replace")[:300]}') from e
    except (urllib.error.URLError, OSError) as e:
        raise ForgeError(f'Gitea did not answer: {e}') from e
    return json.loads(out) if out.strip() else None


def _gt_all(path, most=None):
    items, page = [], 1
    while True:
        part = _gt(f'{path}{"&" if "?" in path else "?"}limit=50&page={page}')
        items += part
        if len(part) < 50 or (most and len(items) >= most):
            return items[:most] if most else items
        page += 1


def _gt_draft(pr):
    return bool(pr.get('draft')) or pr['title'].upper().startswith(GITEA_WIP)


def _gitea_repo_here():
    path = _remote()[1]
    if not re.fullmatch(r'[^/]+/[^/]+', path):
        raise ForgeError('no repository found here; give it with --repo owner/name')
    return path


def _gitea_login():
    return _gt('user')['login']


def _gitea_prs(repo, count=10):
    return [{'number': p['number'], 'title': p['title'], 'state': 'merged' if p.get('merged') else p['state'],
             'date': (p.get('merged_at') or p['updated_at'])[:10], 'url': p['html_url']}
            for p in _gt(f'repos/{repo}/pulls?state=all&sort=recentupdate&limit={int(count)}')]


def _gt_ci_comments(repo, pr, marker):
    # Only the account of Gitea Actions counts: its id is negative, which no person's is.
    return [c for c in _gt_all(f'repos/{repo}/issues/{int(pr)}/comments')
            if (c.get('user') or {}).get('id') == GITEA_CI and c['body'].startswith(marker)]


def _gitea_ci_comments(repo, pr, marker):
    return ''.join(c['body'] + '\n' for c in _gt_ci_comments(repo, pr, marker))


def _gitea_comment(repo, pr, marker, body, create=True):
    found = _gt_ci_comments(repo, pr, marker)
    if found:
        _gt(f'repos/{repo}/issues/comments/{int(found[0]["id"])}', 'PATCH', {'body': f'{marker}\n{body}'})
        return 'updated'
    if not create:
        return ''
    _gt(f'repos/{repo}/issues/{int(pr)}/comments', 'POST', {'body': f'{marker}\n{body}'})
    return 'created'


def _gitea_draft(repo, head, base, title, body, ready=False):
    return _gt(f'repos/{repo}/pulls', 'POST', {'head': head, 'base': base, 'body': body,
                                               'title': title if ready else f'WIP: {title}'})['html_url']


def _gitea_approve(repo, pr, commit=None):
    if commit:
        head = _gt(f'repos/{repo}/pulls/{int(pr)}')['head']['sha']
        if head != commit:
            raise ForgeError(f'#{int(pr)} has new commits since the page showed it ({head[:12]}): look at them first')
    _gt(f'repos/{repo}/pulls/{int(pr)}/reviews', 'POST',
        {'event': 'APPROVED', 'body': '', **({'commit_id': commit} if commit else {})})


def _gitea_review(repo, pr, body):
    _gt(f'repos/{repo}/pulls/{int(pr)}/reviews', 'POST', {'event': 'COMMENT', 'body': body})


def _gitea_opened(repo, pr, known=None):
    if known:
        draft, created = known['draft'], known['opened']
    else:
        p = _gt(f'repos/{repo}/pulls/{int(pr)}')
        draft, created = _gt_draft(p), p['created_at']
    if draft:
        return datetime.date.today().isoformat()
    events = [e['created_at'] for e in _gt_all(f'repos/{repo}/issues/{int(pr)}/timeline')
              if e.get('type') == 'reopen' or (e.get('type') == 'change_title'
                                               and (e.get('old_title') or '').upper().startswith(GITEA_WIP)
                                               and not (e.get('new_title') or '').upper().startswith(GITEA_WIP))]
    return max([created, *events])[:10]


def _gitea_agent(repo, pr):
    found = re.search(r'^Agent:[ \t]*(\S.*?)\s*$', _gt(f'repos/{repo}/pulls/{int(pr)}').get('body') or '', re.M)
    return found[1][:60] if found else ''


def _gitea_merged(repo, since):
    rows, page = [], 1
    while True:
        part = _gt(f'repos/{repo}/pulls?state=closed&sort=recentupdate&limit=50&page={page}')
        for p in part:
            if p.get('merged') and (p.get('merged_at') or '')[:10] >= since:
                found = re.search(r'^Agent:[ \t]*(\S.*?)\s*$', p.get('body') or '', re.M)
                rows.append({'number': p['number'], 'title': p['title'], 'created': p['created_at'],
                             'merged': p['merged_at'], 'agent': found[1][:60] if found else ''})
        # Newest update first, and a pull request is updated when it merges: older ones merged before SINCE.
        if len(part) < 50 or part[-1]['updated_at'][:10] < since:
            return sorted(rows, key=lambda r: r['merged'], reverse=True)
        page += 1


def _gitea_failures(repo, sha, most=50):
    try:
        pr = _gt(f'repos/{repo}/commits/{sha}/pull')
    except ForgeError as e:
        if str(e).startswith('404'):
            return None
        raise
    if not pr or not pr.get('merged'):
        return None
    agent_line = re.search(r'^Agent:[ \t]*(\S.*?)\s*$', pr.get('body') or '', re.M)
    names = set()
    for commit in _gt_all(f'repos/{repo}/pulls/{int(pr["number"])}/commits', most):
        names |= {s['context'] for s in _gt_all(f'repos/{repo}/commits/{commit["sha"]}/statuses')
                  if s.get('status') in ('failure', 'error')}
    return pr['number'], (agent_line[1][:60].replace('\t', ' ') if agent_line else ''), sorted(n for n in names if n.strip())


def _gitea_open_prs(repo, base):
    return [{'number': p['number'], 'title': p['title'], 'url': p['html_url'], 'author': p['user']['login'],
             'opened': p['created_at'][:10], 'draft': _gt_draft(p), 'head': p['head']['ref'], 'sha': p['head']['sha'],
             'own': (p['head'].get('repo') or {}).get('full_name') == (p['base'].get('repo') or {}).get('full_name')}
            for p in _gt_all(f'repos/{repo}/pulls?state=open') if p['base']['ref'] == base]


def _gitea_files(repo, pr):
    return [f['filename'] for f in _gt_all(f'repos/{repo}/pulls/{int(pr)}/files')]


def _gitea_label(repo, pr, name, on=True):
    found = next((x['id'] for x in _gt_all(f'repos/{repo}/labels') if x['name'] == name), None)
    if on:
        if found is None:
            found = _gt(f'repos/{repo}/labels', 'POST', {'name': name, 'color': '#e4e669'})['id']
        _gt(f'repos/{repo}/issues/{int(pr)}/labels', 'POST', {'labels': [found]})
    elif found is not None and found in [x['id'] for x in _gt(f'repos/{repo}/issues/{int(pr)}/labels')]:
        _gt(f'repos/{repo}/issues/{int(pr)}/labels/{int(found)}', 'DELETE')


def _gitea_approvals(repo, pr):
    names = {'APPROVED': 'APPROVED', 'REQUEST_CHANGES': 'CHANGES_REQUESTED'}
    return approved({'user': r.get('user'), 'state': 'DISMISSED' if r.get('dismissed') else names.get(r.get('state'))}
                    for r in _gt_all(f'repos/{repo}/pulls/{int(pr)}/reviews'))


def _gitea_has_secret(repo, name):
    # Gitea keeps the names of secrets in capitals.
    return any(s['name'].upper() == name.upper() for s in _gt_all(f'repos/{repo}/actions/secrets'))


def _gitea_set_secret(repo, name, value):
    _gt(f'repos/{repo}/actions/secrets/{urllib.parse.quote(name)}', 'PUT', {'data': value})


def _gt_rule(repo, body):
    """Writes the branch protection BODY, found by its rule name; 'created' or 'updated'."""
    if any(r.get('rule_name') == body['rule_name'] for r in _gt(f'repos/{repo}/branch_protections')):
        _gt(f'repos/{repo}/branch_protections/{urllib.parse.quote(body["rule_name"], safe="")}', 'PATCH', body)
        return 'updated'
    _gt(f'repos/{repo}/branch_protections', 'POST', body)
    return 'created'


def _gitea_protect(repo, name, checks, approvals_needed=0, team=False):
    """No push to the default branch; CHECKS (status contexts, which may hold globs) and
    APPROVALS_NEEDED hold the merge; in a team the branch must be up to date, a new push
    dismisses an approval and an admin cannot merge around them. kit-data can be pushed, but
    Gitea refuses to delete it or rewrite it."""
    branch = _gt(f'repos/{repo}')['default_branch']
    action = _gt_rule(repo, {
        'rule_name': branch, 'branch_name': branch, 'enable_push': False,
        'enable_status_check': bool(checks), 'status_check_contexts': list(checks),
        'required_approvals': approvals_needed, 'block_on_rejected_reviews': True,
        'dismiss_stale_approvals': team, 'block_on_outdated_branch': team, 'block_admin_merge_override': team})
    try:
        _gt_rule(repo, {'rule_name': 'kit-data', 'branch_name': 'kit-data', 'enable_push': True})
    except ForgeError as e:
        return f'{action}; kit-data not protected: {e}'
    return action


# The scripts call forge.NAME: in a project on GitLab or Gitea, NAME is its version.
OPERATIONS = ('repo_here', 'login', 'prs', 'ci_comments', 'comment', 'draft', 'approve', 'review', 'opened',
              'agent', 'merged', 'failures', 'open_prs', 'files', 'label', 'approvals', 'has_secret',
              'set_secret', 'protect')
SERVICE = service()
if SERVICE != 'github':
    globals().update({op: globals()[f'_{SERVICE}_{op}'] for op in OPERATIONS})


def commit_id(text):
    """TEXT when it is the full id of a commit, for argparse."""
    if not re.fullmatch(r'[0-9a-f]{40}', text):
        raise argparse.ArgumentTypeError(f'{text[:50]!r} is not the full id of a commit')
    return text


def main(argv):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('--repo')
    sub = p.add_subparsers(dest='cmd', required=True)
    sub.add_parser('service')
    sub.add_parser('repo')
    sub.add_parser('login')
    sub.add_parser('prs')
    a = sub.add_parser('approvals')
    a.add_argument('pr', type=int)
    v = sub.add_parser('approve')
    v.add_argument('pr', type=int)
    v.add_argument('--commit', type=commit_id)
    sub.add_parser('review').add_argument('pr', type=int)
    sub.add_parser('failures').add_argument('sha')
    s = sub.add_parser('secret')
    s.add_argument('name')
    s.add_argument('--set', action='store_true')
    t = sub.add_parser('ci-token')
    t.add_argument('--set', action='store_true')
    sub.add_parser('ci-project').add_argument('keeper')
    sub.add_parser('schedule')
    r = sub.add_parser('protect')
    r.add_argument('name')
    r.add_argument('--check', action='append', default=[])
    r.add_argument('--approvals', type=int, default=0)
    r.add_argument('--team', action='store_true')
    args = p.parse_args(argv)
    try:
        if args.cmd in ('login', 'service'):
            print(login() if args.cmd == 'login' else SERVICE)
            return 0
        repo = args.repo or repo_here()
        if args.cmd == 'repo':
            print(repo)
        elif args.cmd == 'prs':
            print(json.dumps(prs(repo), indent=1))
        elif args.cmd == 'approvals':
            print('\n'.join(approvals(repo, args.pr)))
        elif args.cmd == 'approve':
            approve(repo, args.pr, args.commit)
            print(f'#{args.pr} approved')
        elif args.cmd == 'failures':
            found = failures(repo, args.sha)
            today = datetime.date.today().isoformat()
            # One row per check that failed: date, pull request, agent, check (failures.tsv of kit-data).
            for name in (found[2] if found else []):
                print('\t'.join([today, str(found[0]), found[1] or '-', name.replace('\t', ' ')]))
        elif args.cmd == 'review':
            body = sys.stdin.read()
            if not body.strip():
                print('forge.py: the review is empty; give it on standard input', file=sys.stderr)
                return 1
            review(repo, args.pr, body)
            print(f'The review is on #{args.pr}')
        elif args.cmd in ('ci-token', 'ci-project', 'schedule') and SERVICE != 'gitlab':
            print(f'forge.py: {args.cmd} is for GitLab; this project is on {SERVICE}', file=sys.stderr)
            return 1
        elif args.cmd == 'ci-token':
            print(gitlab_ci_token(repo, sys.stdin.read().strip() if args.set else None))
        elif args.cmd == 'ci-project':
            print(gitlab_ci_project(repo, args.keeper, pathlib.Path('.gitlab-ci.yml').read_text(encoding='utf-8')))
        elif args.cmd == 'schedule':
            print(gitlab_schedule(repo))
        elif args.cmd == 'secret' and args.set:
            set_secret(repo, args.name, sys.stdin.read())
        elif args.cmd == 'secret':
            return 0 if has_secret(repo, args.name) else 1
        else:
            print(protect(repo, args.name, args.check, args.approvals, args.team))
    except ForgeError as e:
        print(f'forge.py: {e}', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
