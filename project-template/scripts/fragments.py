#!/usr/bin/env python3
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}
"""The fragments of HISTORY.md (changes/) and of the project log (docs/log/).

Usage:
  scripts/fragments.py check               every fragment has the form below; exit 1 when one does not
  scripts/fragments.py history VERSION [--date YYYY-MM-DD]
                                           folds changes/ into HISTORY.md as the section of the
                                           release, and deletes the fragments
  scripts/fragments.py log                 folds docs/log/ into the timeline of the project log,
                                           newest first, and deletes the fragments

Two pull requests that both add a line at the top of HISTORY.md conflict
on GitHub, whose merge button does not read .gitattributes. So each set
of tasks writes its own files instead, named `YYYY-MM-DD-BRANCH.md` (the
slashes of the branch become dashes), and no two of them touch the same
file:

- `changes/NAME.md`: its HISTORY lines, `* Added:`, `* Changed:`,
  `* Fixed:` or `* Removed:`, a line that goes on indented;
- `docs/log/NAME.md`: its timeline entry, from `### YYYY-MM-DD: title`.

A release folds the first; the close of a phase folds the second. A
section of HISTORY.md still headed "(unreleased)" is taken into the
release too, so that a history written before the fragments is kept.
"""

import argparse
import datetime
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
CHANGES = ROOT / 'changes'
LOG_DIR = ROOT / 'docs' / 'log'
HISTORY = ROOT / 'HISTORY.md'
LOG = ROOT / 'docs' / 'project-log.md'
CHANGE_LINE = re.compile(r'\* (Added|Changed|Fixed|Removed): \S')
LOG_HEADING = re.compile(r'### \d{4}-\d{2}-\d{2}: \S')
VERSION = re.compile(r'\d+\.\d+\.\d+')


def fragments(folder):
    """The fragment files of FOLDER, oldest first by name, without its README."""
    return sorted(p for p in folder.glob('*.md') if p.name != 'README.md') if folder.is_dir() else []


def problems():
    out = []
    for p in fragments(CHANGES):
        lines = [x for x in p.read_text(encoding='utf-8').splitlines() if x.strip()]
        bad = [x for x in lines if not CHANGE_LINE.match(x) and not x.startswith('  ')]
        if not lines or bad:
            out.append(f'{p.relative_to(ROOT)}: each line starts with "* Added:", "* Changed:", '
                       '"* Fixed:" or "* Removed:", or goes on indented'
                       + (f' (not: {bad[0][:60]!r})' if bad else ''))
    for p in fragments(LOG_DIR):
        first = p.read_text(encoding='utf-8').lstrip('\n').split('\n', 1)[0]
        if not LOG_HEADING.match(first):
            out.append(f'{p.relative_to(ROOT)}: starts with "### YYYY-MM-DD: title" (not: {first[:60]!r})')
    return out


def body(paths):
    """The text of the fragments, newest first, each ending in one newline."""
    return ''.join(p.read_text(encoding='utf-8').strip('\n') + '\n' for p in reversed(paths))


def fold_history(text, version, date, new):
    """TEXT of HISTORY.md with the section of VERSION above the first section.

    NEW is the lines of the fragments; the lines of a first section headed
    "(unreleased)" follow them, and that heading goes. ValueError when the
    version has a section already or there is nothing to release.
    """
    if re.search(rf'^## Changes in {re.escape(version)} \((?!unreleased\))', text, re.M):
        raise ValueError(f'HISTORY.md has a section for {version} already')
    end = text.find('<!-- records: end -->')     # what scripts/history.py writes stays above
    built, text = (text[:text.index('\n', end) + 1], text[text.index('\n', end) + 1:]) if end >= 0 else ('', text)
    head, sep, rest = text.partition('\n## ')
    old = ''
    if sep and rest.split('\n', 1)[0].endswith('(unreleased)'):
        section, _, after = rest.partition('\n## ')
        old = section.split('\n', 1)[1].strip('\n') + '\n' if '\n' in section else ''
        rest = after
        sep = '\n## ' if after else ''
    lines = new + old
    if not lines.strip():
        raise ValueError('there is nothing to release: changes/ has no fragment')
    section = f'## Changes in {version} ({date})\n\n{lines}'
    return built + (head.rstrip('\n') + '\n\n' if head.strip() or not built else '\n') + section \
        + ('\n## ' + rest if sep else '')


def fold_log(text, entries):
    """TEXT of the project log with ENTRIES at the top of its timeline; ValueError without one."""
    match = re.search(r'^## Timeline\n+', text, re.M)
    if not match:
        raise ValueError('docs/project-log.md has no "## Timeline" heading')
    # A fragment links from docs/log/, the log from docs/: one level less.
    entries = entries.replace('](../', '](')
    at = match.end()
    end = text.find('<!-- records: end -->', at)     # below what scripts/history.py writes
    if end >= 0 and '\n## ' not in text[at:end]:
        at = text.index('\n', end) + 1
        return text[:at] + '\n' + entries + text[at:]
    return text[:at] + entries + '\n' + text[at:]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest='command', required=True)
    sub.add_parser('check')
    h = sub.add_parser('history')
    h.add_argument('version')
    h.add_argument('--date', default=datetime.date.today().isoformat())
    sub.add_parser('log')
    args = ap.parse_args()

    found = problems()
    for p in found:
        print(p, file=sys.stderr)
    if found:
        sys.exit(1)
    try:
        if args.command == 'history':
            if not VERSION.fullmatch(args.version):
                raise ValueError(f'{args.version} is not a version like 1.2.0')
            datetime.date.fromisoformat(args.date)
            paths = fragments(CHANGES)
            HISTORY.write_text(fold_history(HISTORY.read_text(encoding='utf-8'), args.version,
                                            args.date, body(paths)), encoding='utf-8')
        elif args.command == 'log':
            paths = fragments(LOG_DIR)
            if not paths:
                print('docs/log/ has no fragment: nothing to fold')
                return
            LOG.write_text(fold_log(LOG.read_text(encoding='utf-8'), '\n'.join(
                p.read_text(encoding='utf-8').strip('\n') + '\n' for p in reversed(paths))), encoding='utf-8')
        else:
            print('The fragments are in order')
            return
    except ValueError as e:
        sys.exit(f'fragments.py: {e}')
    for p in paths:
        p.unlink()
    print(f'{len(paths)} fragment(s) folded into {"HISTORY.md" if args.command == "history" else "docs/project-log.md"}')


if __name__ == '__main__':
    main()
