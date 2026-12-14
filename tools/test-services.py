#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Project Kit Co-op contributors
# SPDX-License-Identifier: MIT
"""Runs every operation of scripts/forge.py on a fake GitLab (a fake `glab`)
and a fake Gitea (a local HTTP server), and checks each answer against what
the GitHub version answers for the same pull request (S-054, S-055, AC-2).

Usage: tools/test-services.py TEMPLATE_SCRIPTS WORK_DIR

tools/test-kit.sh runs it. It stops at the first failure and names it.
"""
import datetime
import http.server
import importlib
import json
import os
import pathlib
import subprocess
import sys
import threading
import urllib.parse

SCRIPTS, WORK = pathlib.Path(sys.argv[1]).resolve(), pathlib.Path(sys.argv[2]).resolve()
TODAY = datetime.date.today().isoformat()


def fail(what):
    print(f'FAILED: {what}', file=sys.stderr)
    sys.exit(1)


def same(got, want, what):
    if got != want:
        fail(f'{what}: got {got!r}, wanted {want!r}')


def project(name, remote, toml=''):
    """A repository with REMOTE as origin and a team file, made the current folder."""
    top = WORK / name
    (top / 'docs').mkdir(parents=True)
    (top / 'docs' / 'team.toml').write_text(f'leader = "ana"\n{toml}')
    subprocess.run(['git', 'init', '-q', str(top)], check=True)
    subprocess.run(['git', '-C', str(top), 'remote', 'add', 'origin', remote], check=True)
    os.chdir(top)


def load():
    """forge.py, loaded again in the current folder so that it picks the service there."""
    sys.modules.pop('forge', None)
    sys.path.insert(0, str(SCRIPTS))
    try:
        return importlib.import_module('forge')
    finally:
        sys.path.pop(0)


# --- The choice of the service (AC-1) ----------------------------------------

for name, remote, toml, want in [
        ('gh', 'git@github.com:ana/demo.git', '', 'github'),
        ('gl', 'https://gitlab.com/team/sub/demo.git', '', 'gitlab'),
        ('gl-self', 'ssh://git@gitlab.example.org:2222/team/demo.git', '', 'gitlab'),
        ('gt-unnamed', 'https://git.example.org/ana/demo.git', '', 'github'),
        ('gt', 'https://git.example.org/ana/demo.git', 'service = "gitea"\n', 'gitea'),
        ('gl-named', 'https://code.example.org/ana/demo.git', 'service = "gitlab"\n', 'gitlab')]:
    project(name, remote, toml)
    forge = load()
    same(forge.SERVICE, want, f'the service of {remote} with {toml.strip() or "no service"}')
print('ok: the service comes from team.toml, then the remote')

# --- GitLab, through a fake glab ---------------------------------------------

BOT = {'id': 90, 'username': 'project_7_bot_ab12'}
FAKER = {'id': 91, 'username': 'project_7_bot_fake'}       # a person who named themselves like the bot
MR = {'iid': 5, 'title': 'Add login', 'state': 'opened', 'draft': False, 'created_at': '2026-12-01T10:00:00Z',
      'updated_at': '2026-12-02T10:00:00Z', 'merged_at': None, 'web_url': 'https://gitlab.com/team/sub/demo/-/merge_requests/5',
      'author': {'username': 'bia'}, 'source_branch': 'item/s-001', 'sha': 'a' * 40,
      'source_project_id': 7, 'target_project_id': 7, 'description': 'Requested-by: ana\nAgent: Claude Code\n'}
