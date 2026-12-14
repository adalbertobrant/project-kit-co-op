#!/usr/bin/env python3
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}
"""The team of the project, docs/team.toml: who is in it, and who agrees.

Usage:
  scripts/team.py check                          the file is well formed
  scripts/team.py who                            the handle of the collaborator of this session
  scripts/team.py size                           how many members the team has
  scripts/team.py add HANDLE [--language L] [--timezone TZ]
                                                 a new member, with the leader's language and
                                                 time zone unless given
  scripts/team.py agreement CLASS --author H [--approved A,B]
                                                 who must agree to a change of CLASS by H;
                                                 with --approved, exit 0 when they did
  scripts/team.py remove HANDLE                  a member leaves (not the leader, nor the payer)
  scripts/team.py leader HANDLE                  another member leads the team
  scripts/team.py payer [HANDLE]                 whose account pays the automatic review, or name it
  scripts/team.py claim ITEM                     the branch item/ITEM, pushed: the claim, refused to
                                                 whoever comes second (claim-work)
  scripts/team.py away --until DATE [--for H]    a signal branch: away or out of quota until DATE
  scripts/team.py back [--for H]                 ends it
  scripts/team.py give-back ITEM                 a pull request that leaves ITEM without an owner,
                                                 opened by its owner or the leader
  scripts/team.py suggest [--phase P] [--write | --propose]
                                                 who takes each open item of the phase that has no
                                                 owner, by area, capacity and dependencies; --write
                                                 puts it in the column `owner` of the inventory,
                                                 --propose in a pull request from main
  scripts/team.py codeowners [--write]           .github/CODEOWNERS, owned by the leader and,
                                                 in a team, the deputy

The collaborator of a session is the variable COOP_KIT_MEMBER, otherwise
the login of the service's CLI (scripts/forge.py). The file holds no
contact of a person (D-046). A policy is `leader`, `all`,
`majority` or `peers:N`, or two of them joined by " or ": the leader also
counts when they are the author, and the author never counts as one of
the others. A policy with nobody to ask, as in a team of one, holds.
"""
import argparse
import datetime
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import tomllib
import zoneinfo

ROOT = pathlib.Path(__file__).resolve().parent.parent
TEAM = ROOT / 'docs/team.toml'
MEMBER_KEYS = {'handle', 'language', 'timezone', 'agent', 'days_per_week'}
AGENT = re.compile(r'[a-z][a-z0-9-]*')
CLASSES = ('scope', 'decision', 'plan', 'architecture', 'rules', 'review_account', 'dependency', 'assumed')
DAYS = ('proposal_days', 'response_days', 'stale_days')
HANDLE = re.compile(r'[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?')
ITEM = re.compile(r'[A-Z]+-\d+')                # an id of the inventory
TERM = re.compile(r'leader|all|majority|peers:([1-9][0-9]*)')
# The files that judge a change, and the team itself: a change to them waits for the leader.
OWNED = ['/.github/', '/scripts/review-report.py', '/scripts/review.py', '/.claude/skills/open-code-review/',
         '/.opencodereview/', '/.claude/skills/security-review/', '/.claude/skills/security-audit/',
         '/docs/review.md', '/docs/team.toml', '/docs/kit.toml']


