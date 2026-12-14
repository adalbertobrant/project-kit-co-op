#!/usr/bin/env python3
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}
"""The classes of a change, and whether the team agreed to it (docs/team.toml, [agreement]).

Usage:
  scripts/agreement.py classes --base REF [--head REF]     the classes of the change, one a line
  scripts/agreement.py check --base REF --head REF --author LOGIN
                             (--pr N [--repo OWNER/NAME] | --approved A,B)
                                                           whether the approvals hold for each class;
                             [--comment]                   and say it in a comment on the pull request
  scripts/agreement.py notice --base REF --head REF --repo OWNER/NAME --branch NAME
                                                           after a merge: warn the open pull requests
                                                           into NAME whose files the change touched
  scripts/agreement.py synced --base REF --head REF --pr N --repo OWNER/NAME
                                                           take needs-sync off a pull request that has
                                                           the base in its history

A change is classed by what its diff against the base touches, never by
what its author declares:

  scope          a row that enters or leaves the inventory, a changed scope
                 or phase column, a new row of the scope ledger, docs/goals.md
  decision       any change of a decision page but a new assumed one
  assumed        a new decision whose status says assumed
  plan           docs/roadmap.md, the phases and the forecast of the dashboard,
                 an owner of the inventory changed or taken away (who does what)
  architecture   docs/architecture.md, docs/contracts/
  rules          the rules, skills and hooks of the agents, scripts/, the CI,
                 docs/team.toml, docs/review.toml, docs/working-agreements.md,
                 the kit's version (docs/kit.md) and tools (mise.toml, .devcontainer/)
  review_account the field paid_by of docs/team.toml
  dependency     a manifest of dependencies (package.json, pyproject.toml...)

The status of one's own rows, notes of the Second Brain and lessons wait
for nobody. `check` reads the policy from the team file of the folder it
runs in: the CI runs it from a checkout of the base branch, so that a
pull request cannot change its own ruler. With one member every policy
holds and nothing is asked of the service, and nothing is posted.

In a team, `check --comment` keeps one comment on the pull request with
each class, who must agree and the assumed decisions that approving it
confirms (D-019). `notice` runs after a merge that holds a class: each
open pull request that changes one of the same files gets a comment and
the label needs-sync, which `synced` takes off once the branch brought
the base in.
"""
import argparse
import csv
import datetime
import pathlib
import re
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import decisions  # noqa: E402
import forge      # noqa: E402
import team as teams  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent
# Compared case-folded: a checkout on macOS or Windows writes `.Claude/` into `.claude/`.
RULES = tuple(p.casefold() for p in ('AGENTS.md', 'CLAUDE.md', 'GEMINI.md', '.claude/', '.github/', '.opencode/',
                                     '.pi/', '.opencodereview/', 'scripts/', 'docs/team.toml', 'docs/review.toml',
                                     'docs/review.md', 'docs/working-agreements.md', 'docs/kit.md', 'docs/kit.toml',
                                     'mise.toml', '.devcontainer/', '.gitlab-ci.yml', '.gitea/'))
PLAN = ('docs/roadmap.md', 'docs/dashboard/forecast.tsv')
ARCHITECTURE = ('docs/architecture.md', 'docs/contracts/')
MANIFESTS = {'package.json', 'pyproject.toml', 'requirements.txt', 'Pipfile', 'Cargo.toml', 'go.mod', 'Gemfile',
             'pom.xml', 'build.gradle', 'build.gradle.kts', 'composer.json', 'pubspec.yaml', 'mix.exs'}
DECISION = re.compile(r'docs/decisions/D-\d{3,}\.md')
TITLE = re.compile(r'^# D-\d+: (.+)$', re.M)
CHECK_MARK = '<!-- coop-kit: agreement -->'
# The state the check leaves in its comment; classes and since came with D-052, older comments lack them.
STATE = re.compile(r'<!-- missing: ([\w,]*); approved: ([\w,-]*)(?:; classes: ([\w,]*); since: (\d{4}-\d\d-\d\d))? -->')
SYNC_MARK = '<!-- coop-kit: needs-sync -->'
SYNC_LABEL = 'needs-sync'
PAID_BY = re.compile(r'^\s*paid_by\s*=.*$', re.M)