MERGED = {**MR, 'iid': 4, 'state': 'merged', 'merged_at': '2026-12-03T10:00:00Z', 'updated_at': '2026-12-03T10:00:00Z'}
P = 'projects/team%2Fsub%2Fdemo'
GITLAB = {
    'GET user': {'username': 'ana'},
    f'GET {P}': {'id': 7, 'default_branch': 'main'},
    'GET users/90': {'id': 90, 'bot': True},
    'GET users/91': {'id': 91, 'bot': False},
    f'GET {P}/merge_requests?order_by=updated_at&sort=desc&per_page=10': [MR, MERGED],
    f'GET {P}/merge_requests/5/notes?sort=asc': [
        {'id': 1, 'system': False, 'body': '<!-- mark -->\nold', 'author': FAKER},
        {'id': 2, 'system': False, 'body': '<!-- mark -->\nreal', 'author': BOT},
        {'id': 3, 'system': True, 'body': 'marked this merge request as **ready**', 'created_at': '2026-12-04T09:00:00Z',
         'author': {'id': 1, 'username': 'bia'}}],
    f'PUT {P}/merge_requests/5/notes/2': {},
    f'POST {P}/merge_requests/5/notes': {},
    f'POST {P}/merge_requests': {'web_url': 'https://gitlab.com/team/sub/demo/-/merge_requests/6'},
    f'GET {P}/merge_requests/5': MR,
    f'POST {P}/merge_requests/5/approve': {},
    f'GET {P}/merge_requests?state=merged&order_by=updated_at&updated_after=2026-12-01T00:00:00Z': [MERGED],
    f'GET {P}/repository/commits/{"b" * 40}/merge_requests': [MERGED],
    f'GET {P}/merge_requests/4/pipelines': [{'id': 11}, {'id': 12}],
    f'GET {P}/pipelines/11/jobs?scope[]=failed': [{'name': 'rules', 'allow_failure': False},
                                                  {'name': 'optional', 'allow_failure': True}],
    f'GET {P}/pipelines/12/jobs?scope[]=failed': [],
    f'GET {P}/merge_requests?state=opened&target_branch=main': [MR],
    f'GET {P}/merge_requests/5/diffs': [{'new_path': 'src/a.py'}, {'new_path': 'docs/b.md'}],
    f'PUT {P}/merge_requests/5': {},
    f'GET {P}/merge_requests/5/approvals': {'approved_by': [{'user': {'username': 'carla'}}]},
    f'GET {P}/variables/CLAUDE_CODE_OAUTH_TOKEN?filter[environment_scope]=coop-kit': {'key': 'CLAUDE_CODE_OAUTH_TOKEN'},
    f'PUT {P}/variables/CLAUDE_CODE_OAUTH_TOKEN?filter[environment_scope]=coop-kit': {},
    f'POST {P}/variables': {},
    f'PUT {P}': {},
    f'GET {P}/protected_branches': [{'name': 'main'}],
    f'DELETE {P}/protected_branches/main': None,
    f'POST {P}/protected_branches': {},
    f'GET {P}/approval_rules': '403 Forbidden',
    # setup-gitlab.sh on the Free plan: no project access token, the token of an account instead.
    f'POST {P}/access_tokens': '403 Forbidden - project access tokens need a paid plan',
    'GET user?as=glpa': {'username': 'demo-ci'},
    f'GET {P}/variables/COOP_KIT_TOKEN?filter[environment_scope]=coop-kit': '404 Not Found',
    'GET projects/team%2Fci': {'id': 8, 'default_branch': 'main'},
    'GET projects/team%2Fci/repository/files/.gitlab-ci.yml?ref=main': '404 Not Found',
    'POST projects/team%2Fci/repository/files/.gitlab-ci.yml': {},
    f'GET {P}/pipeline_schedules': [],
    f'POST {P}/pipeline_schedules': {},
}
fake = WORK / 'glab'
fake.mkdir()
(fake / 'answers.json').write_text(json.dumps(GITLAB))
(fake / 'glab').write_text(f'''#!{sys.executable}
# A fake glab: `api -X METHOD PATH`, answered from answers.json; each call and its body are logged.
import json, os, re, sys
args = sys.argv[1:]
if args[:2] == ['auth', 'status']:
    sys.exit(0)
assert args[:2] == ['api', '-X'] or args == ['api', 'user'], args
if args == ['api', 'user']:
    args = ['api', '-X', 'GET', 'user' + ('?as=' + os.environ['GITLAB_TOKEN'][:4] if 'GITLAB_TOKEN' in os.environ else '')]
method, path = args[2], re.sub(r'[?&]per_page=100&page=1$', '', args[3])
body = sys.stdin.read() if '--input' in args else ''
with open({str(fake / 'calls.log')!r}, 'a') as log:
    log.write(json.dumps([method, path, body, ' '.join(args)]) + '\\n')
if re.search(r'page=[2-9]', args[3]):
    print('[]'); sys.exit(0)
answers = json.load(open({str(fake / 'answers.json')!r}))
key = f'{{method}} {{path}}'
if key not in answers:
    print(f'404 Not Found: {{key}}', file=sys.stderr); sys.exit(1)
if isinstance(answers[key], str):
    print(answers[key], file=sys.stderr); sys.exit(1)
if answers[key] is not None:
    print(json.dumps(answers[key]))
''')
(fake / 'glab').chmod(0o755)
os.environ['PATH'] = f'{fake}:{os.environ["PATH"]}'


