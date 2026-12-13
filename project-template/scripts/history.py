#!/usr/bin/env python3
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}
"""Builds HISTORY.md and the timeline of the project log from the commits of main.

Usage: scripts/history.py [--check] [--ref REF]
       scripts/history.py lost [--ref REF]

The text of a change is written once: the title and the description of
its pull request, which become the commit message on main when it is
merged (scripts/setup-github.sh sets both the squash and the merge
commit to take them). This script reads those messages (`git log
--first-parent`) and writes them, without rewording, between the
markers of HISTORY.md (one line per change, grouped by the tags of the
releases) and of the Timeline of docs/project-log.md (each change with
its description, grouped by day). What is outside the markers is written
by hand: the decisions with their reasons, and the history from before
the markers. A begin marker may name the commit after which to start
(`<!-- records: begin, after 1a2b3c4 -->`).

No pull request writes these files, so two of them never meet there.
The release and the close of a phase run this script; anyone may run it
again, since the same main gives the same text. --check fails when a
file lags behind main. `lost` lists the last pull requests merged whose
commit on main kept the title only, which scripts/status.py reports.

On GitLab and Gitea (`forge.py service`) the fragments of changes/ and
docs/log/ stay the records (scripts/fragments.py), until a team reports
that the squash keeps the description there (D-057); this script then
builds nothing and says so. Without git it does nothing either.
"""
import argparse
import pathlib
import re
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(HERE))
import forge                    # noqa: E402

PR = re.compile(r'\(#(\d+)\)$')
BEGIN = re.compile(r'<!-- records: begin(?:, after ([0-9a-f]{4,40}))? -->\n')
END = '<!-- records: end -->'
NOTE = '<!-- Built by scripts/history.py from the commits of main: edit the pull request, not these lines. -->'
SEP, REC = '\x1f', '\x1e'
# Only the trailers that tools add: a paragraph like "Consequences: none." is the author's text.
TRAILER = re.compile(r'^(Co-Authored-By|Co-authored-by|Signed-off-by|Claude-Session|Reviewed-by|Change-Id): \S', re.I)


def git(*args):
    done = subprocess.run(['git', '-C', str(ROOT), *args], capture_output=True, text=True)
    if done.returncode:
        raise RuntimeError(done.stderr.strip() or f'git {args[0]} failed')
    return done.stdout


def main_ref(given=None):
    """The ref of main: --ref, origin's default branch, or main/master."""
    if given:
        return given
    head = subprocess.run(['git', '-C', str(ROOT), 'symbolic-ref', '--quiet', 'refs/remotes/origin/HEAD'],
                          capture_output=True, text=True).stdout.strip()
    if head:
        return head.removeprefix('refs/remotes/')
    for ref in ('origin/main', 'main', 'origin/master', 'master'):
        if subprocess.run(['git', '-C', str(ROOT), 'rev-parse', '--verify', '--quiet', ref + '^{commit}'],
                          capture_output=True).returncode == 0:
            return ref
    raise RuntimeError('no main branch found; give --ref')


def clean_body(body):
    """The description without the comments of the template, the trailers and the attribution lines.
    The headings of the description go below the heading of the change; a fenced block of code is
    kept as it is."""
    parts = re.split(r'(^```.*?^```[^\n]*$)', body, flags=re.S | re.M)
    body = ''.join(p if p.startswith('```')
                   else re.sub(r'^#{1,6} ', '##### ', re.sub(r'<!--.*?-->', '', p, flags=re.S), flags=re.M)
                   for p in parts)
    paras = [p.strip('\n') for p in re.split(r'\n\s*\n', body.strip()) if p.strip()]
    while paras and (all(TRAILER.match(line) for line in paras[-1].splitlines())
                     or re.fullmatch(r'https?://\S+', paras[-1].strip())
                     or 'Generated with' in paras[-1]):
        paras.pop()
    return '\n\n'.join(paras)


def changes(ref, after=None, most=None):
    """[(sha, date, tags, title, body)] of the first-parent commits of ref, newest first; the
    MOST newest when given."""
    span = f'{after}..{ref}' if after else ref
    out = git('log', '--first-parent', *([f'-n{int(most)}'] if most else []),
              f'--format=%H{SEP}%cs{SEP}%D{SEP}%s{SEP}%b{REC}', span)
    rows = []
    for record in out.split(REC):
        if not record.strip():
            continue
        sha, date, refs, title, body = record.lstrip('\n').split(SEP, 4)
        tags = [r.removeprefix('tag: ') for r in refs.split(', ') if r.startswith('tag: ')]
        merged = re.match(r'Merge pull request #(\d+) from ', title)
        if merged:                      # a merge commit: the title is the first line of its body
            first, _, body = body.strip().partition('\n')
            title = f'{first.strip() or title} (#{merged[1]})'
        elif re.match(r"Merge (branch|remote-tracking branch) ", title):
            continue
        rows.append((sha, date, tags, title.strip(), clean_body(body)))
    return rows


