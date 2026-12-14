#!/usr/bin/env python3
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}
"""Brings a newer version of the kit into this project, merging what the project fitted.

Usage: python3 scripts/update-kit.py TEMPLATE [--project DIR] [--dry-run] [--base OLD]
       python3 scripts/update-kit.py TEMPLATE --values   (a project of 1.0 or 1.1, before its first update)
       python3 scripts/update-kit.py --manifest          (init-project.sh)

TEMPLATE is the folder `project-template` of a copy of the kit. The
script fills it with this project's values (docs/kit.toml), the way
init-project.sh filled the template when the project began. It fills
the same way the template of the kit the project has, taken from the git
history of the copy at the commit docs/kit.toml names (or, without one,
at the first commit of the version docs/kit.md names), and merges in
three ways, file by file, with `git merge-file`:

- a file of the kit the project never changed takes the new text;
- a file the project changed and the kit did not keeps the project's;
- a file both changed gets the kit's change joined to the project's;
  where both changed the same lines, the conflict is marked
  (<<<<<<< project, >>>>>>> new kit), listed, and the script exits 1;
  scripts/check-docs.py fails until it is resolved;
- a file of the kit the project deleted stays deleted, and is listed.

REUSE.toml and docs/review.toml are merged the same way (JOINED below).
Without the old template (a copy of the kit with no history: clone it
with --filter=blob:none), the files of the kit are copied over the
project's. Either way, what is the project's is kept:

- the block of AGENTS.md between the `project` markers, the project's own
  rules, and the "not started" section once the project has started;
- the files the kit gives once and the project then owns (ONCE below),
  among them scripts/project-checks.sh and the workflows project.yml;
- the team (docs/team.toml), and .github/CODEOWNERS, which
  scripts/team.py writes again from it after the update;
- every other file: docs, records, the Second Brain, the code, and the
  skills the project added.

A project made before 1.1.0 has no docs/kit.toml: --values writes it,
reading each value where the template put it (AGENTS.md, REUSE.toml,
docs/team.toml and the other files the placeholders filled), and names
any value it could not find, for you to write by hand.

It writes docs/kit-files.tsv: each file of the kit that is now byte for
byte the template's, with its git id, so that the code review of the
change counts only what the project changed (scripts/review.py
classify). --manifest writes it from the files as they are, which
init-project.sh does when the project begins.

It prints what it changed, and the kit's files that this project has and
the template no longer does, which are left for you to judge with the
template's HISTORY.md. Review the change with `git diff` and run
scripts/check-all.sh (the update-from-template skill does both). In a
team the update is one pull request alone, of the rules class.
"""
import argparse
import filecmp
import hashlib
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib

ROOT = pathlib.Path(__file__).resolve().parent.parent      # --project changes it
# The kit's files: a folder ends with a slash.
KIT = ['AGENTS.md', 'CLAUDE.md', '.gitattributes', '.claude/', 'scripts/', '.github/', '.gitea/',
       '.gitlab-ci.yml', 'mise.toml', '.devcontainer/',
       '.pi/extensions/', '.opencode/plugins/', '.codex/', '.gemini/', '.cursor/',
       '.agents/skills/', '.agents/hooks.json', '.pi/skills/',
       '.opencodereview/prompt.md', '.opencodereview/schema.json', 'changes/README.md',
       'docs/README.md', 'docs/writing-style.md', 'docs/review.md', 'docs/kit.md', 'docs/guided.md', 'docs/profiles.tsv',
       'docs/backlog/README.md', 'docs/brain/README.md', 'docs/contracts/README.md',
       'docs/dashboard/README.md', 'docs/dashboard/sessions/README.md', 'docs/inventory/README.md',
       'docs/log/README.md', 'docs/security/README.md', 'docs/specs/README.md']
# Given once, when the project has none, and then the project's.
ONCE = {'scripts/project-checks.sh', '.github/workflows/project.yml', '.gitea/workflows/project.yml',
        'CONTRIBUTING.md', 'docs/engineering.md', '.opencodereview/rule.json',
        'docs/dashboard/reviews.tsv', 'docs/dashboard/scope.tsv'}