def calls(folder):
    return [json.loads(line) for line in (folder / 'calls.log').read_text().splitlines()]


project('gitlab', 'git@gitlab.com:team/sub/demo.git')
forge = load()
repo = forge.repo_here()
same(repo, 'team/sub/demo', 'GitLab: repo_here')
same(forge.login(), 'ana', 'GitLab: login')
same(forge.prs(repo), [{'number': 5, 'title': 'Add login', 'state': 'open', 'date': '2026-12-02', 'url': MR['web_url']},
                       {'number': 4, 'title': 'Add login', 'state': 'merged', 'date': '2026-12-03', 'url': MR['web_url']}],
     'GitLab: prs')
same(forge.ci_comments(repo, 5, '<!-- mark -->'), '<!-- mark -->\nreal\n', 'GitLab: only the bot of the project is the CI')
same(forge.comment(repo, 5, '<!-- mark -->', 'new'), 'updated', 'GitLab: comment updates the CI note')
same(calls(fake)[-1][:3], ['PUT', f'{P}/merge_requests/5/notes/2', json.dumps({'body': '<!-- mark -->\nnew'})],
     'GitLab: the note updated')
same(forge.comment(repo, 5, '<!-- other -->', 'x', create=False), '', 'GitLab: comment without create')
same(forge.draft(repo, 'item/s-002', 'main', 'Claim', 'body'), 'https://gitlab.com/team/sub/demo/-/merge_requests/6',
     'GitLab: draft')
same(json.loads(calls(fake)[-1][2])['title'], 'Draft: Claim', 'GitLab: a draft is marked as one')
forge.approve(repo, 5, 'a' * 40)
same(calls(fake)[-1][:3], ['POST', f'{P}/merge_requests/5/approve', json.dumps({'sha': 'a' * 40})], 'GitLab: approve at SHA')
try:
    forge.approve(repo, 5, 'c' * 40)
    fail('GitLab: an approval of a commit that is not the head was sent')
except forge.ForgeError as e:
    same('new commits' in str(e), True, 'GitLab: approve refuses a moved head')
forge.review(repo, 5, 'looks fine')
same(calls(fake)[-1][1], f'{P}/merge_requests/5/notes', 'GitLab: review is a note')
same(forge.opened(repo, 5), '2026-12-04', 'GitLab: opened counts the day it was marked ready')
same(forge.agent(repo, 5), 'Claude Code', 'GitLab: agent')
same([(r['number'], r['agent']) for r in forge.merged(repo, '2026-12-01')], [(4, 'Claude Code')], 'GitLab: merged')
same(forge.failures(repo, 'b' * 40), (4, 'Claude Code', ['rules']), 'GitLab: failures, without the jobs allowed to fail')
same(forge.open_prs(repo, 'main'), [{'number': 5, 'title': 'Add login', 'url': MR['web_url'], 'author': 'bia',
                                     'opened': '2026-12-01', 'draft': False, 'head': 'item/s-001', 'sha': 'a' * 40,
                                     'own': True}], 'GitLab: open_prs')
