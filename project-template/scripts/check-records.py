#!/usr/bin/env python3
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}
"""Checks that a set of tasks updated the records of the project.

Usage: scripts/check-records.py [--base REF]

AGENTS.md asks for four records at the end of each set of tasks: the
inventory and phases, the dashboard, the project log and HISTORY.md. They
are the first thing forgotten when a session is long, so this script
fails while one of them is behind:

  1. the change has no line in HISTORY.md or a fragment of changes/;
  2. the change has no entry in docs/project-log.md or a fragment of
     docs/log/ (scripts/fragments.py). Neither is asked on GitHub when
     HISTORY.md has the markers of scripts/history.py, which writes both
     from the commits of main;
  3. an item entered or left the scope and no row this change added to
     docs/dashboard/scope.tsv names it in `change` (+ID or -ID);
  4. an item of the inventory has an owner outside docs/team.toml, or
     depends on an item that does not exist, on itself, or in a circle;
  5. a copy of history.tsv, snapshot.tsv or changes.tsv is committed in
     docs/dashboard while the CI keeps them on the branch kit-data, where
     the copy would hide the record and be pushed back over it;
  6. the kit version of docs/kit.md moved beside work of the project's
     own: an update of the kit comes alone in its pull request (S-032);
  7. AGENTS.local.md or .claude/settings.local.json, a person's own, is
     committed (S-031).

The dashboard is recorded by the CI after the merge, not by the change.
The first three compare the working tree with the branch the work started
from: --base names it (the CI passes the base branch of the pull
request); without it, the default branch of `origin` is used. On the
default branch itself, or without git, they are skipped and the script
says so. A change that touches nothing but the records passes, and so
does one that only moves owners in the inventory (`team.py give-back`
and `suggest --propose`; moving an owner is the plan class of the agreement).

Run it through scripts/check-all.sh once the records are written
(the `close-task-set` skill does it in that order).
"""
import argparse
import pathlib
import re
import sys
import tomllib

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import dashboard as dk          # the same loaders as the dashboard  # noqa: E402
import team                     # noqa: E402

ROOT = dk.ROOT
HISTORY = 'HISTORY.md'
# What an update of the kit may change (docs/kit.md, "The files that come from the kit"), the records
# included: anything else is the project's own work.
KIT_FOLDERS = ('.claude/', '.github/', '.gitea/', '.pi/', '.opencode/', '.codex/', '.gemini/', '.cursor/', '.agents/',
               '.opencodereview/', '.devcontainer/', 'scripts/', 'docs/', 'changes/', 'LICENSES/')
KIT_ROOT = {'AGENTS.md', 'CLAUDE.md', 'GEMINI.md', 'CONTRIBUTING.md', HISTORY, 'REUSE.toml', '.gitignore',
            '.gitattributes', 'mise.toml', '.gitlab-ci.yml'}
LOG = 'docs/project-log.md'
# A change limited to these files is the records being brought up to date.
RECORDS = {HISTORY, LOG, 'docs/dashboard/history.tsv', 'docs/dashboard/changes.tsv',
           'docs/dashboard/snapshot.tsv', 'docs/dashboard/scope.tsv'}
# A fragment (scripts/fragments.py) stands for its record.
HISTORY_FRAGMENTS = 'changes/'
LOG_FRAGMENTS = 'docs/log/'


git = dk.git


def base_commit(ref):
    """The commit the work started from, and a note when there is none to compare with."""
    if git('rev-parse', '--git-dir') is None:
        return None, 'this is not a git repository'
    candidates = [ref] if ref else []
    head = git('symbolic-ref', '--short', 'refs/remotes/origin/HEAD')
    if head:
        candidates.append(head.strip())
    candidates += ['origin/main', 'origin/master']
    for name in candidates:
        if git('rev-parse', '--verify', '--quiet', name + '^{commit}') is None:
            continue
        base = git('merge-base', name, 'HEAD')
        if base is None:
            return None, f'{name} and this branch share no history here (a shallow clone?)'
        base = base.strip()
        if base == (git('rev-parse', 'HEAD') or '').strip() and not changed_since('HEAD'):
            return None, f'nothing changed since {name}'
        return base, None
    return None, 'there is no base branch to compare with' + (f' ({ref} was not found)' if ref else '')