def problems(team):
    """What is wrong with a parsed team.toml, as sentences; empty when nothing is."""
    out = []
    members = team.get('member')
    if not isinstance(members, list) or not members:
        return ['no [[member]]: the leader at least is one']
    seen = []
    for m in members:
        h = m.get('handle') if isinstance(m, dict) else None
        if not isinstance(h, str) or not HANDLE.fullmatch(h):
            out.append(f'member handle {h!r} is not a login of the repository service')
            continue
        # Logins of the service ignore case: two spellings of one login are one member.
        if h.casefold() in (x.casefold() for x in seen):
            out.append(f"handle '{h}' appears more than once")
            continue
        seen.append(h)
        # No contact of a person in the repository (D-046): an e-mail or a phone has no field.
        for key in sorted(set(m) - MEMBER_KEYS):
            out.append(f"member '{h}': {key!r} is not a field of a member "
                       '(handle, language, timezone, agent, days_per_week)')
        days = m.get('days_per_week', 5)
        if not isinstance(days, (int, float)) or isinstance(days, bool) or not 0 < days <= 7:
            out.append(f"member '{h}': days_per_week {days!r} is not a number of days above 0 and up to 7")
        if not AGENT.fullmatch(str(m.get('agent', 'claude'))):
            out.append(f"member '{h}': agent {m.get('agent')!r} is not the name of a coding agent, such as codex")
        try:
            zoneinfo.ZoneInfo(m.get('timezone', ''))
        except (zoneinfo.ZoneInfoNotFoundError, ValueError, TypeError):
            out.append(f"member '{h}': timezone {m.get('timezone')!r} is not a time zone such as America/Sao_Paulo")
        if not isinstance(m.get('language'), str) or not m['language'].strip():
            out.append(f"member '{h}': no language")
    if team.get('leader') not in seen:
        out.append(f"leader {team.get('leader')!r} is not a member")
    if 'deputy' in team and (team['deputy'] not in seen or team['deputy'] == team.get('leader')):
        out.append(f"deputy {team['deputy']!r} is not a member other than the leader")
    payer = team.get('review', {}).get('paid_by') if isinstance(team.get('review'), dict) else None
    if 'review' in team and payer not in seen:
        out.append(f'[review] paid_by {payer!r} is not a member: the account that pays the automatic review')
    if team.get('service', 'github') not in ('github', 'gitlab', 'gitea'):
        out.append(f"service {team['service']!r} is not github, gitlab or gitea")
    if not isinstance(team.get('record_sessions', True), bool):
        out.append('record_sessions must be true or false')
    policy = team.get('agreement')
    if not isinstance(policy, dict):
        return out + ['no [agreement] table']
    for key in sorted(set(policy) - set(CLASSES) - set(DAYS)):
        out.append(f'[agreement] has an unknown class: {key!r}')
    for c in CLASSES:
        if c not in policy:
            out.append(f'[agreement] has no policy for {c}')
        elif not isinstance(policy[c], str) or not all(TERM.fullmatch(t) for t in policy[c].split(' or ')):
            out.append(f'[agreement] {c} = {policy[c]!r}: use leader, all, majority or peers:N, joined by " or "')
    for d in DAYS:
        if not isinstance(policy.get(d), int) or isinstance(policy.get(d), bool) or policy[d] < 0:
            out.append(f'[agreement] {d} must be a whole number of days, 0 or more')
    return out


def load(path=TEAM):
    """The team, checked; raises ValueError with every problem."""
    name = path.relative_to(ROOT) if path.is_relative_to(ROOT) else path   # setup-github.sh reads a project's
    try:
        team = tomllib.loads(path.read_text(encoding='utf-8'))
    except FileNotFoundError:
        raise ValueError(f'{name} does not exist: take it from the template and put the '
                         "leader's login in it (docs/kit.md, \"The files that come from the kit\")") from None
    except tomllib.TOMLDecodeError as e:
        raise ValueError(f'{name} does not parse: {e}') from None
    found = problems(team)
    if found:
        raise ValueError('\n'.join(found))
    return team


def handles(team):
    return [m['handle'] for m in team['member']]


def canon(team, login):
    """The handle of team.toml for LOGIN, whatever its case (the service returns the user's own
    spelling); LOGIN itself when no member has it."""
    return next((h for h in handles(team) if h.casefold() == str(login).casefold()), login)


def payer(team):
    """Whose account pays the automatic review: [review] paid_by, else the leader (D-031)."""
    return team.get('review', {}).get('paid_by') or team['leader']


def deputy(team):
    """Who approves the leader's own change to the files that judge a change: `deputy` of
    team.toml, else the first member after the leader; None alone."""
    return team.get('deputy') or next((h for h in handles(team) if h != team['leader']), None)


def counted(team, policy, author, late=False):
    """The members a term other than `leader` counts: all but the author, and, once the leader of a
    policy that names them is LATE (past response_days), all but the leader too (D-048)."""
    author = canon(team, author)
    skip = {author, team['leader']} if late and 'leader' in policy.split(' or ') else {author}
    return [h for h in handles(team) if h not in skip]


def holds(team, policy, author, approved, late=False):
    """Whether the approvals satisfy POLICY for a change by AUTHOR."""
    author, approved = canon(team, author), [canon(team, a) for a in approved]
    if not [h for h in handles(team) if h != author]:
        return True            # the author is the whole team
    others = counted(team, policy, author, late)
    peers = [h for h in others if h in approved]
    for term in policy.split(' or '):
        if term == 'leader' and team['leader'] in (author, *approved):
            return True
        if term == 'all' and others and len(peers) == len(others):
            return True
        if term == 'majority' and others and len(peers) * 2 > len(others):
            return True
        if term.startswith('peers:') and others and len(peers) >= min(int(term[6:]), len(others)):
            return True
    return False