same(forge.files(repo, 5), ['src/a.py', 'docs/b.md'], 'GitLab: files')
forge.label(repo, 5, 'needs-sync', on=False)
same(calls(fake)[-1][2], json.dumps({'remove_labels': 'needs-sync'}), 'GitLab: label off')
same(forge.approvals(repo, 5), ['carla'], 'GitLab: approvals')
same(forge.has_secret(repo, 'CLAUDE_CODE_OAUTH_TOKEN'), True, 'GitLab: has_secret')
same(forge.has_secret(repo, 'OTHER'), False, 'GitLab: has_secret of a missing one')
forge.set_secret(repo, 'CLAUDE_CODE_OAUTH_TOKEN', 'sk-ant-oat01-secret')
same(any('sk-ant' in c[3] for c in calls(fake)), False, 'GitLab: a secret on a command line')
same(json.loads(calls(fake)[-1][2]), {'value': 'sk-ant-oat01-secret', 'masked': True, 'protected': False,
                                  'environment_scope': 'coop-kit'}, 'GitLab: the secret is masked, for the jobs of coop-kit')
out = forge.protect(repo, 'coop-kit: main', ['rules'], approvals_needed=1, team=True)
same(out.startswith('updated; approvals not required by GitLab'), True, f'GitLab: protect on Free says so ({out})')
pushed = [json.loads(c[2]) for c in calls(fake) if c[:2] == ['POST', f'{P}/protected_branches']]
same([(b['name'], b['push_access_level']) for b in pushed], [('main', 0), ('kit-data', 30)], 'GitLab: protected branches')
same(json.loads(next(c[2] for c in calls(fake) if c[:2] == ['PUT', P]))['merge_method'], 'rebase_merge',
     'GitLab: a team merges only up to date')
# On a paid plan the CI's token is a project access token with the Developer role, so that a
# pipeline holding it cannot change the protection.
seen, real = [], (forge._gl, forge._gitlab_set_secret)
forge._gl = lambda path, method='GET', body=None: seen.append(body) or (
    {'token': 'glpat-x', 'user_id': 9} if path.endswith('/access_tokens') else {'username': 'project_7_bot'})
forge._gitlab_set_secret = lambda *a: None
same((forge.gitlab_ci_token(repo), seen[0]['access_level']), ('project_7_bot', 30), 'GitLab: the CI token is a Developer')
forge._gl, forge._gitlab_set_secret = real
# ci_account of team.toml names the CI's account where the plan gives no project bot.
(pathlib.Path('docs') / 'team.toml').write_text('leader = "ana"\nci_account = "project_7_bot_fake"\n')
forge = load()
same(forge.ci_comments(repo, 5, '<!-- mark -->'), '<!-- mark -->\nold\n<!-- mark -->\nreal\n', 'GitLab: ci_account is the CI')
print('ok: every operation on GitLab')

# setup-gitlab.sh, on the Free plan, with the team of the project the kit's test made.
(pathlib.Path('docs') / 'team.toml').write_text((SCRIPTS.parent / 'docs' / 'team.toml').read_text())
pathlib.Path('.gitlab-ci.yml').write_text('# the CI\n')
done = subprocess.run([str(SCRIPTS / 'setup-gitlab.sh'), '--dir', '.', '--ci-project', 'team/ci'], capture_output=True, text=True,
                      stdin=subprocess.DEVNULL, env={**os.environ, 'COOP_KIT_TOKEN': 'glpat-secret-token'})