def changed_since(commit):
    """The files that differ from a commit: committed, not committed, and new."""
    names = set((git('diff', '--name-only', commit) or '').split('\n'))
    names |= set((git('ls-files', '--others', '--exclude-standard') or '').split('\n'))
    return {n for n in names if n}


def without_owner(text):
    """TEXT of an inventory file with its column `owner` emptied."""
    lines = text.splitlines()
    head = next((i for i, line in enumerate(lines) if not line.startswith('#')), None)
    if head is None or 'owner' not in lines[head].split('\t'):
        return text
    col = lines[head].split('\t').index('owner')
    return '\n'.join(lines[:head + 1] + ['\t'.join(c if n != col else '' for n, c in enumerate(line.split('\t')))
                                          for line in lines[head + 1:]])


def owners_only(base, changed):
    """True when CHANGED, the files changed since BASE, are inventory files whose only change is the owner."""
    if not changed or not all(n.startswith('docs/inventory/') and n.endswith('.tsv') for n in changed):
        return False
    for name in changed:
        path = ROOT / name
        if not path.exists() or git('cat-file', '-e', f'{base}:{name}') is None:
            return False
        if without_owner(git('show', f'{base}:{name}') or '') != without_owner(path.read_text(encoding='utf-8')):
            return False
    return True


def kit_version(text):
    """The kit version a docs/kit.md names, or None."""
    found = re.search(r'^\| Kit version \| ([^|]+?) \|', text or '', re.M)
    return found[1] if found else None


def kit_update_problems(base, changed):
    """An update of the kit (its version in docs/kit.md moved since BASE) comes alone in its pull
    request, so the team agrees to the rules it brings apart from any work (S-032): CHANGED holds only
    the kit's files and the records."""
    kit = ROOT / 'docs/kit.md'
    before, after = kit_version(git('show', f'{base}:docs/kit.md')), kit_version(kit.read_text(encoding='utf-8')
                                                                                 if kit.exists() else '')
    if not before or before == after:
        return []
    number = lambda v: tuple(int(x) for x in re.findall(r'\d+', v or '')[:3])
    template = lambda text: (re.search(r'^\| Template \| (.+?) \|', text or '', re.M) or [None, None])[1]
    # A migration from the original Project Kit (coop-kit migrate) changes the template: its numbers start again.
    same_kit = template(git('show', f'{base}:docs/kit.md')) == template(kit.read_text(encoding='utf-8') if kit.exists() else '')
    if after and same_kit and number(after) < number(before):
        # A merge that took this branch's older kit.md over main's would leave the files and the version apart.
        return [f'the kit goes back from {before} to {after} in docs/kit.md: take the version of the base branch']
    other = sorted(n for n in changed if not (n.startswith(KIT_FOLDERS) or n in KIT_ROOT))
    if not other:
        return []
    return [f'the kit moves from {before} to {after} here, beside other work: keep the update alone in its '
            f'pull request (update-from-template) and move {", ".join(other[:3])}{" ..." if len(other) > 3 else ""} '
            'to another one']