def describe(team, policy, author, late=False):
    """Who must agree, in words, for a change by AUTHOR."""
    author = canon(team, author)
    if not [h for h in handles(team) if h != author]:
        return 'nobody else: the author is the whole team'
    others = counted(team, policy, author, late)
    words = []
    for term in policy.split(' or '):
        if term == 'leader':
            words.append('nobody else (the author leads)' if team['leader'] == author else f"the leader ({team['leader']})")
        elif not others:
            continue           # nobody besides the leader: only the leader can agree
        elif term == 'all':
            words.append(f"all the others ({', '.join(others)})")
        elif term == 'majority':
            words.append(f"most of the others: {len(others) // 2 + 1} of {', '.join(others)}")
        else:
            n = min(int(term[6:]), len(others))
            words.append(f"{n} of the others ({', '.join(others)})")
    return ', or '.join(words)


def who(team):
    """The handle of the collaborator of this session, or None."""
    member = os.environ.get('COOP_KIT_MEMBER', '').strip()
    if member:
        return canon(team, member) if canon(team, member) in handles(team) else None
    try:
        sys.path.insert(0, str(ROOT / 'scripts'))
        import forge
        login = canon(team, forge.login())
        if login in handles(team):
            return login
    except (ImportError, RuntimeError):
        pass   # no CLI or not signed in
    return None


def not_member():
    """The refusal of a session that who() finds in no member, naming the login it was taken for."""
    name = os.environ.get('COOP_KIT_MEMBER', '').strip()
    if not name:
        try:
            sys.path.insert(0, str(ROOT / 'scripts'))
            import forge
            name = forge.login()
        except (ImportError, RuntimeError):
            name = ''
    if not HANDLE.fullmatch(name):
        name = ''      # only a login is echoed, never text with escapes of the terminal
    # A clone made before the member's pull request was merged knows no such member yet.
    return (f"team.py: {name or 'this session'} is no member of docs/team.toml: run git pull if the "
            'member joined lately; else set COOP_KIT_MEMBER, or sign in to the service')


def add(team, handle, language=None, timezone=None):
    """Writes a [[member]] line for HANDLE into team.toml, before the policies, and checks the result."""
    leader = next(m for m in team['member'] if m['handle'] == team['leader'])
    language, timezone = language or leader['language'], timezone or leader['timezone']
    # The values go into the file as TOML strings: refuse what would break out of one.
    if not HANDLE.fullmatch(handle) or any(c in v for v in (language, timezone) for c in '"\\\n'):
        raise ValueError(f'{handle!r}, {language!r}, {timezone!r}: not a login, a language and a time zone')
    entry = f'[[member]]\nhandle = "{handle}"\nlanguage = "{language}"\ntimezone = "{timezone}"\n\n'
    old = TEAM.read_text(encoding='utf-8')
    at = old.find('# Who gives the agreement')
    at = at if at >= 0 else old.find('[agreement]')
    write(old[:at] + entry + old[at:] if at >= 0 else old.rstrip('\n') + '\n\n' + entry)


def items():
    """The rows of the inventory, with `track` and `state`, read by the dashboard's loaders."""
    sys.path.insert(0, str(ROOT / 'scripts'))
    import dashboard
    cfg = tomllib.loads((dashboard.HERE / 'config.toml').read_text(encoding='utf-8'))
    return dashboard.load_items(cfg.get('tracks', {'main': 'Main'}))


def phase_now():
    """The phase in progress in docs/dashboard/phases.tsv, else the first not started, else None."""
    rows = [line.split('\t') for line in (ROOT / 'docs/dashboard/phases.tsv').read_text(encoding='utf-8').splitlines()
            if line and not line.startswith(('#', 'phase\t'))]
    return next((r[0] for r in rows if r[1] == 'in-progress'), next((r[0] for r in rows if r[1] == 'not-started'), None))


def due(rows):
    """The rows of the phase in progress and of earlier phases: a later phase waits (AGENTS.md, rule 5)."""
    order = [line.split('\t', 1)[0] for line in (ROOT / 'docs/dashboard/phases.tsv').read_text(encoding='utf-8')
             .splitlines() if line and not line.startswith(('#', 'phase\t'))]
    now = phase_now()
    return [r for r in rows if not (r['phase'] in order and now in order and order.index(r['phase']) > order.index(now))]


def open_items(rows):
    """The rows in scope that are not done."""
    return [r for r in rows if r['scope'] == 'In' and r['state'] not in ('done', 'review')]


def ready(rows, handle=None):
    """The open rows whose dependencies are done, that have no owner, or belong to HANDLE."""
    done = {r['id'] for r in rows if r['state'] in ('done', 'review')}
    return [r for r in open_items(rows)
            if r['owner'] in ('-', '', handle) and all(d.strip() in done for d in r['depends'].split(',')
                                                     if d.strip() not in ('', '-'))]