def git(*args):
    done = subprocess.run(['git', '-C', str(ROOT), *args], capture_output=True, text=True)
    if done.returncode:
        sys.exit(f'agreement.py: git {" ".join(args)}: {done.stderr.strip()}')
    return done.stdout


def show(ref, path):
    """The text of PATH at REF, or '' where it does not exist."""
    done = subprocess.run(['git', '-C', str(ROOT), 'show', f'{ref}:{path}'], capture_output=True, text=True)
    return done.stdout if done.returncode == 0 else ''


def rows(text):
    """The rows of a TSV text by their first column, comments left out."""
    lines = [line for line in text.splitlines() if line and not line.startswith('#')]
    return {r[next(iter(r))]: r for r in csv.DictReader(lines, delimiter='\t', quoting=csv.QUOTE_NONE)} if lines else {}


def status(text):
    meta = decisions.META.search(text)
    return meta[2].strip() if meta else ''


def changed(base, head):
    """The merge base of BASE and HEAD, and the paths changed from it to HEAD."""
    since = git('merge-base', base, head).strip()
    # -z: a name with a quote or a line break comes as it is, not quoted out of every prefix.
    return since, list(filter(None, git('diff', '-z', '--name-only', '--no-renames', since, head).split('\0')))


def assumed(base, head):
    """'D-nnn: title' of each decision the change adds as assumed."""
    since, paths = changed(base, head)
    found = []
    for path in paths:
        text = show(head, path) if DECISION.fullmatch(path) and not show(since, path) else ''
        if 'assumed' in status(text).lower():
            title = TITLE.search(text)
            found.append(f'{pathlib.PurePath(path).stem}: {title[1] if title else "(no title)"}')
    return found


def classes(base, head):
    """The classes of the change from the merge base of BASE to HEAD, sorted."""
    since, paths = changed(base, head)
    found = set()
    for path in paths:
        old, new = (lambda p: show(since, p)), (lambda p: show(head, p))
        if path.startswith('docs/inventory/') and path.endswith('.tsv'):
            a, b = rows(old(path)), rows(new(path))
            if a.keys() != b.keys() or any(a[k].get(c) != b[k].get(c) for k in a for c in ('scope', 'phase')):
                found.add('scope')
            # Taking an item that has no owner is the claim (S-016); moving one that has an owner
            # is the distribution of the work (S-064).
            if any(a[k].get('owner') not in (b[k].get('owner'), '-', '', None) for k in a.keys() & b.keys()):
                found.add('plan')
        elif path == 'docs/dashboard/scope.tsv':
            if rows(new(path)).keys() - rows(old(path)).keys():
                found.add('scope')
        elif path == 'docs/dashboard/phases.tsv':
            # A phase that enters, leaves or changes track is the plan; its status and dates, which
            # each set of tasks moves (close-task-set), wait for nobody (B-041).
            a, b = rows(old(path)), rows(new(path))
            if a.keys() != b.keys() or any(a[k].get('track') != b[k].get('track') for k in a):
                found.add('plan')
        elif path == 'docs/goals.md':
            found.add('scope')
        elif path.startswith('docs/decisions/'):
            # A new page is assumed or a decision; any other change, its text included, and any
            # page named outside D-nnn.md (decisions.py would still index it), is a decision.
            after = new(path)
            if DECISION.fullmatch(path) and after and not old(path) and 'assumed' in status(after).lower():
                found.add('assumed')
            else:
                found.add('decision')
        elif path in PLAN:
            found.add('plan')
        elif path.startswith(ARCHITECTURE):
            found.add('architecture')
        elif path.casefold().startswith(RULES):
            found.add('rules')
            if path == 'docs/team.toml' and PAID_BY.findall(old(path)) != PAID_BY.findall(new(path)):
                found.add('review_account')
        if path.rsplit('/', 1)[-1] in MANIFESTS:
            found.add('dependency')
    return sorted(found)