# Never the kit's, even inside one of its folders: CODEOWNERS is written from docs/team.toml.
NEVER = {'.claude/settings.local.json', '.github/CODEOWNERS'}
# The kit's lines, with the lines the project added kept after them.
MERGED = set()
# Given once, and then merged like a file of the kit when the update has the old template: the
# project fills them in, and the kit adds keys and paths to them.
JOINED = {'REUSE.toml', 'docs/review.toml'}
# The kit's workflow of the dashboard, not added beside a workflow of the project that deploys Pages.
PAGES_WORKFLOW = '.github/workflows/dashboard.yml'
RETIRED = set()      # skills of the kit renamed or removed, which the project did not add
# The values of init-project.sh, by their key in docs/kit.toml, their option and their placeholder.
OPTIONS = [('name', '--name', 'PROJECT_NAME'), ('summary', '--summary', 'PROJECT_SUMMARY'),
           ('owner', '--owner', 'OWNER'), ('leader', '--leader', 'LEADER'), ('repo', '--repo', 'REPO'),
           ('repo_language', '--repo-lang', 'REPO_LANGUAGE'), ('owner_language', '--owner-lang', 'OWNER_LANGUAGE'),
           ('dashboard_language', '--dashboard-lang', 'DASHBOARD_LANG'), ('timezone', '--timezone', 'TIMEZONE'),
           ('license', '--license', 'LICENSE'), ('dashboard_url', '--dashboard-url', 'DASHBOARD_URL'),
           ('year', '--year', 'YEAR')]
PROJECT = re.compile(r'<!-- project begin.*?<!-- project end -->', re.S)
NOT_STARTED = re.compile(r'<!-- kit:not-started begin -->.*?<!-- kit:not-started end -->\n*', re.S)


def values():
    """The values of docs/kit.toml and the kit's commit it names (None without one), or the reason
    they cannot be read."""
    path = ROOT / 'docs' / 'kit.toml'
    try:
        data = tomllib.loads(path.read_text(encoding='utf-8'))
    except (OSError, tomllib.TOMLDecodeError) as e:
        sys.exit(f'update-kit.py: {path.relative_to(ROOT)} cannot be read ({e}). A project made before '
                 '1.1.0 has none: run `python3 scripts/update-kit.py TEMPLATE --values` first.')
    project, agents = data.get('project', {}), data.get('agents', {})
    missing = [key for key, _, _ in OPTIONS if key not in project]
    if missing:
        sys.exit(f'update-kit.py: docs/kit.toml has no {", ".join(missing)} in [project]')
    odd = [key for key, _, _ in OPTIONS if re.search(r'[\x00-\x1f\x7f]', str(project[key]))]
    if odd:         # S-038: the values fill the comments of the scripts, where a line break would make code
        sys.exit(f'update-kit.py: in docs/kit.toml, {", ".join(odd)} has a line break or another control character')
    commit = data.get('kit', {}).get('commit')
    if commit is not None and not re.fullmatch(r'[0-9a-f]{7,64}', str(commit)):    # given to git as a ref
        sys.exit(f'update-kit.py: in docs/kit.toml, commit is not the id of a commit: {commit!r}')
    return project, agents, commit


def render(template, project, agents, into):
    """The template filled with the project's values, in the folder `into`."""
    shutil.copytree(template, into, symlinks=True, ignore=shutil.ignore_patterns('.git', '__pycache__'))
    args = ['bash', str(into / 'init-project.sh'), '--tools', str(agents.get('tools', 'all'))]
    for key, option, _ in OPTIONS:
        if key != 'year':
            args += [option, str(project[key])]
    if agents.get('copy_skills'):
        args.append('--copy')
    env = {**os.environ, 'KIT_INSTALLER': '1', 'GIT_CEILING_DIRECTORIES': str(into.parent)}
    done = subprocess.run(args + ['--year', str(project['year']), '--render'], cwd=into, capture_output=True,
                          text=True, stdin=subprocess.DEVNULL, env=env)
    if done.returncode == 2 and 'unknown option' in done.stderr:
        # A template before 1.1.0 has no --render: it is filled whole, as when a project began.
        done = subprocess.run(args, cwd=into, capture_output=True, text=True, stdin=subprocess.DEVNULL, env=env)
    if done.returncode != 0:
        sys.exit(f'update-kit.py: the template could not be filled:\n{done.stdout}{done.stderr}')