def suggest(team, rows, phase, away=()):
    """{id: handle} for the open rows of PHASE with no owner: each area of the inventory, a front,
    goes whole to the member with the least work per day of capacity (days_per_week, 5 by default),
    the areas that others depend on first; the members AWAY take nothing."""
    days = {m['handle']: m.get('days_per_week', 5) for m in team['member'] if m['handle'] not in away}
    load = dict.fromkeys(days, 0)
    for r in open_items(rows):
        if r['phase'] == phase and r['owner'] in load:
            load[r['owner']] += 1
    free = [r for r in open_items(rows) if r['phase'] == phase and r['owner'] in ('-', '')] if days else []
    needed = {d.strip() for r in rows for d in r['depends'].split(',')}
    fronts = {}
    for r in free:
        fronts.setdefault(r['area'], []).append(r)
    order = sorted(fronts.values(), key=lambda f: (not any(r['id'] in needed for r in f), -len(f), f[0]['id']))
    out = {}
    for front in order:
        who = min(days, key=lambda h: ((load[h] + len(front)) / days[h], h))
        load[who] += len(front)
        out.update({r['id']: who for r in front})
    return out


def set_owners(owners, root=ROOT):
    """Writes OWNERS ({id: handle}) in the column `owner` of the inventory files under ROOT."""
    for path in sorted((root / 'docs/inventory').glob('*.tsv')):
        lines = path.read_text(encoding='utf-8').splitlines(keepends=True)
        head = next(i for i, line in enumerate(lines) if not line.startswith('#'))
        col = lines[head].rstrip('\n').split('\t').index('owner')
        changed = False
        for i in range(head + 1, len(lines)):
            cells = lines[i].rstrip('\n').split('\t')
            if cells[0] in owners and cells[col] != owners[cells[0]]:
                cells[col] = owners[cells[0]]
                lines[i] = '\t'.join(cells) + '\n'
                changed = True
        if changed:
            path.write_text(''.join(lines), encoding='utf-8')


def git(*args, check=True):
    done = subprocess.run(['git', '-C', str(ROOT), *args], capture_output=True, text=True)
    if check and done.returncode:
        raise RuntimeError(f'git {" ".join(args)}: {done.stderr.strip()}')
    return done.stdout


def rows_on(ref):
    """The rows of the inventory at REF, {id: {column: value}}."""
    out = {}
    for path in git('ls-tree', '-r', '--name-only', ref, '--', 'docs/inventory/', check=False).split():
        lines = [x for x in git('show', f'{ref}:{path}', check=False).splitlines() if x and not x.startswith('#')] \
            if path.endswith('.tsv') else []
        for line in lines[1:]:
            out.setdefault(line.split('\t', 1)[0], dict(zip(lines[0].split('\t'), line.split('\t'))))
    return out


def row_on(ref, item):
    """The row of ITEM in the inventory at REF, {column: value}, or None."""
    return rows_on(ref).get(item)


def claims(main='origin/main'):
    """{item: {'by', 'last'}} of the claims in progress as the last fetch saw them (D-011): the branches
    item/id pushed to origin that MAIN does not hold yet, by the owner their row names, so that a
    handover moves the claim (S-016). A branch merged, or whose item is done on MAIN, holds nothing."""
    out, on_main = {}, None
    # Only the branches MAIN does not hold, in one call: the merged ones stay on the service (B-045).
    for line in git('for-each-ref', f'--no-merged={main}', '--format=%(refname:strip=4)%09%(committerdate:short)',
                    'refs/remotes/origin/item', check=False).splitlines():
        name, last = line.split('\t')
        item, ref = name.upper(), f'origin/item/{name}'
        if not ITEM.fullmatch(item):
            continue
        on_main = rows_on(main) if on_main is None else on_main
        if on_main.get(item, {}).get('status', '').casefold() == 'done':     # merged by a squash
            continue
        by = (row_on(ref, item) or {}).get('owner', '')
        out[item] = {'by': by if HANDLE.fullmatch(by) else '?', 'last': last}
    return out


def aways():
    """{handle: until} of the signal branches away/HANDLE/YYYY-MM-DD pushed to origin (S-065)."""
    out = {}
    for name in git('for-each-ref', '--format=%(refname:strip=4)', 'refs/remotes/origin/away', check=False).split():
        # Only a handle and a date: these names reach the state every session prints (S-021).
        found = re.fullmatch(rf'({HANDLE.pattern})/(\d{{4}}-\d\d-\d\d)', name)
        if found:
            out[found[1]] = max(out.get(found[1], ''), found[2])
    return out


def wip_limit():
    """The items in progress per person of docs/working-agreements.md, 2 when it says none."""
    path = ROOT / 'docs/working-agreements.md'
    found = re.search(r'^\| Items in progress per person \| (\d+) \|', path.read_text(encoding='utf-8'), re.M) \
        if path.exists() else None
    return int(found[1]) if found else 2