def verdicts(team, found, author, approved, late=False):
    """[(class, holds, who must agree)] for each class found; LATE: the leader is past response_days."""
    policy = team['agreement']
    return [(c, teams.holds(team, policy[c], author, approved, late), teams.describe(team, policy[c], author, late))
            for c in found]


def working_days(since, today):
    """The working days (Monday to Friday) after the date SINCE up to TODAY."""
    return sum((since + datetime.timedelta(d)).weekday() < 5 for d in range(1, (today - since).days + 1))


def walk(*args):
    """(sha, day, subject, classes) of each first-parent commit `git log ARGS` lists that holds a
    class; the history stops where a commit shows no parent, as in a shallow clone (B-039)."""
    for line in git('log', '--first-parent', '--format=%H%x09%P%x09%cs%x09%s', *args).splitlines():
        sha, parents, day, subject = line.split('\t', 3)
        kinds = classes(f'{sha}^', sha) if parents else []
        if kinds:
            yield sha, day, subject, kinds


def agreed(since, head):
    """[(commit, subject, classes, paths)] of the first-parent commits after SINCE up to HEAD that
    hold a class, newest first: what was agreed on a branch such as main."""
    # The 50 newest at most: a session has to start fast.
    return [(sha[:7], subject, kinds, changed(f'{sha}^', sha)[1])
            for sha, _, subject, kinds in walk('-n', '50', f'{since}..{head}')]


def movers(team, missing, author, approved, late=False):
    """Who can move a pull request whose classes MISSING wait: the leader where a policy names
    them, and the others each policy counts who did not approve yet."""
    who = set()
    for c in missing:
        terms = team['agreement'][c].split(' or ')
        if 'leader' in terms and team['leader'] not in (author, *approved):
            who.add(team['leader'])
        if terms != ['leader'] and (late or 'leader' not in terms):
            who.update(h for h in teams.counted(team, team['agreement'][c], author, late) if h not in approved)
    return sorted(who)


def waits(repo, team, today, branch='main'):
    """The open pull requests into BRANCH that wait for agreement, oldest first, as the comment
    of the check left them: number, title, url, author, opened, days, missing and who can move it."""
    found = []
    for pr in forge.open_prs(repo, branch):
        if pr.get('draft'):         # a draft asks nobody yet: a claim opens one (S-016)
            continue
        # The last match: the titles of assumed decisions come before the state and may imitate it.
        state = (STATE.findall(forge.ci_comments(repo, pr['number'], CHECK_MARK)) or [None])[-1]
        missing = [c for c in state[0].split(',') if c in team['agreement']] if state else []
        if not missing:
            continue
        approved = [teams.canon(team, h) for h in state[1].split(',') if h and h != '-']
        pr['author'] = teams.canon(team, pr['author'])
        pr['opened'] = forge.opened(repo, pr['number'], pr)    # reopened or out of draft later (B-036)
        if state[3] and state[3] > pr['opened']:
            pr['opened'] = state[3]                         # a class came later: the clock started again (D-052)
        days = working_days(datetime.date.fromisoformat(pr['opened']), today)
        late = days > team['agreement'].get('response_days', 1)
        found.append({**pr, 'days': days, 'missing': missing,
                      'who': movers(team, missing, pr['author'], approved, late)})
    return sorted(found, key=lambda w: w['opened'])