# The headings this script writes, in the language of the repository (repo_language of docs/kit.toml).
WORDS = {'en': {'release': '## Changes in {tag} ({date})', 'unreleased': '## Changes since the last release',
                'none': 'Nothing merged into main yet.'},
         'pt': {'release': '## Mudanças na {tag} ({date})', 'unreleased': '## Mudanças desde a última versão',
                'none': 'Nada entrou no main ainda.'}}


def words():
    """The headings for the language of the repository; English when it is another or unknown."""
    try:
        import tomllib
        data = tomllib.loads((ROOT / 'docs' / 'kit.toml').read_text(encoding='utf-8'))
        language = data.get('project', {}).get('repo_language') or data.get('repo_language', '')
    except (ImportError, OSError, ValueError, AttributeError):
        language = ''
    return WORDS['pt' if re.search(r'(?i)portugu|^pt\b', str(language)) else 'en']


def history(rows):
    """The lines of HISTORY.md between the markers, newest first."""
    w, out = words(), []
    for _, date, tags, title, _ in rows:
        if tags or not out:     # newest first: a tag opens the section of its release
            out += ([''] if out else []) + [w['release'].format(tag=tags[0], date=date) if tags
                                            else w['unreleased'], '']
        out.append(f'* {title}')
    return out or [w['none']]


def timeline(rows):
    """The lines of the Timeline between the markers, by day."""
    out, day = [], None
    for _, date, tags, title, body in rows:
        if date != day:
            out += ['', f'### {date}'] if out else [f'### {date}']
            day = date
        out += ['', f'#### {title}' + (f' ({", ".join(tags)})' if tags else '')]
        if body:
            out += ['', body]
    return out or [words()['none']]


def fill(path, build, ref):
    """The text of path with its markers filled, or None when it has no markers."""
    text = path.read_text(encoding='utf-8')
    found = BEGIN.search(text)
    if not found or END not in text[found.end():]:
        return None, text
    end = text.index(END, found.end())
    body = '\n'.join(build(changes(ref, found[1])))
    return text[:found.end()] + NOTE + '\n\n' + body + '\n\n' + text[end:], text


def lost(ref, most=10):
    """The numbers of the last MOST pull requests merged into REF whose commit kept the title only:
    a merge commit of GitHub's default message, or a squash with no description or the list of
    its commits ("* subject" lines)."""
    out = []
    for _, _, _, title, body in changes(ref, most=most):
        number = PR.search(title)
        if number and (not body or all(line.startswith('* ') or not line.strip() or line.startswith('  ')
                                       for line in body.splitlines())):
            out.append(int(number[1]))
    return out


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('command', nargs='?', choices=['lost'], help='lost: the pull requests whose description '
                        'did not reach main')
    parser.add_argument('--check', action='store_true', help='fail when a file lags behind main')
    parser.add_argument('--ref', help='the ref of main, instead of the default branch of origin')
    args = parser.parse_args(argv)
    try:
        git('rev-parse', '--git-dir')
    except (OSError, RuntimeError):
        print('history: no git here; write HISTORY.md and the project log by hand.')
        return 0
    if forge.service() != 'github':
        print(f'history: on {forge.service()} the fragments of changes/ and docs/log/ are the records '
              '(scripts/fragments.py); nothing built.')
        return 0
    try:
        ref = main_ref(args.ref)
        if args.command == 'lost':
            numbers = lost(ref)
            print(f'history: {", ".join(f"#{n}" for n in numbers)} reached {ref} without their description'
                  if numbers else f'history: the last pull requests on {ref} kept their description.')
            return 0
        lag = []
        for name, build in (('HISTORY.md', history), ('docs/project-log.md', timeline)):
            path = ROOT / name
            new, old = fill(path, build, ref) if path.exists() else (None, '')
            if new is None:
                print(f'history: {name} has no "<!-- records: begin -->" and "{END}" markers; nothing built.')
            elif new != old:
                lag.append(name)
                if not args.check:
                    path.write_text(new, encoding='utf-8')
    except RuntimeError as error:
        print(f'history: {error}', file=sys.stderr)
        return 2
    if args.check and lag:
        print(f'history: {", ".join(lag)} lag behind {ref}: run python3 scripts/history.py.', file=sys.stderr)
        return 1
    print(f'history: {", ".join(lag) + " built" if lag else "up to date"} from {ref}.')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