def claim(team, me, item, rows):
    """Claims ITEM for ME: the branch item/ITEM from main, its first commit setting the owner, pushed
    without force, so that git refuses whoever comes second (S-016). Raises ValueError with why not."""
    git('fetch', '-q', '--prune', 'origin', '+refs/heads/main:refs/remotes/origin/main',
        '+refs/heads/item/*:refs/remotes/origin/item/*', check=False)
    row = next((r for r in rows if r['id'] == item), None)
    if not row or row not in open_items(rows):
        raise ValueError(f'{item} is not an open item of the inventory')
    if row not in due(rows):
        raise ValueError(f"{item} is of phase {row['phase']}, after the phase in progress, {phase_now()} (AGENTS.md, rule 5)")
    if row['owner'] not in ('-', '', me):
        raise ValueError(f"{item} belongs to {row['owner']}: the leader redistributes it (distribute-work)")
    if row not in ready(rows, me):
        raise ValueError(f"{item} depends on {row['depends']}, not done yet")
    held = claims()
    if item in held:
        raise ValueError(f"{item} is claimed by {held[item]['by']} (item/{item.lower()})")
    mine = sorted(i for i, c in held.items() if c['by'] == me)
    if len(mine) >= wip_limit():
        raise ValueError(f'you hold {len(mine)} items ({", ".join(mine)}), the limit of '
                         'docs/working-agreements.md: finish or hand one over first')
    if git('status', '--porcelain', '--untracked-files=no').strip():
        raise ValueError('this clone has changes not committed: commit or stash them before a claim')
    branch = f'item/{item.lower()}'     # branch names are lower case (D-045, check-pr.py)
    # A clone where no session ran has no records merge driver yet (B-027).
    subprocess.run([sys.executable, str(ROOT / 'scripts/records.py'), 'install'], capture_output=True)
    git('switch', '-q', '-c', branch, 'origin/main')
    set_owners({item: me})
    git('commit', '-q', '--allow-empty', '-am', f'Claim {item} for {me}')
    pushed = subprocess.run(['git', '-C', str(ROOT), 'push', '-q', 'origin', branch], capture_output=True, text=True)
    if pushed.returncode:
        git('switch', '-q', '-')
        git('branch', '-q', '-D', branch)
        raise ValueError(f'git refused the claim, someone came first or the remote is out of reach: '
                         f'{pushed.stderr.strip()}')
    return branch


def propose(me, owners, prefix, title, why):
    """Writes OWNERS on a branch PREFIX-time, new from origin/main in a worktree of its own, pushes it
    and opens a pull request (moving an owner is the plan class, a first owner none); the address, or
    the branch when no pull request could be opened. Refused while a pull request of PREFIX is open
    (B-050); the time lets the next one follow a merged or closed one (B-045).
    The clone the person works in is not touched. Raises ValueError with why not."""
    try:
        import forge
        open_one = next((p for p in forge.open_prs(forge.repo_here(), 'main')
                         if p.get('head', '').startswith(prefix + '-')), None)
    except Exception:           # noqa: BLE001 - without the service, git refuses nothing either
        open_one = None
    if open_one:
        raise ValueError(f"pull request #{open_one['number']} already proposes it ({open_one['url']}): "
                         'change or close it first')
    branch = f"{prefix}-{datetime.datetime.now().strftime('%Y%m%d-%H%M%S')}"
    git('fetch', '-q', 'origin', '+refs/heads/main:refs/remotes/origin/main')
    with tempfile.TemporaryDirectory() as tmp:
        tree = pathlib.Path(tmp) / 'tree'
        try:
            git('worktree', 'add', '-q', '-b', branch, str(tree), 'origin/main')
        except RuntimeError as e:
            raise ValueError(e) from e
        try:
            set_owners(owners, tree)
            if not git('-C', str(tree), 'status', '--porcelain').strip():
                raise ValueError('main already has these owners')
            git('-C', str(tree), 'commit', '-q', '-am', title[:72])
            git('-C', str(tree), 'push', '-q', 'origin', branch)
        except RuntimeError as e:
            raise ValueError(f'{branch} was not pushed: {e}') from e
        finally:
            git('worktree', 'remove', '--force', str(tree), check=False)
            git('branch', '-q', '-D', branch, check=False)     # the remote holds it now
    try:
        import forge
        return forge.draft(forge.repo_here(), branch, 'main', title[:100],
                           f'Requested-by: {me}\nAgent: none\n\n{why}', ready=True)
    except Exception as e:      # noqa: BLE001 - the branch is pushed; the pull request can be opened by hand
        return f'{branch}, pushed; no pull request ({e}): open one from it'