def waited(repo, since, head='HEAD'):
    """The pull requests merged into HEAD's first-parent history since the date SINCE that held a
    class: number, classes and the working days from their opening to their merge."""
    found = []
    for _, day, subject, kinds in walk(f'--since={since}', head):
        number = re.search(r'#(\d+)', subject)
        if number:
            opened = datetime.date.fromisoformat(forge.opened(repo, number[1]))
            found.append({'number': int(number[1]), 'classes': kinds,
                          'days': working_days(opened, datetime.date.fromisoformat(day))})
    return found


def clock(repo, pr, found, today):
    """The day the leader's response_days start for pull request PR, whose change holds the classes
    FOUND: the day it was opened or left draft, or a later day when a class came that the last comment
    of the check did not hold (D-052). A class taken away does not start it again. With no comment yet,
    the classes come now: a pull request opened with none has no comment until one comes (S4 audit)."""
    last = (STATE.findall(forge.ci_comments(repo, pr, CHECK_MARK)) or [None])[-1]
    if not last:
        return today
    opened = datetime.date.fromisoformat(forge.opened(repo, pr))
    if not last[3]:
        return opened                 # a comment older than D-052
    since = today if set(found) - set(filter(None, last[2].split(','))) else datetime.date.fromisoformat(last[3])
    return max(opened, since)


def report(verdicts_found, titles, advice='', approved=(), since=None):
    """The text of the comment of the check, ending with the state that `waits` and `clock` read."""
    lines = ['**Agreement of the team**', '', '| Class | Who must agree | |', '| --- | --- | --- |']
    lines += [f'| {c} | {who} | {"ok" if ok else "missing"} |' for c, ok, who in verdicts_found]
    if not verdicts_found:
        lines = ['**Agreement of the team**', '', 'No class of this change needs agreement any more.']
    if titles:
        lines += ['', 'Approving this pull request confirms the decisions it assumes (D-019):', '']
        lines += [f'- {t}' for t in titles]
    if advice:
        lines += ['', advice]
    missing = ','.join(c for c, ok, _ in verdicts_found if not ok)
    state = f'missing: {missing}; approved: {",".join(approved) or "-"}'
    if since:
        state += f'; classes: {",".join(c for c, _, _ in verdicts_found)}; since: {since.isoformat()}'
    lines += ['', f'<!-- {state} -->']
    return '\n'.join(lines) + '\n'


def notice(base, head, repo, branch):
    """Warns the open pull requests into BRANCH that change a file the agreed change BASE..HEAD changed."""
    found = classes(base, head)
    if not found:
        print('The change holds no class: nobody to warn.')
        return
    touched = set(changed(base, head)[1])
    sha = git('rev-parse', '--short', head).strip()
    for pr in (p['number'] for p in forge.open_prs(repo, branch)):
        common = sorted(touched.intersection(forge.files(repo, pr)))
        if not common:
            continue
        body = (f'{branch} received an agreed change ({", ".join(found)}) at {sha} that touches files of '
                f'this pull request. Bring {branch} into this branch before going on, and check that it '
                f'still holds what was agreed:\n\n' + ''.join(f'- `{f}`\n' for f in common))
        forge.comment(repo, pr, SYNC_MARK, body)
        forge.label(repo, pr, SYNC_LABEL)
        print(f'warned #{pr}: {len(common)} file(s)')


