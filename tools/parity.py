#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Project Kit Co-op contributors
# SPDX-License-Identifier: MIT
"""Checks the guarantees of docs/parity.md on a real repository of one
service, and writes that service's column (S-056, AC-10).

Usage: tools/parity.py PROJECT [--write]

PROJECT is a clone of a project made with the kit, on GitHub, GitLab or
Gitea, set up with its setup script and with at least one pull request
merged after it. The script runs that project's scripts/forge.py, signed in
as the leader (gh, glab, or GITEA_TOKEN), and only reads: it changes
nothing on the service. It prints each guarantee with what it found;
with --write it also puts the result and today's date in the service's
column of docs/parity.md.
"""
import datetime
import importlib
import json
import os
import pathlib
import re
import subprocess
import sys

KIT = pathlib.Path(__file__).resolve().parent.parent
PAGE = KIT / 'docs' / 'parity.md'
COLUMNS = {'github': 'GitHub', 'gitlab': 'GitLab', 'gitea': 'Gitea'}
GUARANTEES = ['no-push', 'checks', 'agreement', 'own-checks', 'review', 'record', 'dashboard']


def load(project):
    """The project's forge.py, loaded in the project so that it picks the project's service."""
    os.chdir(project)
    sys.path.insert(0, str(project / 'scripts'))
    return importlib.import_module('forge')


def github(forge, repo):
    rules = json.loads(forge._run(['api', f'repos/{repo}/rulesets?includes_parents=false']))
    kinds = {}
    for name in ('coop-kit: main', 'coop-kit: main checks'):    # the required checks have a ruleset of their own
        found = next((r for r in rules if r['name'] == name), None)
        full = json.loads(forge._run(['api', f'repos/{repo}/rulesets/{found["id"]}'])) if found else {'rules': []}
        kinds.update({r['type']: r.get('parameters', {}) for r in full['rules']})
    checks = [c['context'] for c in kinds.get('required_status_checks', {}).get('required_status_checks', [])]
    pages = subprocess.run(['gh', 'api', f'repos/{repo}/pages', '--jq', '.html_url'], capture_output=True, text=True)
    return {
        'no-push': ('pull_request' in kinds, 'ruleset coop-kit: main, pull requests only'),
        'checks': (bool(checks), f'required checks: {", ".join(checks) or "none"}'),
        'agreement': ('Agreement' in checks, 'Agreement is a required check'),
        'own-checks': (kinds.get('pull_request', {}).get('require_code_owner_review') is True,
                       'code owners hold a change to .github/'),
        'dashboard': (pages.returncode == 0, pages.stdout.strip() or 'GitHub Pages not on'),
    }


def gitlab(forge, repo):
    project = forge._gl(forge._gl_project(repo))
    branches = {b['name']: b for b in forge._gl_all(f'{forge._gl_project(repo)}/protected_branches')}
    main = branches.get(project['default_branch'], {})
    push = [a['access_level'] for a in main.get('push_access_levels', [])]
    config = project.get('ci_config_path') or ''
    pages = project.get('pages_access_level', 'disabled') != 'disabled'
    return {
        'no-push': (bool(main) and push == [0], f'{project["default_branch"]} protected, push: {push or "-"}'),
        'checks': (project.get('only_allow_merge_if_pipeline_succeeds') is True, 'pipelines must succeed'),
        'agreement': (project.get('only_allow_merge_if_pipeline_succeeds') is True, 'the Agreement job of the pipeline'),
        'own-checks': ('@' in config, f'CI file: {config or ".gitlab-ci.yml of the merge request"}'),
        'dashboard': (pages, f'GitLab Pages: {project.get("pages_access_level", "-")}'),
    }


def gitea(forge, repo):
    branch = forge._gt(f'repos/{repo}')['default_branch']
    rule = next((r for r in forge._gt(f'repos/{repo}/branch_protections') if r.get('rule_name') == branch), {})
    checks = rule.get('status_check_contexts') or []
    target = [c for c in checks if c.endswith('(pull_request_target)')]
    return {
        'no-push': (rule.get('enable_push') is False, f'{branch} protected, push: {rule.get("enable_push", "-")}'),
        'checks': (bool(rule.get('enable_status_check')) and bool(checks), f'required checks: {", ".join(checks) or "none"}'),
        'agreement': (any(c.startswith('Agreement /') for c in checks), 'Agreement is a required check'),
        'own-checks': (len(target) >= 2, 'Agreement and Review on pull_request_target'),
        'dashboard': (None, 'the artifact "dashboard" of a run: look at the last run of Dashboard'),
    }


def common(forge, repo):
    """What every service answers the same way: the review's comment, and the record on kit-data."""
    reviewed = next((p['number'] for p in forge.prs(repo, 20)
                     if forge.ci_comments(repo, p['number'], '<!-- automatic-review -->').strip()), None)
    data = subprocess.run(['git', 'ls-remote', '--exit-code', 'origin', 'refs/heads/kit-data'], capture_output=True)
    return {
        'review': (reviewed is not None, f'the comment of the CI on #{reviewed}' if reviewed else
                   'no comment of the CI on the last 20 pull requests'),
        'record': (data.returncode == 0, 'kit-data is on the remote' if data.returncode == 0 else 'no kit-data'),
    }


def write(service, found, today):
    """Puts each result in the service's column of the table of docs/parity.md."""
    lines = PAGE.read_text(encoding='utf-8').splitlines()
    head = next(i for i, l in enumerate(lines) if l.startswith('| Guarantee |'))
    column = [c.strip() for c in lines[head].strip('|').split('|')].index(COLUMNS[service])
    for i in range(head + 2, len(lines)):
        if not lines[i].startswith('|'):
            break
        cells = [c.strip() for c in lines[i].strip('|').split('|')]
        key = re.search(r'`([a-z-]+)`', cells[0])
        if key and key[1] in found:
            ok, means = found[key[1]]
            mark = {True: 'yes', False: 'NO', None: 'by hand'}[ok]
            cells[column] = f'{mark}: {means.replace("|", "/")} ({today})'
            lines[i] = '| ' + ' | '.join(cells) + ' |'
    PAGE.write_text('\n'.join(lines) + '\n', encoding='utf-8')


def main(argv):
    if not argv or argv[0] in ('-h', '--help'):
        print(__doc__)
        return 0 if argv else 2
    project = pathlib.Path(argv[0]).resolve()
    forge = load(project)
    repo = forge.repo_here()
    service = forge.SERVICE
    try:
        found = {**{'github': github, 'gitlab': gitlab, 'gitea': gitea}[service](forge, repo), **common(forge, repo)}
    except forge.ForgeError as e:
        print(f'parity.py: {service} refused or did not answer: {e}', file=sys.stderr)
        return 1
    print(f'{COLUMNS[service]}, {repo}:')
    for key in GUARANTEES:
        ok, means = found[key]
        print(f'  {key:11} {"yes" if ok else "by hand" if ok is None else "NO":8} {means}')
    if '--write' in argv:
        write(service, found, datetime.date.today().isoformat())
        print(f'Written in {PAGE.relative_to(KIT)}.')
    return 0 if all(ok is not False for ok, _ in found.values()) else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