said = done.stdout + done.stderr
for words in ['Project: team/sub/demo', 'Secret COOP_KIT_TOKEN: saved, as demo-ci', 'ci_account = "demo-ci"',
              'Secret CLAUDE_CODE_OAUTH_TOKEN: already set, kept', 'Protection of main: updated',
              'CI: read from .gitlab-ci.yml@team/ci (created there)', 'Schedule of the dashboard, weekdays at 09:17 UTC: created',
              'Done.']:
    same(words in said, True, f'setup-gitlab.sh says "{words}": {said}')
same(any('glpat' in c[3] for c in calls(fake)), False, 'GitLab: the CI token on a command line')
saved = [json.loads(c[2]) for c in calls(fake) if c[:2] == ['POST', f'{P}/variables']]
same(saved[-1]['key'], 'COOP_KIT_TOKEN', 'setup-gitlab.sh saves the CI token')
same(json.loads(next(c[2] for c in calls(fake) if c[1] == 'projects/team%2Fci/repository/files/.gitlab-ci.yml'
                     and c[0] == 'POST'))['content'], '# the CI\n', 'setup-gitlab.sh copies the CI file')
same(json.loads([c[2] for c in calls(fake) if c[:2] == ['PUT', P]][-1]), {'ci_config_path': '.gitlab-ci.yml@team/ci'},
     'setup-gitlab.sh points the CI at the copy')
print('ok: setup-gitlab.sh')

# --- Gitea, through a fake server --------------------------------------------

PR = {'number': 5, 'title': 'Add login', 'state': 'open', 'merged': False, 'created_at': '2026-12-01T10:00:00Z',
      'updated_at': '2026-12-02T10:00:00Z', 'merged_at': None, 'html_url': 'https://git.example.org/ana/demo/pulls/5',
      'user': {'login': 'bia'}, 'head': {'ref': 'item/s-001', 'sha': 'a' * 40, 'repo': {'full_name': 'ana/demo'}},
      'base': {'ref': 'main', 'repo': {'full_name': 'ana/demo'}}, 'body': 'Agent: Codex\n'}
DONE = {**PR, 'number': 4, 'state': 'closed', 'merged': True, 'merged_at': '2026-12-03T10:00:00Z',
        'updated_at': '2026-12-03T10:00:00Z'}
R = 'repos/ana/demo'
GITEA = {
    'GET user': {'login': 'ana'},
    f'GET {R}/pulls?state=all&sort=recentupdate&limit=10': [PR, DONE],
    f'GET {R}/issues/5/comments': [{'id': 1, 'body': '<!-- mark -->\nold', 'user': {'id': 3, 'login': 'gitea-actions'}},
                                   {'id': 2, 'body': '<!-- mark -->\nreal', 'user': {'id': -2, 'login': 'gitea-actions'}}],
    f'PATCH {R}/issues/comments/2': {},
    f'POST {R}/issues/5/comments': {},
    f'POST {R}/pulls': {'html_url': 'https://git.example.org/ana/demo/pulls/6'},
    f'GET {R}/pulls/5': PR,
    f'POST {R}/pulls/5/reviews': {},
    f'GET {R}/issues/5/timeline': [{'type': 'change_title', 'old_title': 'WIP: Add login', 'new_title': 'Add login',
                                    'created_at': '2026-12-04T09:00:00Z'}],
    f'GET {R}/pulls?state=closed&sort=recentupdate': [DONE],
    f'GET {R}/commits/{"b" * 40}/pull': DONE,
    f'GET {R}/pulls/4/commits': [{'sha': 'c' * 40}, {'sha': 'd' * 40}],
    f'GET {R}/commits/{"c" * 40}/statuses': [{'context': 'Checks / rules (pull_request)', 'status': 'failure'}],
    f'GET {R}/commits/{"d" * 40}/statuses': [{'context': 'Checks / rules (pull_request)', 'status': 'success'}],
    f'GET {R}/pulls?state=open': [PR, {**PR, 'number': 7, 'base': {'ref': 'other', 'repo': {'full_name': 'ana/demo'}}}],
    f'GET {R}/pulls/5/files': [{'filename': 'src/a.py'}],
    f'GET {R}/labels': [{'id': 8, 'name': 'needs-sync'}],
    f'GET {R}/issues/5/labels': [{'id': 8, 'name': 'needs-sync'}],
    f'DELETE {R}/issues/5/labels/8': None,
    f'GET {R}/pulls/5/reviews': [{'user': {'login': 'carla'}, 'state': 'APPROVED'},
                                 {'user': {'login': 'davi'}, 'state': 'APPROVED', 'dismissed': True},
                                 {'user': {'login': 'eva'}, 'state': 'APPROVED'},
                                 {'user': {'login': 'eva'}, 'state': 'REQUEST_CHANGES'}],
    f'GET {R}/actions/secrets': [{'name': 'CLAUDE_CODE_OAUTH_TOKEN'}],
    f'PUT {R}/actions/secrets/CLAUDE_CODE_OAUTH_TOKEN': None,
    f'GET {R}': {'default_branch': 'main'},
    f'GET {R}/branch_protections': [{'rule_name': 'main'}],
    f'PATCH {R}/branch_protections/main': {},
    f'POST {R}/branch_protections': {},
}
log = []