def check(args, team, alone):
    """The Agreement check of the change from ARGS.base to ARGS.head: prints each class with who
    must agree, posts the comment with --comment, and returns 1 while a class waits."""
    found = classes(args.base, args.head)
    if not found and not args.comment:
        print('No class of this change needs agreement.')
        return 0
    if args.approved is not None:
        approved = [h for h in args.approved.split(',') if h]
    elif alone or not found:
        approved = []          # alone, every policy holds: nothing to ask the service
    elif args.pr:
        approved = forge.approvals(args.repo or forge.repo_here(), args.pr)
    else:
        sys.exit('agreement.py check: give --pr N or --approved A,B')
    # The service spells a login as its user does: compare the handles of team.toml.
    args.author, approved = teams.canon(team, args.author), [teams.canon(team, a) for a in approved]
    found_verdicts = verdicts(team, found, args.author, approved)
    if alone:
        # Alone, there is no one else to agree: every class holds, whoever opened the pull request
        # (a bot, an outside account), and the ruleset alone guards main, as before a team.
        found_verdicts = [(c, True, who) for c, _, who in found_verdicts]
    advice, start = '', None
    if args.pr and not alone and not found:
        start = datetime.date.today()     # an emptied comment still dates the next class (D-052)
    elif args.pr and not alone:
        try:
            start = clock(args.repo or forge.repo_here(), args.pr, [c for c, _, _ in found_verdicts], datetime.date.today())
        except (forge.ForgeError, ValueError) as e:
            print(f'agreement.py: the age of the pull request is unknown: {e}', file=sys.stderr)
    if start and not all(ok for _, ok, _ in found_verdicts) and team['leader'] not in (args.author, *approved):
        days = working_days(start, datetime.date.today())
        if days > team['agreement'].get('response_days', 1):
            # Past response_days, the other terms of a policy that names the leader count the others but the leader.
            found_verdicts = verdicts(team, found, args.author, approved, late=True)
            policy = team['agreement']
            waiting = [policy[c] for c, ok, _ in found_verdicts if not ok and 'leader' in policy[c].split(' or ')]
            if any(p == 'leader' or not teams.counted(team, p, args.author, True) for p in waiting):
                advice = (f'The leader has not answered in {days} working days, and a class only the leader can '
                          'agree to waits: tell the owner the proposal is late.')
            elif waiting:
                advice = f'The leader has not answered in {days} working days: the others above can agree instead.'
    missing = 0
    for c, ok, who in found_verdicts:
        print(f'{"ok " if ok else "MISSING"} {c}: {who}')
        missing += not ok
    if args.comment and args.pr and not alone:
        try:
            forge.comment(args.repo or forge.repo_here(), args.pr, CHECK_MARK,
                          report(found_verdicts, assumed(args.base, args.head), advice, approved, start),
                          create=bool(found))
        except forge.ForgeError as e:
            # A pull request from a fork gets a token that cannot write: the verdict above still stands.
            print(f'agreement.py: the comment was not posted: {e}', file=sys.stderr)
    if not found:
        print('No class of this change needs agreement.')
    if missing:
        print(f'{missing} class(es) wait for agreement: the approval of the pull request on the service gives it.')
    if advice:
        print(advice)
    return 1 if missing else 0



def main(argv):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest='cmd', required=True)
    for name in ('classes', 'check', 'notice', 'synced'):
        s = sub.add_parser(name)
        s.add_argument('--base', required=True)
        s.add_argument('--head', default='HEAD')
        s.add_argument('--repo', required=name in ('notice', 'synced'))
        if name == 'check':
            s.add_argument('--author', required=True)
            s.add_argument('--pr', type=int)
            s.add_argument('--approved')
            s.add_argument('--comment', action='store_true')
        if name == 'notice':
            s.add_argument('--branch', required=True)
        if name == 'synced':
            s.add_argument('--pr', type=int, required=True)
    args = p.parse_args(argv)
    if args.cmd == 'classes':
        print('\n'.join(classes(args.base, args.head)))
        return 0
    try:
        team = teams.load()
    except ValueError as e:
        sys.exit(f'agreement.py: docs/team.toml: {e}')
    alone = len(teams.handles(team)) < 2
    try:
        if args.cmd == 'notice' and not alone:
            notice(args.base, args.head, args.repo, args.branch)
        elif args.cmd == 'synced' and git('merge-base', args.base, args.head) == git('rev-parse', args.base):
            forge.label(args.repo, args.pr, SYNC_LABEL, on=False)          # the base is in its history
    except forge.ForgeError as e:
        sys.exit(f'agreement.py {args.cmd}: {e}')
    if args.cmd in ('notice', 'synced'):
        return 0
    return check(args, team, alone)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
