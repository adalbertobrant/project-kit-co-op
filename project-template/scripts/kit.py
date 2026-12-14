#!/usr/bin/env python3
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}
"""The one entry to the scripts of the kit, and the commands that write the records.

Usage:
  scripts/kit.py defer ITEM --reason WHY --to PHASE [--rows F-001,F-002] [--from PHASE]
                 [--task-set NAME] [--owner HANDLE]
  scripts/kit.py decide DECISION --why WHY [--title WORDS] [--assumed] [--replaces D-nnn]
                 [--by HANDLE] [--pr N]
  scripts/kit.py lesson WHAT --cause WHY --guard WHERE [--status open|guarded|proposed]
  scripts/kit.py done ITEM_ID [ITEM_ID ...]
  scripts/kit.py SCRIPT [ARGS ...]      the scripts of the kit, by a short name (below)

The four commands of the records each take the next free id of the team
(scripts/ids.py: this tree, main and every branch pushed to origin), check
what they are given, write it where it belongs and print the facts the
report needs (the id, the phase, the reason), never a sentence for it:

  defer   a row of docs/backlog/deferred.tsv, `open`, left by this set of
          tasks; the phase it came from is the phase in progress.
  decide  a page docs/decisions/D-nnn.md dated today, then the index of
          docs/decisions.md; --assumed for what the owner left open
          (rule 3 of AGENTS.md); --replaces marks the old page "Replaced by",
          never erased. What followed and the consequences are added to the
          page when they show.
  lesson  a row of docs/lessons.md: what went wrong, the cause, the guard
          and where it is.
  done    marks inventory items Done with nothing to review, and says
          whether each points to its evidence (scripts/check-evidence.py).

Two members who run the same command on two branches get two ids when the
first one pushed its branch; `scripts/ids.py check` finds the rest, and
`renumber` fixes them before the merge.

The scripts, by short name: status, brain, dashboard, backlog
(check-backlog.py), docs (check-docs.py), prose (check-prose.py), evidence
(check-evidence.py), records
(check-records.py), history, check (check-all.sh), review, security, sessions,
ponytail, team, ids, decisions, graph (code-graph.sh), update (update-kit.py).
"""
import argparse
import pathlib
import re
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
BACKLOG = ROOT / 'docs' / 'backlog' / 'deferred.tsv'
PAGES = ROOT / 'docs' / 'decisions'
LESSONS = ROOT / 'docs' / 'lessons.md'
INVENTORY = ROOT / 'docs' / 'inventory'
PHASES = ROOT / 'docs' / 'dashboard' / 'phases.tsv'
SCRIPTS = {'status': 'status.py', 'brain': 'brain.py', 'dashboard': 'dashboard.py', 'backlog': 'check-backlog.py',
           'docs': 'check-docs.py', 'prose': 'check-prose.py', 'evidence': 'check-evidence.py',
           'records': 'check-records.py', 'history': 'history.py',
           'check': 'check-all.sh', 'review': 'review.py', 'security': 'security.py', 'sessions': 'sessions.py',
           'ponytail': 'ponytail.py', 'team': 'team.py', 'ids': 'ids.py', 'decisions': 'decisions.py',
           'graph': 'code-graph.sh', 'update': 'update-kit.py'}
ASSUMED = 'Current (assumed, not contested)'
sys.path.insert(0, str(HERE))


def today():
    import review
    return review.project_today()


def next_id(prefix):
    """The next free id of the team: the branches of the open pull requests are fetched first, and a
    fetch that fails (no remote, no network) leaves what this clone already knows."""
    import ids
    subprocess.run(['git', '-C', str(ROOT), 'fetch', '-q', 'origin'], capture_output=True, check=False)
    return ids.next_id(prefix)


def one_line(text, what):
    """A value that fits one cell: no tab, no newline, not empty."""
    text = ' '.join(str(text).split())
    if not text:
        sys.exit(f'kit.py: {what} is empty')
    return text


def tsv(path):
    """The header and the rows of a register, as dicts."""
    body = [l for l in path.read_text(encoding='utf-8').splitlines() if l and not l.startswith('#')]
    head = body[0].split('\t')
    return head, [dict(zip(head, l.split('\t'))) for l in body[1:]]


def phases():
    try:
        return tsv(PHASES)[1]
    except (OSError, IndexError):
        return []


def phase_in_progress():
    return next((r['phase'] for r in phases() if r.get('status') == 'in-progress'), '-')


def branch():
    done = subprocess.run(['git', '-C', str(ROOT), 'rev-parse', '--abbrev-ref', 'HEAD'], capture_output=True, text=True)
    return done.stdout.strip() if done.returncode == 0 and done.stdout.strip() not in ('', 'HEAD') else '-'