class Gitea(http.server.BaseHTTPRequestHandler):
    def answer(self):
        if self.headers.get('Authorization') != 'token gitea-test-token':
            self.send_response(401)
            self.end_headers()
            return
        url = urllib.parse.urlsplit(self.path)
        query = '&'.join(q for q in url.query.split('&') if q and not q.startswith(('limit=50', 'page=')))
        page = dict(urllib.parse.parse_qsl(url.query)).get('page', '1')
        key = f'{self.command} {url.path.removeprefix("/api/v1/")}' + (f'?{query}' if query else '')
        length = int(self.headers.get('Content-Length') or 0)
        log.append((self.command, key.split(' ', 1)[1], self.rfile.read(length).decode()))
        body = json.dumps([] if page != '1' else GITEA.get(key)).encode() if key in GITEA else b'{"message": "not found"}'
        self.send_response(200 if key in GITEA else 404)
        self.end_headers()
        self.wfile.write(body if GITEA.get(key) is not None or page != '1' else b'')

    do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = answer

    def log_message(self, *_):
        pass


server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Gitea)
threading.Thread(target=server.serve_forever, daemon=True).start()
os.environ['GITEA_URL'] = f'http://127.0.0.1:{server.server_address[1]}'

project('gitea', 'https://git.example.org/ana/demo.git', 'service = "gitea"\n')
forge = load()
try:
    forge.login()
    fail('Gitea: a call went without GITEA_TOKEN')
except forge.ForgeError as e:
    same('GITEA_TOKEN' in str(e), True, 'Gitea: the missing token is named')