def old_template(template, version, into, commit=None):
    """The template of the kit as the project has it, unfilled, from the git history of the copy of the
    kit: at COMMIT (docs/kit.toml) or, without it, at the first commit of VERSION; None when the copy
    has no history to take it from."""
    kit = template.parent

    def archive(ref):
        return subprocess.run(['git', '-C', str(kit), 'archive', ref, 'project-template'], capture_output=True)

    tar = archive(commit) if commit else None
    if (not tar or tar.returncode) and version:
        # Only near the project's: one version spans the commits of a phase. A project made by install.sh
        # from 1.1.0 on names its commit, and each update names the next one.
        found = subprocess.run(['git', '-C', str(kit), 'log', '--reverse', '--format=%H',
                                f'-S| Kit version | {version} |', '--', 'project-template/docs/kit.md'],
                               capture_output=True, text=True)
        first = found.stdout.split()[0] if found.returncode == 0 and found.stdout.split() else None
        tar = archive(first) if first else None
    if not tar or tar.returncode:
        return None
    (into / 'old').mkdir()
    subprocess.run(['tar', '-x', '-C', str(into / 'old')], input=tar.stdout, check=True)
    return into / 'old' / 'project-template'


def base_template(template, version, project, agents, into, commit=None):
    """The template of the project's kit version, filled like the new one: the base of the three-way
    merge. None when the copy of the kit has no git history to take it from."""
    old = old_template(template, version, into, commit)
    if old is None:
        return None
    try:
        render(old, project, agents, into / 'base')
    except SystemExit:          # a template too old to be filled by these values: no base
        return None
    return into / 'base'


PLACEHOLDER = re.compile(r'\{\{([A-Z_]+)\}\}')
# The files where init-project.sh writes the values, read back by --values.
SOURCES = ['AGENTS.md', 'REUSE.toml', 'docs/team.toml', 'docs/dashboard/config.toml', 'docs/dashboard/README.md',
           'docs/README.md',
           '.opencodereview/prompt.md', 'docs/project-log.md', 'scripts/review.py']
# The agents init-project.sh set up, by a file each leaves.
TOOLS = [('codex', ['.codex/hooks.json']), ('pi', ['.pi/extensions']), ('opencode', ['.opencode/plugins']),
         ('antigravity', ['.agents/hooks.json', '.gemini/settings.json']),     # Gemini CLI before 1.1.0
         ('copilot', ['.github/hooks']), ('cursor', ['.cursor/hooks.json'])]


def guess(template):
    """The values of init-project.sh read back from this project's files: each line of TEMPLATE that
    holds placeholders, with some text of its own around them, is matched with the project's lines."""
    found = {}
    for rel in SOURCES:
        old, mine = template / rel, ROOT / rel
        if not old.is_file() or not mine.is_file():
            continue
        lines = mine.read_text(encoding='utf-8', errors='replace').splitlines()
        for line in old.read_text(encoding='utf-8', errors='replace').splitlines():
            parts = PLACEHOLDER.split(line)          # text, key, text, key, ... text
            keys = parts[1::2]
            if not keys or all(k in found for k in keys) or len(''.join(parts[::2]).strip()) < 6:
                continue                             # too little text around them to know the line
            rx = re.compile(''.join(re.escape(x) if i % 2 == 0 else f'(?P<g{i}>.+?)'
                                    for i, x in enumerate(parts)) + r'\Z')
            for candidate in lines:
                m = rx.match(candidate)
                if m:
                    for i in range(1, len(parts), 2):
                        found.setdefault(parts[i], m.group(f'g{i}'))
                    break
    return found


def write_values(project, agents):
    """docs/kit.toml, from the values given."""
    def quote(v):
        return 'true' if v is True else 'false' if v is False else json.dumps(str(v), ensure_ascii=False)
    text = ('# The values init-project.sh filled the template with. scripts/update-kit.py fills\n'
            '# each new version of the kit with them; change one here, and the next update uses it.\n'
            '[project]\n' + ''.join(f'{k} = {quote(project[k])}\n' for k, _, _ in OPTIONS if k in project)
            + '\n[agents]\n' + ''.join(f'{k} = {quote(v)}\n' for k, v in agents.items())
            # A project made before the profiles gets the default, guided (docs/kit.md).
            + '\n[kit]\n# guided or frontier (docs/kit.md, "Profiles"): change it here when the model changes.\n'
            + 'profile = "guided"\n')
    (ROOT / 'docs').mkdir(exist_ok=True)
    (ROOT / 'docs' / 'kit.toml').write_text(text, encoding='utf-8')