def member():
    """The handle of this session in docs/team.toml, or '-' when it cannot be told."""
    try:
        import team
        return team.who(team.load()) or '-'
    except Exception:       # no team, no service: the field stays to fill
        return '-'


def defer(args):
    known = [r['phase'] for r in phases()]
    to = args.to
    if to != 'end-of-phase' and known and to not in known:
        sys.exit(f'kit.py: --to {to} is not a phase of docs/dashboard/phases.tsv ({", ".join(known)}) '
                 'nor end-of-phase')
    item, reason = one_line(args.item, 'the item'), one_line(args.reason, '--reason')
    text = BACKLOG.read_text(encoding='utf-8')
    head = tsv(BACKLOG)[0]
    row_id = next_id('B')
    rows = ','.join(r.strip() for r in (args.rows or '-').split(',') if r.strip()) or '-'
    values = {'id': row_id, 'date': today(), 'item': item, 'rows': rows,
              'task_set': one_line(args.task_set or branch(), '--task-set'), 'reason': reason,
              'from_phase': args.from_phase or phase_in_progress(), 'to_phase': to,
              'owner': one_line(args.owner or '-', '--owner'), 'status': 'open', 'closed_by': '-'}
    BACKLOG.write_text(text.rstrip('\n') + '\n' + '\t'.join(values.get(c, '-') for c in head) + '\n', encoding='utf-8')
    check = subprocess.run([sys.executable, str(HERE / 'check-backlog.py')], capture_output=True, text=True)
    if check.returncode:
        BACKLOG.write_text(text, encoding='utf-8')
        sys.exit(f'kit.py: the row was not kept, check-backlog.py refused it:\n{check.stdout}{check.stderr}')
    print(f'{row_id}\tphase {to}\trows {rows}\treason: {reason}')
    print(f'In the report, on a line of its own: the item, {row_id}, the phase {to} and the reason.')
    print(f'A note left in the code cites the row, {row_id}, in parentheses after its marker '
          '(scripts/check-backlog.py). When the row is finished, set it done with closed_by the commit or '
          'pull request, and remove its notes in the same change.')


def index():
    done = subprocess.run([sys.executable, str(HERE / 'decisions.py'), 'index'], capture_output=True, text=True)
    if done.returncode:
        sys.exit(f'kit.py: decisions.py index failed:\n{done.stdout}{done.stderr}')


def decide(args):
    decision, why = one_line(args.decision, 'the decision'), one_line(args.why, '--why')
    title = one_line(args.title or decision.rstrip('.'), '--title')
    old = None
    if args.replaces:
        old = PAGES / f'{args.replaces}.md'
        if not re.fullmatch(r'D-\d{3,}', args.replaces) or not old.exists() \
                or not re.search(r'^\| [^|]+ \| Current[^|]* \|', old.read_text(encoding='utf-8'), re.M):
            sys.exit(f'kit.py: {args.replaces} is not a current decision of docs/decisions/; nothing written')
    row_id = next_id('D')
    status = ASSUMED if args.assumed else 'Current'
    by, pr = one_line(args.by or member(), '--by'), f'#{args.pr}' if args.pr else '-'
    page = (f'# {row_id}: {title}\n\n'
            '| Date | Status | Proposed by | Pull request |\n| --- | --- | --- | --- |\n'
            f'| {today()} | {status} | {by.replace("|", "/")} | {pr} |\n\n'
            f'**Decision.** {decision}\n\n**Why.** {why}\n\n'
            '**What followed.** -\n\n**Consequences.** Added when they show.\n')
    PAGES.mkdir(parents=True, exist_ok=True)
    (PAGES / f'{row_id}.md').write_text(page, encoding='utf-8')
    if old:
        text = old.read_text(encoding='utf-8')
        old.write_text(re.sub(r'^(\| [^|]+ \| )Current[^|]*( \|)', rf'\1Replaced by {row_id}\2', text, count=1,
                              flags=re.M), encoding='utf-8')
    index()
    print(f'{row_id}\t{status}\tdocs/decisions/{row_id}.md' + (f'\treplaces {args.replaces}' if old else ''))
    print('Next: What followed on the page'
          + (', and a paragraph in "What changed direction" of docs/project-log.md' if old else '')
          + ('; list it in the report as assumed.' if args.assumed else
             '; update the pages it changes (goals, roadmap, engineering, specs, inventory and backlog rows);'
             ' if it changes the scope, scripts/dashboard.py --scope WHAT --decision ' + row_id + ' --days N.'))
    print('In a team, it holds once the people docs/team.toml names approve its pull request (propose-change).')