os.environ['GITEA_TOKEN'] = 'gitea-test-token'
repo = forge.repo_here()
same(repo, 'ana/demo', 'Gitea: repo_here')
same(forge.login(), 'ana', 'Gitea: login')
same([(p['number'], p['state']) for p in forge.prs(repo)], [(5, 'open'), (4, 'merged')], 'Gitea: prs')
same(forge.ci_comments(repo, 5, '<!-- mark -->'), '<!-- mark -->\nreal\n', 'Gitea: only Gitea Actions is the CI')
same(forge.comment(repo, 5, '<!-- mark -->', 'new'), 'updated', 'Gitea: comment')
same(log[-1][:2], ('PATCH', f'{R}/issues/comments/2'), 'Gitea: the comment updated')
same(forge.draft(repo, 'item/s-002', 'main', 'Claim', 'body'), 'https://git.example.org/ana/demo/pulls/6', 'Gitea: draft')
same(json.loads(log[-1][2])['title'], 'WIP: Claim', 'Gitea: a draft is marked as one')
forge.approve(repo, 5, 'a' * 40)
same(json.loads(log[-1][2]), {'event': 'APPROVED', 'body': '', 'commit_id': 'a' * 40}, 'Gitea: approve at SHA')
forge.review(repo, 5, 'fine')
same(json.loads(log[-1][2])['event'], 'COMMENT', 'Gitea: review only comments')
same(forge.opened(repo, 5), '2026-12-04', 'Gitea: opened counts the day WIP came off')
same(forge.agent(repo, 5), 'Codex', 'Gitea: agent')
same([r['number'] for r in forge.merged(repo, '2026-12-01')], [4], 'Gitea: merged')
same(forge.failures(repo, 'b' * 40), (4, 'Codex', ['Checks / rules (pull_request)']), 'Gitea: failures')
same([p['number'] for p in forge.open_prs(repo, 'main')], [5], 'Gitea: open_prs of one base')
same(forge.files(repo, 5), ['src/a.py'], 'Gitea: files')
forge.label(repo, 5, 'needs-sync', on=False)
same(log[-1][:2], ('DELETE', f'{R}/issues/5/labels/8'), 'Gitea: label off')
same(forge.approvals(repo, 5), ['carla'], 'Gitea: approvals without the dismissed and the changes asked')
same(forge.has_secret(repo, 'claude_code_oauth_token'), True, 'Gitea: has_secret')
forge.set_secret(repo, 'CLAUDE_CODE_OAUTH_TOKEN', 'sk-ant-oat01-secret')
same(json.loads(log[-1][2]), {'data': 'sk-ant-oat01-secret'}, 'Gitea: set_secret')
same(forge.protect(repo, 'coop-kit: main', ['Checks / *'], 1, team=True), 'updated', 'Gitea: protect')
rule = json.loads(next(b for m, p, b in log if (m, p) == ('PATCH', f'{R}/branch_protections/main')))
same((rule['enable_push'], rule['required_approvals'], rule['status_check_contexts'], rule['block_on_outdated_branch']),
     (False, 1, ['Checks / *'], True), 'Gitea: the protection of main')
same(json.loads(log[-1][2])['rule_name'], 'kit-data', 'Gitea: kit-data protected')
print('ok: every operation on Gitea')

# setup-gitea.sh, with the team of the project the kit's test made.
(pathlib.Path('docs') / 'team.toml').write_text(
    'service = "gitea"\n' + (SCRIPTS.parent / 'docs' / 'team.toml').read_text())
pathlib.Path('.gitea/workflows').mkdir(parents=True)
done = subprocess.run([str(SCRIPTS / 'setup-gitea.sh'), '--dir', '.'], capture_output=True, text=True,
                      stdin=subprocess.DEVNULL)
said = done.stdout + done.stderr
for words in ['Repository: ana/demo', 'Secret CLAUDE_CODE_OAUTH_TOKEN: already set, kept', 'Protection of main: updated',
              'cannot be deleted or rewritten', 'Done.']:
    same(words in said, True, f'setup-gitea.sh says "{words}": {said}')
rule = json.loads([b for m, p, b in log if (m, p) == ('PATCH', f'{R}/branch_protections/main')][-1])
same(rule['status_check_contexts'], ['Checks / Backlog, dashboard, pages, records and licences (pull_request)',
                                     'Agreement / Agreement (pull_request_target)', 'Review / Review (pull_request_target)'],
     'setup-gitea.sh: the checks of main')
print('ok: setup-gitea.sh')

# scripts/review-ci.sh, the review of GitLab and Gitea, on a change with a fake claude.
review = WORK / 'review-ci'
review.mkdir()
for f in ('scripts', '.opencodereview', 'AGENTS.md', 'docs'):
    subprocess.run(['cp', '-R', str(SCRIPTS.parent / f), str(review / f)], check=True)