def values_cmd(template):
    """--values: docs/kit.toml for a project made before it existed; 1 when a value was not found."""
    if (ROOT / 'docs' / 'kit.toml').exists():
        sys.exit('update-kit.py: docs/kit.toml exists already; change a value there by hand.')
    with tempfile.TemporaryDirectory() as tmp:
        old = old_template(template, version_of(ROOT), pathlib.Path(tmp)) or template
        found = guess(old)
    project = {k: found[p] for k, _, p in OPTIONS if p in found}
    have = [tool for tool, paths in TOOLS if any((ROOT / path).exists() for path in paths)]
    agents = {'tools': 'all' if len(have) == len(TOOLS) else ','.join(['claude'] + have),
              'copy_skills': (ROOT / '.agents' / 'skills').is_dir() and not (ROOT / '.agents' / 'skills').is_symlink()}
    write_values(project, agents)
    missing = [k for k, _, _ in OPTIONS if k not in project]
    print('docs/kit.toml written: ' + ', '.join(f'{k} = {project[k]}' for k, _, _ in OPTIONS if k in project) + '.')
    if missing:
        print(f'Not found: {", ".join(missing)}. Write them in [project] of docs/kit.toml, as init-project.sh '
              'was given them, then run the update.')
        return 1
    return 0


def merge(mine, base, new):
    """The project's file with the kit's change from base to new: (text, conflicts), or None for a
    file git cannot merge (binary)."""
    done = subprocess.run(['git', 'merge-file', '-p', '-L', 'project', '-L', 'old kit', '-L', 'new kit',
                           str(mine), str(base), str(new)], capture_output=True)
    if done.returncode < 0 or done.returncode > 127 or b'\0' in done.stdout:
        return None
    return done.stdout, done.returncode


def version_of(folder):
    kit_md = folder / 'docs' / 'kit.md'
    found = re.search(r'^\| Kit version \| (\S+) \|$', kit_md.read_text(encoding='utf-8'), re.M) \
        if kit_md.exists() else None
    return found.group(1) if found else None


def pages_elsewhere():
    """Whether a workflow of the project already publishes a site with GitHub Pages."""
    return any('actions/deploy-pages' in w.read_text(encoding='utf-8', errors='replace')
               for w in (ROOT / '.github' / 'workflows').glob('*.y*ml') if w.name != PAGES_WORKFLOW.rsplit('/')[-1])


def is_kit(rel):
    return rel not in NEVER and any(rel == k or rel + '/' == k or (k.endswith('/') and rel.startswith(k))
                                    for k in KIT)


def blob(path):
    data = path.read_bytes()
    return hashlib.sha1(b'blob %d\0' % len(data) + data).hexdigest()


def write_manifest(names):
    """docs/kit-files.tsv: the files of the kit, as the kit gave them, and their git ids."""
    rows = [f'{rel}\t{blob(ROOT / rel)}' for rel in sorted(set(names))
            if (ROOT / rel).is_file() and not (ROOT / rel).is_symlink()]
    (ROOT / 'docs').mkdir(exist_ok=True)
    (ROOT / 'docs' / 'kit-files.tsv').write_text(
        '# The files of the kit as its last update copied them, with their git ids: a change\n'
        '# that leaves one as it is needs no review here (scripts/review.py classify).\n'
        '# Written by scripts/update-kit.py; never by hand.\n' + ''.join(r + '\n' for r in rows), encoding='utf-8')


COMMIT_LINES = re.compile(r'^# The commit of the kit this project has.*\n|^commit = .*\n', re.M)


def record_commit(template):
    """Names in docs/kit.toml the kit's commit just brought in, the base of the next update; takes the
    name out when the copy of the kit has none, or changes not committed in its template."""
    def kit_git(*args):
        return subprocess.run(['git', '-C', str(template.parent), *args], capture_output=True, text=True)
    head = kit_git('rev-parse', 'HEAD')
    dirty = kit_git('status', '--porcelain', '--', 'project-template').stdout.strip()
    path = ROOT / 'docs' / 'kit.toml'
    text = COMMIT_LINES.sub('', path.read_text(encoding='utf-8'))
    if head.returncode == 0 and not dirty:
        line = f'# The commit of the kit this project has; scripts/update-kit.py writes it.\ncommit = "{head.stdout.strip()}"\n'
        text = text.replace('[kit]\n', '[kit]\n' + line, 1) if '[kit]\n' in text else text + '\n[kit]\n' + line
    path.write_text(text, encoding='utf-8')