def lesson(args):
    cells = [one_line(v, w).replace('|', '/') for v, w in
             ((args.what, 'what went wrong'), (args.cause, '--cause'), (args.guard, '--guard'))]
    text = LESSONS.read_text(encoding='utf-8')
    row_id = next_id('L')
    try:
        start = text.index('## The register\n')
        first = text.index('\n', text.index('| --- |', start)) + 1
    except ValueError:
        sys.exit('kit.py: no table under "## The register" in docs/lessons.md; nothing written')
    end = first
    while text.startswith('| ', end):
        end = text.index('\n', end) + 1
    text = text[:end] + f'| {row_id} | {today()} | {" | ".join(cells)} | {args.status} |\n' + text[end:]
    LESSONS.write_text(text, encoding='utf-8')
    print(f'{row_id}\t{args.status}\tguard: {cells[2]}')
    print('Next: show that the guard catches the old mistake, in the same change (a check goes in '
          'scripts/project-checks.sh, a rule in the project block of AGENTS.md); --status proposed if it '
          'would help any project; one line in the report: what went wrong and what now prevents it.')


def done(args):
    """Set status Done and review - on the rows of the ids, and keep every other byte of the tracks."""
    plans, found = [], {}
    for track in sorted(INVENTORY.glob('*.tsv')):
        lines = track.read_text(encoding='utf-8').split('\n')
        head = next((l.split('\t') for l in lines if l and not l.startswith('#')), None)
        if not head or not {'id', 'scope', 'status', 'review'} <= set(head):
            continue
        at = {c: head.index(c) for c in ('id', 'scope', 'status', 'review')}
        mine = []
        for n, line in enumerate(lines):
            cells = line.split('\t')
            if line.startswith('#') or len(cells) <= max(at.values()) or cells[at['id']] not in args.items:
                continue
            if cells[at['scope']] != 'In':
                sys.exit(f'kit.py: {cells[at["id"]]} is not in scope ({cells[at["scope"]]}); a decision brings it back.'
                         ' Nothing was written.')
            found[cells[at['id']]] = True
            mine.append((n, cells))
        if mine:
            plans.append((track, lines, head, at, mine))
    missing = [i for i in args.items if i not in found]
    if missing:
        sys.exit(f'kit.py: no inventory row {", ".join(missing)}. Nothing was written.')
    for track, lines, head, at, mine in plans:
        for n, cells in mine:
            cells[at['status']], cells[at['review']] = 'Done', '-'
            lines[n] = '\t'.join(cells)
            row = dict(zip(head, cells))
            print(f'{row["id"]}\tDone\tphase {row.get("phase", "-")}\t{row.get("item", "")}')
        track.write_text('\n'.join(lines), encoding='utf-8')
    import runpy
    _, shown, _, _ = runpy.run_path(str(HERE / 'check-evidence.py'))['survey']()
    for item in args.items:
        where = shown.get(item)
        print(f'{item}\tevidence: {where.relative_to(ROOT).as_posix() if where else "none: cite " + item + " in its test"}')
    print('Next: the phase in docs/dashboard/phases.tsv when its last item is done (close-phase).')


def main(argv):
    if argv and argv[0] in SCRIPTS:
        script = HERE / SCRIPTS[argv[0]]
        command = ['bash', str(script)] if script.suffix == '.sh' else [sys.executable, str(script)]
        return subprocess.run(command + argv[1:]).returncode
    parser = argparse.ArgumentParser(prog='scripts/kit.py', description=__doc__.splitlines()[0],
                                     epilog='\n'.join(__doc__.splitlines()[1:]),
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest='cmd', required=True)
    d = sub.add_parser('defer', help='a row of the backlog')
    d.add_argument('item')
    d.add_argument('--reason', required=True)
    d.add_argument('--to', required=True, help='a phase, or end-of-phase')
    d.add_argument('--rows', help='inventory ids, separated by commas')
    d.add_argument('--from', dest='from_phase')
    d.add_argument('--task-set')
    d.add_argument('--owner', help='the member who will do it, a handle of docs/team.toml')
    c = sub.add_parser('decide', help='a page of the decisions')
    c.add_argument('decision')
    c.add_argument('--why', required=True, help="the reason, in the owner's words where they exist")
    c.add_argument('--title', help='the words after "D-nnn:" in the title of the page')
    c.add_argument('--assumed', action='store_true')
    c.add_argument('--replaces', metavar='D-nnn')
    c.add_argument('--by', help='who proposed it, a handle of docs/team.toml')
    c.add_argument('--pr', type=int, help='its pull request, once open')
    l = sub.add_parser('lesson', help='a row of the lessons')
    l.add_argument('what')
    l.add_argument('--cause', required=True)
    l.add_argument('--guard', required=True)
    l.add_argument('--status', choices=['open', 'guarded', 'proposed'], default='guarded')
    n = sub.add_parser('done', help='inventory items done')
    n.add_argument('items', nargs='+')
    args = parser.parse_args(argv)
    return {'defer': defer, 'decide': decide, 'lesson': lesson, 'done': done}[args.cmd](args) or 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