(review / 'docs' / 'team.toml').write_text('service = "gitea"\n' + (review / 'docs' / 'team.toml').read_text())
os.chdir(review)
git = lambda *a: subprocess.run(['git', *a], check=True, capture_output=True, text=True).stdout
git('init', '-q', '-b', 'main')
git('remote', 'add', 'origin', 'https://git.example.org/ana/demo.git')
git('add', '-A')
git('commit', '-qm', 'Start')
git('update-ref', 'refs/remotes/origin/main', 'HEAD')
git('worktree', 'add', '-q', '--detach', str(WORK / 'review-base'), 'origin/main')
git('checkout', '-qb', 'item/s-001')
pathlib.Path('app.py').write_text('print("hello")\n')
# A pull request that commits .review as links out of the checkout: no write may follow them.
outside = WORK / 'outside.txt'
outside.write_text('kept\n')
pathlib.Path('.review').mkdir()
for name in ('commits.txt', 'change.diff', 'plan.json'):
    (pathlib.Path('.review') / name).symlink_to(outside)
git('add', '-f', 'app.py', '.review')
git('commit', '-qm', 'Add the app')
fakes = WORK / 'claude-bin'
fakes.mkdir()
(fakes / 'claude').write_text(f'''#!{sys.executable}
# A fake claude: read-only, without a token of the CI, answering with what the plan lists.
import json, os, sys
args = ' '.join(sys.argv[1:])
assert "Read(./**),Grep,Glob" in args and 'Read(./.git/**)' in args and '--json-schema' in args, args
leaked = [v for v in ('GITEA_TOKEN', 'GITLAB_TOKEN', 'COOP_KIT_TOKEN', 'CI_JOB_TOKEN') if v in os.environ]
assert not leaked, leaked
# Only the user's settings, from an empty home: no hook of the checkout runs.
assert '--setting-sources user' in args and os.listdir(os.environ['HOME']) == [], args
prompt = sys.stdin.read()
assert 'pull request #5 of ana/demo' in prompt, prompt[:200]
plan = json.load(open('.review/plan.json'))
files = [f['path'] for f in plan['preview']['reviewable_files']]
print(json.dumps({{'structured_output': {{'summary': 'Fine.', 'coverage': {{'reviewed': files, 'skipped': []}},
                                         'findings': [], 'behavior_changes': []}}}}))
''')
(fakes / 'claude').chmod(0o755)
(fakes / 'npm').write_text('#!/bin/sh\nexit 1\n')
(fakes / 'npm').chmod(0o755)
before = len(log)
done = subprocess.run(['bash', str(SCRIPTS / 'review-ci.sh')], capture_output=True, text=True, env={
    **os.environ, 'PATH': f'{fakes}:{os.environ["PATH"]}', 'BASE': 'main', 'DEFAULT': 'main', 'PR': '5', 'REPO': 'ana/demo',
    'COMMIT': git('rev-parse', 'HEAD').strip(), 'BASE_TREE': str(WORK / 'review-base'),
    'CLAUDE_CODE_OAUTH_TOKEN': 'sk-ant-oat01-review', 'CLAUDE_CODE_VERSION': '0'})
same(done.returncode, 0, f'review-ci.sh: {done.stdout}{done.stderr}')
posted = [json.loads(b)['body'] for m, p, b in log[before:] if (m, p) == ('POST', f'{R}/issues/5/comments')]
same(len(posted) == 1 and posted[0].startswith('<!-- automatic-review -->\n'), True, f'review-ci.sh posts one review: {posted}')
same('sk-ant' in posted[0], False, 'review-ci.sh: a secret in the comment')
same(outside.read_text(), 'kept\n', 'review-ci.sh: a link committed in .review was followed')
server.shutdown()
print('ok: review-ci.sh')