def give_back(team, me, item):
    """Proposes ITEM without an owner on main, for its owner or the leader (AC-9 of S-066)."""
    git('fetch', '-q', '--prune', 'origin', '+refs/heads/main:refs/remotes/origin/main',
        '+refs/heads/item/*:refs/remotes/origin/item/*', check=False)
    row = row_on('origin/main', item)
    if not row:
        raise ValueError(f'{item} is not in the inventory of main')
    if row['owner'] in ('-', ''):
        raise ValueError(f'{item} has no owner on main')
    if me not in (row['owner'], team['leader']):
        raise ValueError(f"{item} belongs to {row['owner']}: they or the leader give it back")
    if item in claims():
        raise ValueError(f'{item} is claimed (item/{item.lower()}): hand it over in its pull request (handoff-work)')
    return propose(me, {item: '-'}, f'plan/give-back-{item.lower()}', f'Give {item} back',
                   f"{item} goes back to the items without an owner; {row['owner']} held it.")


def write(new):
    """Writes NEW as team.toml once it passes the check; raises ValueError with its problems."""
    found = problems(tomllib.loads(new))
    if found:
        raise ValueError('\n'.join(found))
    TEAM.write_text(new, encoding='utf-8')


def remove(team, handle):
    """Takes HANDLE's [[member]] out of team.toml, and its deputy line. The leader and the
    account that pays the review are moved first: refused while HANDLE is one of them."""
    handle = canon(team, handle)
    if handle not in handles(team):
        raise ValueError(f'{handle!r} is not a member')
    if handle == team['leader']:
        raise ValueError(f'{handle} leads the team: make another member the leader first')
    if handle == team.get('review', {}).get('paid_by'):
        raise ValueError(f"{handle}'s account pays the automatic review: name another member first")
    lines = TEAM.read_text(encoding='utf-8').splitlines(keepends=True)
    at = next((i for i, line in enumerate(lines)
               if re.match(rf'\s*handle\s*=\s*(["\']){re.escape(handle)}\1\s*(#.*)?$', line)), None)
    if at is None:
        raise ValueError(f'docs/team.toml has no line handle = "{handle}" to take out: remove the member by hand')
    start = max(i for i in range(at + 1) if lines[i].startswith('[[member]]'))
    # The block runs to the next table, less the blank and comment lines that open that table.
    end = next((i for i in range(at + 1, len(lines)) if lines[i].startswith('[')), len(lines))
    while end > at + 1 and (not lines[end - 1].strip() or lines[end - 1].startswith('#')):
        end -= 1
    text = ''.join(lines[:start] + lines[end:])
    write(re.sub(rf'^\s*deputy\s*=\s*(["\']){re.escape(handle)}\1.*\n', '', text, flags=re.M))


def set_leader(team, handle):
    """Makes HANDLE, a member, the leader; a deputy who becomes the leader is no deputy any more."""
    handle = canon(team, handle)
    if handle not in handles(team):
        raise ValueError(f'{handle!r} is not a member')
    text = re.sub(r'^leader\s*=.*$', lambda _: f'leader = "{handle}"', TEAM.read_text(encoding='utf-8'),
                  count=1, flags=re.M)
    write(re.sub(rf'^deputy\s*=\s*"{re.escape(handle)}".*\n', '', text, flags=re.M))


def set_payer(team, handle):
    """Names HANDLE, a member, as the account that pays the automatic review ([review] paid_by)."""
    handle = canon(team, handle)
    if handle not in handles(team):
        raise ValueError(f"paid_by {handle!r} is not a member: the account that pays the automatic review")
    old = TEAM.read_text(encoding='utf-8')
    line = f'paid_by = "{handle}"'
    new, n = re.subn(r'^paid_by\s*=\s*"[^"]*"', lambda _: line, old, count=1, flags=re.M)
    if not n:
        new = old.rstrip('\n') + f'\n\n# Whose account pays the automatic review in the CI (D-031).\n[review]\n{line}\n'
    write(new)


def owners(team, handle):
    """'@HANDLE' and, in a team, its second owner: the deputy for the leader, else the leader."""
    second = deputy(team) if handle == team['leader'] else team['leader']
    return f'@{handle}' + (f' @{second}' if second else '')