def kit_now():
    """The files of the kit in this project, by the list KIT."""
    found = [k for k in KIT if not k.endswith('/') and (ROOT / k).is_file()]
    for k in KIT:
        if k.endswith('/') and (ROOT / k).is_dir() and not (ROOT / k).is_symlink():
            found += [f.relative_to(ROOT).as_posix() for f in (ROOT / k).rglob('*') if f.is_file()
                      and '__pycache__' not in f.parts]
    return [rel for rel in found if is_kit(rel) and rel not in ONCE and rel != 'AGENTS.md' and not any(p.is_symlink() for p in (ROOT / rel).parents
                                                             if ROOT in p.parents)]


def agents_text(new, old):
    """The template's AGENTS.md with this project's own block, and without the
    "not started" section once the project has started."""
    block = PROJECT.search(old)
    if block and PROJECT.search(new):
        new = PROJECT.sub(lambda _: block.group(0), new, count=1)
    elif block:
        new = new.rstrip('\n') + '\n\n## This project\n\n' + block.group(0) + '\n'
    if not NOT_STARTED.search(old):
        new = NOT_STARTED.sub('', new)
    return new


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('template', type=pathlib.Path, nargs='?')
    ap.add_argument('--manifest', action='store_true', help='only write docs/kit-files.tsv from the files as they are')
    ap.add_argument('--values', action='store_true', help='write docs/kit.toml from the project\'s files, '
                    'for a project made before it existed')
    ap.add_argument('--project', type=pathlib.Path, help='the project to update (default: the one of this script)')
    ap.add_argument('--dry-run', action='store_true', help='say what would change, and change nothing')
    ap.add_argument('--base', type=pathlib.Path, help='the template of the project\'s kit, already filled '
                    '(default: taken from the git history of the kit\'s copy)')
    args = ap.parse_args()
    global ROOT
    if args.project:
        ROOT = args.project.resolve()
    if args.manifest:
        write_manifest(kit_now())
        return
    if (ROOT / 'init-project.sh').exists():      # the scripts of the kit's own template, run in place
        sys.exit(f'update-kit.py: {ROOT} is a template, not a project: run the project\'s own '
                 'scripts/update-kit.py, or give --project DIR')
    if not args.template:
        ap.error('the folder project-template of the kit is needed')
    template = args.template.resolve()
    if not (template / 'init-project.sh').is_file() or not (template / 'AGENTS.md').is_file():
        sys.exit(f'update-kit.py: {args.template} is not the folder project-template of the kit')
    if args.values:
        return values_cmd(template)
    project, agents, commit = values()
    changed, added, gone, verbatim, merged, conflicts, declined = [], [], [], [], [], [], []
    with tempfile.TemporaryDirectory() as tmp:
        new = pathlib.Path(tmp) / 'template'
        render(template, project, agents, new)
        old = args.base.resolve() if args.base else base_template(template, version_of(ROOT), project, agents,
                                                                   pathlib.Path(tmp), commit)
        if old is None:
            print('No template of the kit ' + (version_of(ROOT) or '?') + ' in the history of this copy: the kit\'s '
                  'files are copied over the project\'s (clone the kit with --filter=blob:none to merge them).')
        for path in sorted(new.rglob('*')):
            rel = path.relative_to(new).as_posix()
            if path.is_dir() and not path.is_symlink() or not is_kit(rel) and rel not in ONCE | JOINED:
                continue
            mine = ROOT / rel
            if (rel in ONCE or rel in JOINED and not (old and (old / rel).is_file())) \
                    and (mine.exists() or mine.is_symlink()):     # without a base to merge with, the project's stays
                continue
            if path.is_symlink():
                if not mine.exists() and not mine.is_symlink():
                    added.append(rel)
                    if not args.dry_run:
                        mine.parent.mkdir(parents=True, exist_ok=True)
                        mine.symlink_to(path.readlink())
                continue
            if mine.is_symlink() or any(p.is_symlink() for p in mine.parents if ROOT in p.parents):
                continue        # inside a link to the skills: copied through .claude/skills
            if rel == 'AGENTS.md' and mine.is_file():
                text = agents_text(path.read_text(encoding='utf-8'), mine.read_text(encoding='utf-8'))
                if text != mine.read_text(encoding='utf-8'):
                    changed.append(rel)
                    if not args.dry_run:
                        mine.write_text(text, encoding='utf-8')
                continue
            if old and not mine.exists() and (old / rel).is_file():
                declined.append(rel)        # the project deleted a file of the kit: it stays deleted
                continue
            if rel == PAGES_WORKFLOW and not mine.exists() and pages_elsewhere():
                declined.append(rel)        # two workflows that deploy Pages replace each other's site
                continue
            if old and mine.is_file() and (old / rel).is_file() and not filecmp.cmp(old / rel, mine, shallow=False) \
                    and not filecmp.cmp(path, mine, shallow=False):    # already the new text: nothing to merge
                if filecmp.cmp(old / rel, path, shallow=False):
                    continue                # the kit did not change it: the project's text stays
                out = merge(mine, old / rel, path)
                if out is not None:
                    text, conflicted = out
                    (conflicts if conflicted else merged).append(rel)
                    if not args.dry_run:
                        mine.write_bytes(text)
                    continue
            if rel in MERGED and mine.is_file() and not old:   # with a base, the merge above does it
                kit_lines = path.read_text(encoding='utf-8').splitlines()
                own = [line for line in mine.read_text(encoding='utf-8').splitlines() if line not in kit_lines]
                text = '\n'.join(kit_lines + own) + '\n'
                if text != mine.read_text(encoding='utf-8'):
                    changed.append(rel)
                    if not args.dry_run:
                        mine.write_text(text, encoding='utf-8')
                continue
            if is_kit(rel):
                verbatim.append(rel)
            if mine.is_file() and filecmp.cmp(path, mine, shallow=False):
                continue
            (changed if mine.exists() else added).append(rel)
            if not args.dry_run:
                mine.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(path, mine)
        mine_kit = [ROOT / k for k in KIT if not k.endswith('/') and (ROOT / k).is_file()]
        mine_kit += [f for k in KIT if k.endswith('/') and (ROOT / k).is_dir() and not (ROOT / k).is_symlink()
                     for f in (ROOT / k).rglob('*')]
        for mine in sorted(mine_kit):
            rel = mine.relative_to(ROOT).as_posix()
            if ('__pycache__' in mine.parts or mine.is_dir()
                    or not is_kit(rel) or rel in ONCE or rel in MERGED or (new / rel).exists() or (new / rel).is_symlink()):
                continue
            if rel.startswith('.claude/skills/') and not (new / pathlib.Path(rel).parts[0] / 'skills'
                                                          / pathlib.Path(rel).parts[2]).exists() \
                    and pathlib.Path(rel).parts[2] not in RETIRED:
                continue        # a skill the project added
            gone.append(rel)
    if not args.dry_run:
        write_manifest(verbatim)
        record_commit(template)
    if not args.dry_run and (ROOT / '.github' / 'CODEOWNERS').exists():      # from docs/team.toml, by the new kit
        subprocess.run([sys.executable, 'scripts/team.py', 'codeowners', '--write'], cwd=ROOT, capture_output=True)
    if not args.dry_run and 'docs/brain/README.md' in changed + added + merged + conflicts:
        subprocess.run([sys.executable, 'scripts/brain.py', 'index'], cwd=ROOT,
                       capture_output=True)
        brain = 'docs/brain/README.md'
        if brain in conflicts and '<<<<<<< project' not in (ROOT / brain).read_text(encoding='utf-8'):
            conflicts.remove(brain)     # the conflict was in the index of notes, which brain.py writes again
            merged.append(brain)
    verb = 'would change' if args.dry_run else 'changed'
    print(f'The kit {version_of(template) or "?"}: {len(changed)} files {verb}, '
          f'{len(added)} {"would be " if args.dry_run else ""}added.')
    for label, names in (('Changed', changed), ('Added', added),
                         ('Merged: the kit\'s change joined to what the project fitted', merged),
                         ('In conflict: the kit and the project changed the same lines; resolve the '
                          'markers <<<<<<< ======= >>>>>>>', conflicts),
                         ('Left out: deleted by the project, or a dashboard.yml beside a workflow of the project '
                          'that already deploys Pages (build the page there: docs/dashboard/README.md)', declined),
                         ('In this project, not in the template (yours, or removed from the kit: '
                          'see its HISTORY.md)', gone)):
        if names:
            print(f'{label}:\n  ' + '\n  '.join(names))
    if not args.dry_run and (changed or added or merged or conflicts):
        print('Next: review it with `git diff`, then run scripts/check-all.sh.')
    return 1 if conflicts else 0


if __name__ == '__main__':
    sys.exit(main())