def inventory_problems(rows, members):
    """The problems of the owner and depends columns of the inventory ROWS.

    MEMBERS, the handles of docs/team.toml, are the owners an item may
    name; None leaves the owner unchecked (team.py check reports a broken
    team). A circle of dependencies is named once.
    """
    if rows and not {'owner', 'depends'} <= rows[0].keys():
        return ['the inventory has no owner and depends columns (docs/inventory/README.md)']
    out, needs = [], {}
    for row in rows:
        owner = (row['owner'] or '-').strip()
        if members is not None and owner != '-' and owner not in members:
            out.append(f'{row["id"]}: owner {owner!r} is not a member of docs/team.toml; name one, or write -')
        needs[row['id']] = [d.strip() for d in (row['depends'] or '-').split(',') if d.strip() not in ('', '-')]
    for item, deps in needs.items():
        out += [f'{item}: depends on {d}, which is not in the inventory' for d in deps if d not in needs]
    done, stack = set(), []

    def visit(item):              # depth first; an item met again on the stack closes a circle
        if item in stack:
            circle = stack[stack.index(item):] + [item]
            out.append('the items depend on each other in a circle: ' + ' -> '.join(circle))
            return
        if item in done or item not in needs:
            return
        stack.append(item)
        for d in needs[item]:
            visit(d)
        stack.pop()
        done.add(item)

    for item in needs:
        visit(item)
    return out


def from_main():
    """True when scripts/history.py writes HISTORY.md and the log from the commits of main (S-093):
    on GitHub, with its markers in HISTORY.md. Then no change writes them."""
    import forge
    history = ROOT / HISTORY
    return forge.service() == 'github' and history.exists() \
        and '<!-- records: begin' in history.read_text(encoding='utf-8')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--base')
    args = ap.parse_args()
    problems = []
    tracks = tomllib.loads((dk.HERE / 'config.toml').read_text(encoding='utf-8'))['tracks']
    items = dk.load_items(tracks)
    base, note = base_commit(args.base)
    if base is None:
        print(f'(HISTORY.md, the project log and the scope ledger were not compared: {note})')
    else:
        changed = changed_since(base)
        fragments = {n for n in changed if n.startswith((HISTORY_FRAGMENTS, LOG_FRAGMENTS))}
        if changed - RECORDS - fragments and not owners_only(base, changed) and not from_main():
            if HISTORY not in changed and not any(n.startswith(HISTORY_FRAGMENTS) for n in fragments):
                problems.append(f'{HISTORY} has no line for this set of tasks, nor {HISTORY_FRAGMENTS} a fragment '
                                '(rule 11 of AGENTS.md)')
            if LOG not in changed and not any(n.startswith(LOG_FRAGMENTS) for n in fragments) \
                    and (ROOT / LOG).exists():
                problems.append(f'{LOG} has no entry for this set of tasks, nor {LOG_FRAGMENTS} a fragment '
                                '(rule 11 of AGENTS.md)')
        problems += kit_update_problems(base, changed)
        entered, left, named = dk.scope_change(base, items, tracks)
        missing = [f'+{i}' for i in sorted(entered)] + [f'-{i}' for i in sorted(left)]
        missing = [m for m in missing if m not in named]
        if missing:
            problems.append(f'docs/dashboard/scope.tsv names no change for {" ".join(missing)}: run '
                            '`python3 scripts/dashboard.py --scope "what changed and why"`')

    if any(git('rev-parse', '--verify', '--quiet', ref) for ref in (f'origin/{dk.DATA_BRANCH}', dk.DATA_BRANCH)):
        for name in ('history.tsv', 'snapshot.tsv', 'changes.tsv', 'failures.tsv'):
            if git('ls-files', f'docs/dashboard/{name}'):
                problems.append(f'docs/dashboard/{name} is committed, but the CI keeps it on {dk.DATA_BRANCH}: '
                                f'git rm docs/dashboard/{name}')

    # The files of one person stay on their machine (S-031): a commit would impose them on the team.
    for name in (git('ls-files', 'AGENTS.local.md', '.claude/settings.local.json') or '').split():
        problems.append(f'{name} is personal and git ignores it: git rm --cached {name}')

    try:
        members = set(team.handles(team.load()))
    except ValueError:
        members = None
    problems += inventory_problems(items, members)

    for p in problems:
        print(p, file=sys.stderr)
    if problems:
        sys.exit(1)
    print('The records are current')


if __name__ == '__main__':
    main()