def codeowners(team, existing=''):
    """The text of .github/CODEOWNERS: the files that judge a change go to the leader, and each
    note of the Second Brain whose Owner is a member to that member. The lines of EXISTING for
    other paths, written by hand, are kept first: the last line that matches wins, so a hand
    line such as `* @someone` cannot take the leader's files."""
    import brain
    notes = {path: owner for path, owner in brain.note_owners().items()
             if owner in handles(team) and re.fullmatch(r'[\w./-]+', path)}
    # In a team, code owner review is required (D-049) and nobody approves their own pull request:
    # each line names a second owner, the deputy beside the leader and the leader beside a member.
    ours = [f"{path} {owners(team, team['leader'])}" for path in OWNED] \
        + [f'/{p} {owners(team, o)}' for p, o in sorted(notes.items())]
    hand = [line for line in existing.splitlines() if line.strip() and not line.startswith('#')
            and line.split()[0] not in OWNED and not line.startswith('/docs/brain/')]
    return ('# Changes to the files that judge a change, and to the team, need the review of\n'
            '# the leader (docs/team.toml), once "Require review from Code Owners" is on for main;\n'
            '# a note of the Second Brain, the review of its Owner. In a team, the second owner of a\n'
            '# line approves what its first owner changed: the deputy for the leader, else the leader.\n'
            '# Written by scripts/team.py codeowners.\n'
            + ('# Kept as written by hand:\n' + ''.join(f'{line}\n' for line in hand) if hand else '')
            + ('# Generated:\n' if hand else '') + ''.join(f'{line}\n' for line in ours))


def main(argv):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest='cmd', required=True)
    sub.add_parser('check')
    sub.add_parser('who')
    sub.add_parser('size')
    a = sub.add_parser('agreement')
    a.add_argument('cls', metavar='CLASS', choices=CLASSES)
    a.add_argument('--author', required=True)
    a.add_argument('--approved')
    n = sub.add_parser('add')
    n.add_argument('handle')
    n.add_argument('--language')
    n.add_argument('--timezone')
    sub.add_parser('remove').add_argument('handle')
    sub.add_parser('leader').add_argument('handle')
    sub.add_parser('payer').add_argument('handle', nargs='?')
    k = sub.add_parser('claim')
    k.add_argument('item')
    sub.add_parser('give-back').add_argument('item')
    w = sub.add_parser('away')
    w.add_argument('--until', required=True, type=lambda v: str(datetime.date.fromisoformat(v)))
    w.add_argument('--for', dest='member')
    sub.add_parser('back').add_argument('--for', dest='member')
    g = sub.add_parser('suggest')
    g.add_argument('--phase')
    x = g.add_mutually_exclusive_group()
    x.add_argument('--write', action='store_true')
    x.add_argument('--propose', action='store_true')
    c = sub.add_parser('codeowners')
    c.add_argument('--write', action='store_true')
    args = p.parse_args(argv)
    try:
        team = load()
    except ValueError as e:
        print(f'team.py: docs/team.toml: {e}'.replace('\n', '\n  '), file=sys.stderr)
        return 1
    if args.cmd == 'check':
        path, line = ROOT / '.github/CODEOWNERS', f"/.github/ {owners(team, team['leader'])}"
        if path.exists() and line not in path.read_text(encoding='utf-8').splitlines():
            print(f'team.py: .github/CODEOWNERS has no line "{line}": run python3 scripts/team.py '
                  'codeowners --write', file=sys.stderr)
            return 1
        n = len(team['member'])
        print(f"The team: {n} member{'s' if n > 1 else ''}, led by {team['leader']}")
    elif args.cmd == 'add' and canon(team, args.handle) in handles(team):
        print(f'{args.handle} is already a member')
        return 0
    elif args.cmd in ('claim', 'away', 'back', 'give-back'):
        me = canon(team, getattr(args, 'member', None) or '') or who(team)
        if me not in handles(team):
            print(not_member(), file=sys.stderr)
            return 1
        if args.cmd == 'away':
            # A signal branch, live state with no pull request (D-011): it points at main and holds nothing.
            git('fetch', '-q', 'origin', 'main', check=False)
            try:
                git('push', '-q', 'origin', f'origin/main:refs/heads/away/{me}/{args.until}')
            except RuntimeError as e:
                print(f'team.py: the absence was not recorded: {e}', file=sys.stderr)
                return 1
            print(f'{me} is away until {args.until} (away/{me}/{args.until}); team.py back ends it')
            return 0
        if args.cmd == 'back':
            spec = '+refs/heads/away/*:refs/remotes/origin/away/*'
            git('fetch', '-q', '--prune', 'origin', spec, check=False)
            for ref in git('for-each-ref', '--format=%(refname:strip=3)', f'refs/remotes/origin/away/{me}').split():
                if subprocess.run(['git', '-C', str(ROOT), 'push', '-q', 'origin', '--delete', ref]).returncode:
                    print(f'team.py: {ref} was not deleted; try again', file=sys.stderr)
                    return 1
            git('fetch', '-q', '--prune', 'origin', spec, check=False)
            print(f'{me} is back')
            return 0
        if args.cmd == 'give-back':
            try:
                print('Pull request:', give_back(team, me, args.item.upper()))
            except (ValueError, RuntimeError) as e:
                print(f'team.py: {args.item} not given back: {e}', file=sys.stderr)
                return 1
            return 0
        rows, args.item = items(), args.item.upper()
        try:
            branch = claim(team, me, args.item, rows)
        except (ValueError, RuntimeError) as e:
            print(f'team.py: {args.item} not claimed: {e}', file=sys.stderr)
            return 1
        print(f'{args.item} is claimed for {me}: branch {branch}, pushed')
        try:
            import forge
            title = next(r['item'] for r in rows if r['id'] == args.item)
            print('Draft pull request:', forge.draft(forge.repo_here(), branch, 'main', f'{args.item}: {title}'[:100],
                                                     f'Requested-by: {me}\nAgent: none\n\nClaim of {args.item} for {me} (claim-work).'))
        except Exception as e:      # noqa: BLE001 - the branch is the claim; the draft only shows it
            print(f'No draft pull request ({e}): the branch already holds the claim; open one later.')
    elif args.cmd == 'suggest':
        held, phase = claims(), args.phase or phase_now()
        # An item claimed has its owner on its branch only, until it merges.
        rows = [dict(r, owner=held[r['id']]['by']) if r['id'] in held and r['owner'] in ('-', '') else r for r in items()]
        today = datetime.date.today().isoformat()
        plan = suggest(team, rows, phase, [h for h, until in aways().items() if until >= today])
        if not plan:
            print(f'Phase {phase}: no open item without an owner.')
            return 0
        names = {r['id']: r for r in rows}
        for i, h in plan.items():
            print(f"{i}\t{h}\t{names[i]['area']}: {names[i]['item'][:70]}")
        if args.write:
            set_owners(plan)
            print('The owners are written in docs/inventory: a pull request (moving an owner is the plan class).')
        if args.propose:
            me = who(team)
            if me not in handles(team):
                print(not_member(), file=sys.stderr)
                return 1
            slug = re.sub(r'[^a-z0-9._-]+', '-', str(phase).lower()).strip('-')
            try:
                print('Pull request:', propose(me, plan, f'plan/distribute-{slug}', f'Distribute the items of {phase}',
                                               'The owners of team.py suggest (distribute-work):\n\n'
                                               + '\n'.join(f'- {i}: {h}' for i, h in plan.items())))
            except (ValueError, RuntimeError) as e:
                print(f'team.py: the distribution was not proposed: {e}', file=sys.stderr)
                return 1
        args.write = False         # the inventory, not CODEOWNERS
    elif args.cmd == 'payer' and not args.handle:
        print(payer(team))
    elif args.cmd in ('add', 'remove', 'leader', 'payer'):
        change = {'add': lambda: add(team, args.handle, args.language, args.timezone),
                  'remove': lambda: remove(team, args.handle), 'leader': lambda: set_leader(team, args.handle),
                  'payer': lambda: set_payer(team, args.handle)}[args.cmd]
        try:
            change()
        except ValueError as e:
            verb = {'add': 'added', 'remove': 'removed', 'leader': 'made the leader', 'payer': 'named the payer'}
            print(f'team.py: {args.handle} not {verb[args.cmd]}: {e}'.replace('\n', '\n  '), file=sys.stderr)
            return 1
        print({'add': f'{args.handle} added to docs/team.toml', 'remove': f'{args.handle} removed from docs/team.toml',
               'leader': f'{args.handle} leads the team', 'payer': f"{args.handle}'s account pays the review"}[args.cmd])
        args.write = (ROOT / '.github/CODEOWNERS').exists()     # the owners change with the team
        team = load()
    elif args.cmd == 'size':
        print(len(team['member']))
    elif args.cmd == 'who':
        me = who(team)
        if not me:
            print(not_member(), file=sys.stderr)
            return 1
        print(me)
    elif args.cmd == 'agreement':
        policy = team['agreement'][args.cls]
        if args.approved is None:
            print(describe(team, policy, args.author))
        else:
            return 0 if holds(team, policy, args.author, [h for h in args.approved.split(',') if h]) else 1
    if getattr(args, 'write', False):
        path = ROOT / '.github/CODEOWNERS'
        path.parent.mkdir(exist_ok=True)
        path.write_text(codeowners(team, path.read_text(encoding='utf-8') if path.exists() else ''),
                        encoding='utf-8')
    elif args.cmd == 'codeowners':
        print(codeowners(team), end='')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
