#!/usr/bin/env bash
# Tests the kit the way it is used: makes a project from the template in a
# temporary folder, runs its checks, its state report and its dashboard,
# tries each guard on the mistake it exists for, and installs the
# user-level files in a temporary home. Run it before pushing a change to
# the kit; the CI runs it too.
#
# Usage: tools/test-kit.sh
#
# It stops at the first failure and names it. Needs bash, git and python3
# 3.11 or later; the licence check runs when `reuse` is installed.

set -euo pipefail
KIT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
export GIT_AUTHOR_NAME=Tester GIT_AUTHOR_EMAIL=tester@example.invalid
export GIT_COMMITTER_NAME=Tester GIT_COMMITTER_EMAIL=tester@example.invalid
# No real service: the GitHub CLI of this machine, if signed in, is signed out for the test.
unset GH_TOKEN GITHUB_TOKEN GH_ENTERPRISE_TOKEN
export GH_CONFIG_DIR="$WORK/gh-config"

step() { printf '\n==> %s\n' "$1"; }
fail() { printf 'FAILED: %s\n' "$1" >&2; exit 1; }
# must_fail "what the guard should catch" "text expected in its message" command...
must_fail() {
    local what=$1 expect=$2 out; shift 2
    if out=$("$@" 2>&1); then fail "$what was not caught"; fi
    grep -qF -- "$expect" <<<"$out" || fail "$what was caught, but the message lacks \"$expect\": $out"
    echo "caught: $what"
}
has() { grep -qF -- "$2" <<<"$1" || fail "expected \"$2\" in: $1"; }

step 'The copies of the skills and the rules are in step'
python3 "$KIT/tools/build-kit.py" --check
# A rule that changes makes its copies stale until each is brought in step.
mkdir -p "$WORK/kit-copy" && (cd "$KIT" && git ls-files -z | xargs -0 tar -cf - 2>/dev/null) | tar -xf - -C "$WORK/kit-copy"
cp "$KIT/tools/build-kit.py" "$KIT/tools/in-step.tsv" "$WORK/kit-copy/tools/"
sed -i 's/^1\. Start from what is known\./1. Start from what is known first./' \
    "$WORK/kit-copy/project-template/AGENTS.md"
must_fail 'a changed rule with its copies as they were' 'LEIA-ME.md restates rules' \
    python3 "$WORK/kit-copy/tools/build-kit.py" --check
python3 "$WORK/kit-copy/tools/build-kit.py" --stamp user-level/AGENTS.global.md desktop/project-instructions.md \
    README.md LEIA-ME.md >/dev/null
python3 "$WORK/kit-copy/tools/build-kit.py" --check >/dev/null || fail 'the copies brought in step'
rm -rf "$WORK/kit-copy"
python3 - "$KIT" <<'PY'
import json, pathlib, re, runpy, sys
kit = pathlib.Path(sys.argv[1])
skills = sorted(p.name for p in (kit / 'project-template/.claude/skills').iterdir() if (p / 'SKILL.md').is_file())
problems = []
for name in skills:
    text = (kit / 'project-template/.claude/skills' / name / 'SKILL.md').read_text(encoding='utf-8')
    m = re.match(r'---\nname: (.+)\ndescription: (.+)\n---\n', text)
    if not m or m.group(1) != name:
        problems.append(f'{name}: the header must give name: {name} and a description on one line')
    elif not m.group(2).startswith('Use ') or len(m.group(2)) > 1024:
        problems.append(f'{name}: the description must start with "Use" and stay under 1024 characters')
    # A skill taken from outside keeps its text as written (docs/kit.md, "Outside skills").
    if len(text.splitlines()) > 70 and name not in ('security-audit',):
        problems.append(f'{name}: longer than 70 lines; move detail to a page of docs')
# S-053: a chat with no terminal, in a team, proposes in text and leaves the approval to the person.
desk = (kit / 'desktop/project-instructions.md').read_text(encoding='utf-8')
if 'never as decided' not in desk or 'approval myself on the service' not in desk:
    problems.append('desktop/project-instructions.md lost the role of a member of a team')
# Every skill is named where an agent or the owner learns that it exists.
for page in ('project-template/docs/guided.md', 'README.md', 'LEIA-ME.md', 'desktop/project-instructions.md'):
    text = (kit / page).read_text(encoding='utf-8')
    problems += [f'{page} does not name the skill {name}' for name in skills if name not in text]
count = (kit / 'project-template/TEMPLATE.md').read_text(encoding='utf-8')
words = ['zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten', 'eleven',
         'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty',
         'twenty-one', 'twenty-two', 'twenty-three', 'twenty-four', 'twenty-five', 'twenty-six', 'twenty-seven',
         'twenty-eight', 'twenty-nine', 'thirty', 'thirty-one', 'thirty-two', 'thirty-three']
if f'{words[len(skills)]} skills' not in count:
    problems.append(f'project-template/TEMPLATE.md does not say "{words[len(skills)]} skills"')
json.loads((kit / 'project-template/.claude/settings.json').read_text(encoding='utf-8'))
version = re.search(r'\| Kit version \| (\S+) \|', (kit / 'project-template/docs/kit.md').read_text(encoding='utf-8'))
history = (kit / 'HISTORY.md').read_text(encoding='utf-8')
# Two pull requests open at once can both take the next version: the one
# merged second takes the one after (AGENTS.md, "Two kits in one repository").
versions = [tuple(map(int, v.split('.'))) for v in re.findall(r'^## Changes in (\d+\.\d+\.\d+) ', history, re.M)]
if not version or not versions or versions[0] != tuple(map(int, version.group(1).split('.'))):
    problems.append('the kit version of project-template/docs/kit.md is not the first heading of HISTORY.md')
# The Co-op kit's versions come first, then the original's, from the one
# docs/kit.md says the kit stands on: each run is checked on its own.
original = re.search(r'\| Original \| Project Kit (\d+\.\d+\.\d+) ', (kit / 'project-template/docs/kit.md').read_text(encoding='utf-8'))
original = original and tuple(map(int, original.group(1).split('.')))
if not original or original not in versions:
    problems.append('the version of the original in project-template/docs/kit.md has no heading in HISTORY.md')
cut = versions.index(original) if original in versions else len(versions)
if any(part != sorted(set(part), reverse=True) for part in (versions[:cut], versions[cut:])):
    problems.append('HISTORY.md: a version has two headings, or they are out of order; take the next version')
# A line merged from the original that names its command, folder,
# variables or markers must be about the original: a Co-op line that kept
# one would act on the original's copy on a machine with both kits.
old_names = re.compile(r'agent-kit|AGENT_KIT_|agent-project-kit')  # the original's
product = [kit / 'install.sh', kit / 'desktop/project-instructions.md'] + [kit / n for n in (
    'INSTALL.md', 'INSTALACAO.md', 'INSTALL-AGENT.md', 'OTHER-MODELS.md', 'OUTROS-MODELOS.md', 'README.md', 'LEIA-ME.md')]
for folder in ('user-level', 'project-template', 'tools'):
    product += [p for p in sorted((kit / folder).rglob('*')) if p.is_file()]
for path in product:
    try:
        lines = path.read_text(encoding='utf-8').splitlines()
    except UnicodeDecodeError:
        continue
    for n, line in enumerate(lines, 1):
        if old_names.search(line) and not re.search(r'original|co-?op', line, re.I):
            problems.append(f'{path.relative_to(kit)}:{n} names the original kit\'s command, variables or markers; use the Co-op one')
size = len((kit / 'project-template/AGENTS.md').read_bytes())
if size > 8000:
    problems.append(f'project-template/AGENTS.md is {size} bytes; it is read every session, keep it under 8000')
# S-088 (AC-2): the shorter rules keep every rule of a team.
rules = (kit / 'project-template/AGENTS.md').read_text(encoding='utf-8')
for words in ('claim-work', 'sync-with-main', 'handoff-work', 'propose-change', 'change-contract',
              'review-peer-change', 'split-work', 'distribute-work', 'join-project', 'Silence is never agreement',
              'names approve the pull request', 'in their language (`docs/team.toml`)'):
    if words not in rules:
        problems.append(f'project-template/AGENTS.md lost a rule of a team: "{words}"')
# The closing message of init-project.sh is an unquoted heredoc: a backquote
# in it runs a command (it once ran `claude setup-token`).
init = (kit / 'project-template/init-project.sh').read_text(encoding='utf-8')
message = re.search(r'cat <<MSG\n(.*?)\nMSG\n', init, re.S)
if not message or '`' in message.group(1) or '$(' in message.group(1):
    problems.append('init-project.sh: its closing message must hold no backquote or $( ), which would run')
# The dashboard says every sentence in every language it offers.
labels = runpy.run_path(str(kit / 'project-template/scripts/dashboard.py'), run_name='kit')['LABELS']
for lang, words in labels.items():
    if set(words) != set(labels['en']):
        problems.append(f'dashboard.py: the labels of {lang} and en differ in {sorted(set(words) ^ set(labels["en"]))}')
if problems:
    sys.exit('\n'.join(problems))
print(f'{len(skills)} skills named everywhere; kit version {version.group(1)}; AGENTS.md {size} bytes')
PY

step 'The pages of the kit pass the prose check of the template'
# B-056: the kit's own pages, as the original checks them.
(cd "$KIT" && python3 project-template/scripts/check-prose.py README.md LEIA-ME.md INSTALL.md INSTALACAO.md \
    INSTALL-AGENT.md OTHER-MODELS.md OUTROS-MODELOS.md site/index.html site/en/index.html \
    site/manual/index.html site/en/manual/index.html site/guias/index.html site/en/guides/index.html) \
    || fail 'a page of the kit fails the prose check'

step 'The landing page builds from the repository'
python3 "$KIT/tools/build-site.py" --out "$WORK/site" >/dev/null
page=$(cat "$WORK/site/index.html")
# The last version released, with its date: an unreleased one is not shown.
has "$page" "v$(sed -nE 's/^## Changes in ([^ ]+) \([0-9]{4}-[0-9]{2}-[0-9]{2}\)$/\1/p' "$KIT/HISTORY.md" | head -n1)<"
has "$page" "data-count=\"$(find "$KIT/project-template/.claude/skills" -name SKILL.md | wc -l | tr -d ' ')\""
has "$page" 'class="brick brick-project"'
has "$(cat "$WORK/site/en/index.html")" 'lang="en"'
grep -q '{{' "$WORK/site/en/index.html" && fail 'the English landing page kept a {{placeholder}}'
grep -q '{{' <<<"$page" && fail 'the landing page kept a {{placeholder}}'
for ref in $(grep -oE '(src|href)="(img|fonts)/[^"]+"' <<<"$page" | sed -E 's/^[a-z]+="//; s/"$//' | sort -u); do
    [ -f "$WORK/site/$ref" ] || fail "the landing page links to $ref, which the build did not copy"
done
# The guides: built in both languages, every local link and anchor resolves.
python3 - "$WORK/site" "$KIT" <<'PYG' || fail 'the guides and the manual'
import pathlib, re, sys
site = pathlib.Path(sys.argv[1])
for page in ('guias/index.html', 'en/guides/index.html', 'index.html', 'en/index.html',
             'manual/index.html', 'en/manual/index.html', 'manual/time/index.html',
             'en/manual/team/index.html'):
    path = site / page
    text = path.read_text(encoding='utf-8')
    assert '{{' not in text, f'{page} kept a placeholder'
    ids = set(re.findall(r'\sid="([^"]+)"', text))
    for ref in re.findall(r'(?:src|href|srcset)="([^"#:?]*)(?:#([^"]*))?"', text):
        target, anchor = ref
        if target.startswith(('http', 'mailto')) or target.startswith('{{'):
            continue
        dest = (path.parent / target).resolve()
        if dest.is_dir():
            dest = dest / 'index.html'
        assert dest.exists(), f'{page} links to {target}, which the build did not make'
        if anchor:
            other = ids if dest == path.resolve() else set(re.findall(r'\sid="([^"]+)"', dest.read_text(encoding='utf-8')))
            assert anchor in other, f'{page} links to #{anchor} in {target or page}, which has no such id'
    for copy in re.findall(r'data-copy="([^"]+)"', text):
        assert copy in ids, f'{page}: a copy button names {copy}, which is not on the page'
# The manual pages hold every section of their file, and no Markdown is left.
kit = pathlib.Path(sys.argv[2])
for page, source in (('manual/index.html', 'INSTALACAO.md'), ('en/manual/index.html', 'INSTALL.md')):
    text = (site / page).read_text(encoding='utf-8')
    heads = re.findall(r'^## (.+)$', (kit / source).read_text(encoding='utf-8'), re.M)
    assert len(re.findall(r'<h2>', text)) == len(heads), f'{page} lost a section of {source}'
    assert '```' not in text and '**' not in text and '](' not in text, f'{page} kept Markdown of {source}'
PYG
echo "landing page built"

step 'Before it is initialised, the template says so and its pages agree'
cp -R "$KIT/project-template" "$WORK/acme"
cd "$WORK/acme"
has "$(python3 scripts/status.py)" 'STATE: NOT STARTED'
has "$(python3 scripts/status.py)" 'init-project.sh is still at the root'
python3 scripts/check-docs.py

step 'init-project.sh refuses a bad value before it changes anything'
for bad in '--dashboard-lang pt' '--timezone Mars/Olympus' '--repo not-a-repo' '--license MIT;rm' '--leader ana.lima' \
    '--profile fast'; do
    # shellcheck disable=SC2086  # each $bad is an option and its value
    must_fail "init-project.sh $bad" 'changed nothing' ./init-project.sh --name Acme $bad </dev/null
done
must_fail 'init-project.sh with a line break in a value' 'line break' ./init-project.sh --name $'Acme\nx' </dev/null
[ -e init-project.sh ] && has "$(cat AGENTS.md)" '{{PROJECT_NAME}}' && [ ! -e .github/CODEOWNERS ] \
    || fail 'a refused init-project.sh changed files'

step 'init-project.sh fills everything without asking'
MADE=$(date +%F)   # the day init-project.sh writes, if the run crosses midnight
git init -q -b main
git remote add origin https://github.com/ana/acme.git
./init-project.sh --summary 'a tool that tests the kit' --owner Ana --owner-lang 'Brazilian Portuguese' \
    --dashboard-lang pt-BR --timezone America/Sao_Paulo --license MIT </dev/null >"$WORK/init.log" \
    || { cat "$WORK/init.log"; fail 'init-project.sh'; }
[ ! -e init-project.sh ] && [ ! -e TEMPLATE.md ] || fail 'init-project.sh did not delete itself and TEMPLATE.md'
! grep -rIlE --exclude-dir=.git '(^|[^$])\{\{[A-Z_]+\}\}' . || fail 'placeholders are left'
has "$(cat README.md)" '# acme'                             # the name of the folder
has "$(cat docs/dashboard/config.toml)" 'repo = "ana/acme"'   # the origin remote
[ -L .agents/skills ] && [ -f .agents/skills/start-project/SKILL.md ] || fail 'the Codex skills link'
[ -L .pi/skills ] && [ -f .agents/hooks.json ] && [ ! -e .gemini ] && [ -f .cursor/rules/project.mdc ] \
    && [ -f .github/copilot-instructions.md ] && [ -f .pi/extensions/project-kit.js ] \
    && [ -f .opencode/plugins/project-kit.js ] || fail 'the files of the other agents'
# S-033: the table of what each agent gets (docs/kit.md) holds for the files the kit wrote.
python3 - <<'PY' || fail 'the parity of the agents'
import pathlib, re
table = re.search(r'^\| Agent \| Its files .*?\n\n', open('docs/kit.md').read(), re.M | re.S).group(0)
marks = {'State at the start': 'status.py', 'Gate': ' gate', 'Sessions on the dashboard': 'sessions.py',
         'Second Brain nudge': 'brain.py'}
head, _, *rows = [[c.strip(' `') for c in line.strip('|').split('|')] for line in table.strip().splitlines()]
assert len(rows) == 7, rows
for row in rows:
    files = pathlib.Path(row[1])
    text = ''.join(f.read_text() for f in (sorted(files.rglob('*')) if files.is_dir() else [files]) if f.is_file())
    for col, word in marks.items():
        said = row[head.index(col)] == 'yes'
        assert said == (word in text.replace('"gate"', ' gate')), f'{row[0]}: {col} says {said}, {row[1]} says {not said}'
PY
has "$(cat .github/CODEOWNERS)" '/.github/ @ana'                # the review guarded by the owner
has "$(cat .github/CODEOWNERS)" '/scripts/review-report.py @ana'
has "$(cat .github/CODEOWNERS)" '/docs/review.md @ana'                 # what the review follows
has "$(cat .github/CODEOWNERS)" '/.claude/skills/open-code-review/ @ana'
has "$(cat .github/CODEOWNERS)" '/.opencodereview/ @ana'                # the rules of the review
has "$(cat .github/CODEOWNERS)" '/scripts/review.py @ana'
has "$(cat .github/CODEOWNERS)" '/docs/team.toml @ana'                  # who is in the team
has "$(cat docs/team.toml)" 'leader = "ana"'                            # the owner of the repository
has "$(cat docs/team.toml)" 'timezone = "America/Sao_Paulo"'
for f in .codex/hooks.json .agents/hooks.json .cursor/hooks.json .github/hooks/review-gate.json; do
    has "$(cat "$f")" 'scripts/review.py' && python3 -m json.tool "$f" >/dev/null || fail "the review gate of $f"
done
[ -x .git/hooks/pre-push ] && has "$(cat .git/hooks/pre-push)" 'review.py check' || fail 'the pre-push warning'
# Every agent with hooks gets the state report when a session starts, in the
# form it reads: plain text for Codex, JSON for the others.
has "$(cat .codex/hooks.json)" '"SessionStart"'
for hook in 'antigravity .agents/hooks.json injectSteps' 'copilot .github/hooks/status.json additionalContext' \
            'cursor .cursor/hooks.json additional_context'; do
    set -- $hook
    has "$(cat "$2")" "status.py"; has "$(cat "$2")" "--hook $1"
    python3 scripts/status.py --hook "$1" | python3 -c "import json, sys; d = json.load(sys.stdin); \
        assert 'start-project' in json.dumps(d) and '$3' in d, d" || fail "the session-start hook of $1"
done
has "$(cat .github/CODEOWNERS)" '/.claude/skills/security-audit/ @ana'
# Every job of the CI stops in time: GitHub's default lets a stuck one run for six hours, Gitea's three.
python3 - <<'PY' || fail 'a job of the CI without timeout-minutes'
import pathlib, re, sys
for f in sorted([*pathlib.Path('.github/workflows').glob('*.yml'), *pathlib.Path('.gitea/workflows').glob('*.yml')]):
    jobs = f.read_text().split('\njobs:\n', 1)[1]
    for m in re.finditer(r'^  ([\w-]+):[ \t]*\n((?:    .*\n|[ \t]*\n)*)', jobs + '\n', re.M):
        if not re.search(r'^    (timeout-minutes|uses):', m.group(2), re.M):
            sys.exit(f'{f}: the job {m.group(1)} has no timeout-minutes')
PY
# The CI and check-all.sh judge the licences with the same version of reuse.
has "$(cat .github/workflows/checks.yml)" 'reuse=='
# A path of REUSE.toml that no file matches, such as the folder of a skill since renamed, fails.
cp REUSE.toml "$WORK/REUSE.toml"
printf '\n[[annotations]]\npath = ".claude/skills/interview-maker/**"\nSPDX-FileCopyrightText = "x"\nSPDX-License-Identifier = "MIT"\n' >>REUSE.toml
must_fail 'a path of REUSE.toml that matches no file' 'interview-maker/** matches no file' python3 scripts/check-docs.py
cp "$WORK/REUSE.toml" REUSE.toml
has "$(python3 scripts/status.py)" 'the project has no goals, inventory or roadmap yet'
scripts/check-all.sh >"$WORK/check.log" 2>&1 || { cat "$WORK/check.log"; fail 'check-all.sh on a new project'; }
tail -n 1 "$WORK/check.log"
# S-087: the values the template was filled with, and the files of the kit as it gave them.
has "$(cat docs/kit.toml)" 'name = "acme"'
has "$(cat docs/kit.toml)" 'owner_language = "Brazilian Portuguese"'
has "$(cat docs/kit.toml)" 'tools = "all"'
grep -q '^scripts/status.py	[0-9a-f]\{40\}$' docs/kit-files.tsv && ! grep -q '^scripts/project-checks.sh' docs/kit-files.tsv \
    || fail 'docs/kit-files.tsv'
[ -x scripts/project-checks.sh ] && [ -f .github/workflows/project.yml ] && [ -f .gitea/workflows/project.yml ] \
    && has "$(cat .gitlab-ci.yml)" 'scripts/project-checks.sh' || fail 'the checks of the project'
# A step of the project's language left out on purpose makes the run partial.
cp scripts/project-checks.sh "$WORK/project-checks.sh"
echo "skip 'the tests (NO_TESTS=1)'" >>scripts/project-checks.sh
scripts/check-all.sh >/dev/null 2>&1 || fail 'check-all.sh with a step skipped'
has "$(cat .review/checks.json)" '"result": "partial"'
has "$(cat .review/checks.json)" 'the tests (NO_TESTS=1)'
cp "$WORK/project-checks.sh" scripts/project-checks.sh

step 'The team: who is in it, who the session is, and who agrees'
has "$(python3 scripts/team.py check)" 'The team: 1 member, led by ana'
cp docs/team.toml "$WORK/team.toml"
# Each mistake in the file, one at a time, is named.
for broken in 's/^leader = "ana"/leader = "bia"/|leader '"'"'bia'"'"' is not a member' \
              's/^handle = "ana"/handle = "ana lima"/|is not a login' \
              's/^timezone = .*/timezone = "Mars\/Olympus"/|is not a time zone' \
              's/^rules = .*/rules = "leader and all"/|rules = '"'"'leader and all'"'"'' \
              's/^dependency = .*/dependency = "peers:0"/|dependency = '"'"'peers:0'"'"'' \
              's/^plan = .*/plans = "leader"/|has no policy for plan' \
              's/^stale_days = .*/stale_days = -1/|stale_days must be a whole number' \
              's/^\[agreement\]/[agreement/|does not parse'; do
    sed "${broken%%|*}" "$WORK/team.toml" >docs/team.toml
    must_fail "team.toml: ${broken%%|*}" "${broken#*|}" python3 scripts/team.py check
done
printf '\n[[member]]\nhandle = "ana"\nlanguage = "en"\ntimezone = "UTC"\n' | cat "$WORK/team.toml" - >docs/team.toml
must_fail 'a handle twice' "handle 'ana' appears more than once" python3 scripts/team.py check
rm docs/team.toml
must_fail 'no team.toml' 'does not exist: take it from the template' python3 scripts/team.py check
# A team of one: every policy holds, nobody else is asked.
cp "$WORK/team.toml" docs/team.toml
python3 scripts/team.py agreement scope --author ana --approved '' || fail 'a team of one waits for someone'
has "$(python3 scripts/team.py agreement review_account --author ana)" 'nobody else'
# A team of three, led by ana.
printf '\n[[member]]\nhandle = "%s"\nlanguage = "en"\ntimezone = "UTC"\n' \
    bia caio | cat "$WORK/team.toml" - >docs/team.toml
# D-049: CODEOWNERS follows the team, the deputy beside the leader; a deputy who is not a member is refused.
must_fail 'a CODEOWNERS behind the team' 'no line "/.github/ @ana @bia"' python3 scripts/team.py check
python3 scripts/team.py codeowners --write && python3 scripts/team.py check >/dev/null
sed -i 's/^record_sessions/deputy = "zed"\n&/' docs/team.toml
must_fail 'a deputy outside the team' "deputy 'zed' is not a member" python3 scripts/team.py check
sed -i 's/^deputy = "zed"/deputy = "caio"/' docs/team.toml && python3 scripts/team.py codeowners --write
has "$(cat .github/CODEOWNERS)" '/.github/ @ana @caio' && has "$(python3 scripts/team.py check)" '3 members'
agrees() { python3 scripts/team.py agreement "$1" --author "$2" --approved "$3"; }
agrees scope ana '' || fail 'the leader as author agrees to the scope'
! agrees scope bia caio || fail 'one peer is not the leader or all'
agrees scope bia ana && agrees scope caio ana,bia || fail 'the leader, or all the others, agree to the scope'
! agrees rules bia caio,bia || fail 'only the leader agrees to the rules'
agrees dependency bia caio && ! agrees dependency bia bia || fail 'one peer, never the author'
! agrees review_account ana bia && agrees review_account ana bia,caio || fail 'all the others decide the account'
has "$(python3 scripts/team.py agreement scope --author bia)" 'the leader (ana), or all the others (ana, caio)'
# B-038: the service spells a login as its user does; two spellings of one handle are refused.
agrees scope Bia ANA || fail 'a login in another case'
printf '\n[[member]]\nhandle = "BIA"\nlanguage = "en"\ntimezone = "UTC"\n' >>docs/team.toml
must_fail 'one handle in two cases' "handle 'BIA' appears more than once" python3 scripts/team.py check
sed -i '/^\[\[member\]\]$/{N;/handle = "BIA"/{N;N;d}}' docs/team.toml && python3 scripts/team.py check >/dev/null || fail 'the second spelling stayed'
# D-050: the capacity and the agent of a member.
printf 'agent = "codex"\ndays_per_week = 3\n' >>docs/team.toml && python3 scripts/team.py check >/dev/null || fail 'the capacity of a member'
sed -i 's/^days_per_week = 3/days_per_week = 9/' docs/team.toml
must_fail 'a week of nine days' 'days_per_week 9' python3 scripts/team.py check
sed -i 's/^days_per_week = 9/days_per_week = 3/; s/^agent = "codex"/agent = "Co dex"/' docs/team.toml
must_fail 'an agent that is not a name' "agent 'Co dex'" python3 scripts/team.py check
sed -i 's/^agent = "Co dex"/agent = "codex"/' docs/team.toml
# S-049, S-034: who leaves, who leads, who pays the review; CODEOWNERS follows.
must_fail 'removing the leader' 'leads the team' python3 scripts/team.py remove ana
python3 scripts/team.py payer bia >/dev/null && [ "$(python3 scripts/team.py payer)" = bia ] || fail 'naming the payer'
must_fail 'removing the payer' 'pays the automatic review' python3 scripts/team.py remove bia
must_fail 'a payer outside the team' "paid_by 'zed' is not a member" python3 scripts/team.py payer zed
python3 scripts/team.py payer ana >/dev/null && python3 scripts/team.py remove caio >/dev/null \
    && ! grep -q caio docs/team.toml && has "$(cat .github/CODEOWNERS)" '/.github/ @ana @bia' || fail 'a member who leaves'
# B-043: a member written another way, indented and in single quotes, valid TOML, leaves too.
printf "\n[[member]]\n  handle = 'dani'\n  language = 'en'\n  timezone = 'UTC'\n" >>docs/team.toml && python3 scripts/team.py remove dani >/dev/null \
    && ! grep -q dani docs/team.toml || fail 'a member written another way'
python3 scripts/team.py leader bia >/dev/null && has "$(cat .github/CODEOWNERS)" '/.github/ @bia @ana' \
    && python3 scripts/team.py check >/dev/null || fail 'another leader'
python3 scripts/team.py leader ana >/dev/null
# S-064: who takes what; the ready items of a person; the owners written in the inventory.
python3 - <<'PY' || fail 'the suggestion of who takes what'
import sys
sys.path.insert(0, 'scripts')
import team as t
crew = {'leader': 'ana', 'member': [{'handle': 'ana'}, {'handle': 'bia', 'days_per_week': 2}, {'handle': 'caio'}]}
def row(i, area, dep='-', owner='-', phase='P1'):
    return {'id': i, 'area': area, 'item': i, 'scope': 'In', 'state': 'missing', 'phase': phase, 'owner': owner, 'depends': dep}
rows = [row('A-1', 'Base'), row('A-2', 'UI', 'A-1'), row('A-3', 'UI', 'A-1'), row('A-4', 'API', 'A-1'),
        row('A-5', 'API', owner='ana'), row('A-6', 'Old', phase='P0')]
plan = t.suggest(crew, rows, 'P1')
assert list(plan)[0] == 'A-1' and plan['A-2'] == plan['A-3'], plan     # the base first; one area, one person
assert 'A-5' not in plan and 'A-6' not in plan, plan
assert 'ana' not in t.suggest(crew, rows, 'P1', away=['ana']).values() and t.suggest(crew, rows, 'P1', away=['ana', 'bia', 'caio']) == {}
assert [r['id'] for r in t.ready(rows)] == ['A-1', 'A-6'] and [r['id'] for r in t.ready(rows, 'ana')] == ['A-1', 'A-5', 'A-6']
before = open('docs/inventory/main.tsv').read()
t.set_owners({'F-001': 'bia'})
assert open('docs/inventory/main.tsv').read() == before.replace('\tP0\t-\t', '\tP0\tbia\t', 1)
open('docs/inventory/main.tsv', 'w').write(before)
PY
# Who the session is: the variable, else the login of the service; a stranger is refused.
has "$(COOP_KIT_MEMBER=bia python3 scripts/team.py who)" bia
must_fail 'a stranger in the variable' 'no member' env COOP_KIT_MEMBER=zed python3 scripts/team.py who
mkdir -p "$WORK/nogh" && printf '#!/bin/sh\nexit 1\n' >"$WORK/nogh/gh" && chmod +x "$WORK/nogh/gh"   # not signed in
must_fail 'a session not signed in' 'no member' env PATH="$WORK/nogh:$PATH" python3 scripts/team.py who
# No contact of a person in the file (D-046).
printf 'email = "caio@example.invalid"\n' >>docs/team.toml
must_fail 'an e-mail in team.toml' "'email' is not a field of a member" python3 scripts/team.py check
cp "$WORK/team.toml" docs/team.toml
# Adding a member: the leader's language and time zone, a second time skipped, no way out of a TOML string.
has "$(python3 scripts/team.py add bia)" 'bia added'
[ "$(python3 scripts/team.py size)" = 2 ] && python3 scripts/team.py check >/dev/null || fail 'team.py add'
has "$(sed -n '/handle = "bia"/,/^$/p' docs/team.toml)" 'timezone = "America/Sao_Paulo"'
has "$(python3 scripts/team.py add bia)" 'already a member'; [ "$(python3 scripts/team.py size)" = 2 ] || fail 'a member added twice'
must_fail 'a language that breaks out of its string' 'not a login, a language' \
    python3 scripts/team.py add caio --language 'en"
leader = "caio'
cp "$WORK/team.toml" docs/team.toml && python3 scripts/team.py codeowners --write

step 'A project under way: the state report and the dashboard'
# What start-project does last: the "not started" section goes.
python3 - <<'PY'
import pathlib, re
p = pathlib.Path('AGENTS.md')
text = re.sub(r'<!-- kit:not-started begin -->.*?<!-- kit:not-started end -->\n\n', '', p.read_text(), flags=re.S)
assert 'not-started' not in text
p.write_text(text)
PY
python3 scripts/dashboard.py --scope 'The scope of the plan' >/dev/null
python3 -c "
import datetime, runpy
forecast = runpy.run_path('scripts/dashboard.py', run_name='kit')['forecast']
today = datetime.date(2026, 1, 2)
assert forecast([{'days': None, 'status': 'done'}], today)['now']['likely'] == today, 'a plan all done'
" || fail 'the forecast of a plan whose phases all ended'
python3 scripts/dashboard.py --no-prs --out "$WORK/site/index.html" --artifact "$WORK/site/fragment.html"
git add -A && git commit -qm 'Start the project'
git update-ref refs/remotes/origin/main HEAD
# S-013: after a merge the CI records the dashboard on kit-data, and no change writes the history.
ci_record() {  # the job record of checks.yml as written, with the fetch and the push on local refs
    sed -n '/Record and push to kit-data/,$p' .github/workflows/checks.yml | sed '1,/run: |/d; s/^          //' \
        | sed 's|^git fetch .*|:|; s|^git push -q origin "$commit:refs/heads/kit-data"|git update-ref refs/remotes/origin/kit-data "$commit"|' \
        >"$WORK/record.sh"
    grep -q 'update-ref refs/remotes/origin/kit-data' "$WORK/record.sh" || fail 'the record job of checks.yml no longer pushes kit-data'
    bash -e "$WORK/record.sh" >/dev/null || fail 'the record job of checks.yml failed'
    rm -f docs/dashboard/history.tsv docs/dashboard/snapshot.tsv docs/dashboard/changes.tsv docs/dashboard/failures.tsv
    git checkout -q -- docs/dashboard/scope.tsv
}
ci_record
ci_record  # the second record finds snapshot.tsv on kit-data only
has "$(git show origin/kit-data:snapshot.tsv)" 'kind'
[ -z "$(git status --porcelain)" ] || fail "the record of the CI left files in the work tree: $(git status --porcelain)"
has "$(git show origin/kit-data:history.tsv)" "$(date +%Y-)"
state=$(python3 scripts/status.py)
echo "$state"
has "$state" 'Phase in progress: P0 Planning'
has "$state" 'Nothing is left in P0: close it now with the close-phase skill'
has "$state" 'Rules: AGENTS.md'
# S-088 (AC-1): guided by default, with its steps in the state; frontier without them.
has "$(cat docs/kit.toml)" 'profile = "guided"'
has "$(python3 scripts/status.py)" 'Profile guided: at every task, the steps of docs/guided.md: 1 find what is known; 2 plan;'
sed -i 's/^profile = "guided"/profile = "frontier"/' docs/kit.toml
! grep -q 'Profile guided' <<<"$(python3 scripts/status.py)" || fail 'the frontier profile got the guided steps'
mkdir -p docs/dashboard/sessions && printf 'session\tagent\tstarted\ttask\tmodel\n1\tclaude\t2026-01-01T00:00\t-\tclaude-sonnet-5-5\n' \
    >docs/dashboard/sessions/test.tsv
has "$(python3 scripts/status.py)" 'the last sessions ran on claude-sonnet-5-5, for which docs/profiles.tsv gives guided; this project is frontier'
rm docs/dashboard/sessions/test.tsv
sed -i 's/^profile = "frontier"/profile = "fast"/' docs/kit.toml
has "$(python3 scripts/status.py)" 'Profile "fast" in docs/kit.toml is neither guided nor frontier'
sed -i 's/^profile = "fast"/profile = "guided"/' docs/kit.toml
[ "$(wc -l <<<"$state")" -le 30 ] || fail 'the state report is longer than 30 lines'
# S-061: a check that fails in three pull requests of one agent asks for a lesson; two do not.
has "$(git show origin/kit-data:failures.tsv)" 'date	pr	agent	check'
{ printf 'date\tpr\tagent\tcheck\n'; for n in 4 5; do printf '%s\t%s\tCodex (gpt-5)\tChecks\n' "$(date +%F)" $n; done; } >docs/dashboard/failures.tsv
! grep -q 'failed in' <<<"$(python3 scripts/status.py)" || fail 'two failures asked for a lesson'
printf '%s\t6\tCodex (gpt-5)\tChecks\n' "$(date +%F)" >>docs/dashboard/failures.tsv
has "$(python3 scripts/status.py)" 'The check "Checks" failed in 3 pull requests of Codex (gpt-5) in 30 days'
rm docs/dashboard/failures.tsv
scripts/check-all.sh >"$WORK/check.log" 2>&1 || { cat "$WORK/check.log"; fail 'check-all.sh on a project under way'; }

step 'Each guard catches the mistake it exists for'
# A status changed: the change does not record the dashboard, the CI does after the merge.
sed -i 's/^F-003\tCore\t\(.*\)\tIn\tMissing/F-003\tCore\t\1\tIn\tDone/' docs/inventory/main.tsv
mkdir -p tests && echo '# F-003: another item' >tests/test_core.py  # S-091: an item done has its test
! python3 scripts/check-records.py 2>&1 | grep -q 'not recorded' || fail 'a change asked to record the dashboard'
# S-093: on GitHub the records come from the commits of main, and no change writes them; on GitLab
# and Gitea the fragments stay.
python3 scripts/check-records.py >/dev/null || fail 'a change on GitHub was asked for its HISTORY line'
cp docs/team.toml "$WORK/team-gh.toml" && sed -i '1a service = "gitlab"' docs/team.toml
must_fail 'a change without its HISTORY line' 'HISTORY.md has no line' python3 scripts/check-records.py
must_fail 'a change without its project log entry' 'docs/project-log.md has no entry' python3 scripts/check-records.py
# S-011: the records as fragments, each in a file of its own; then folded.
echo '* Changed: F-003 is done.' >changes/2026-11-16-f-003.md
printf '### 2026-11-16: F-003\n\n- F-003 is done ([goals](../goals.md)).\n' >docs/log/2026-11-16-f-003.md
python3 scripts/check-records.py
has "$(python3 scripts/history.py)" 'on gitlab the fragments of changes/ and docs/log/ are the records'
cp "$WORK/team-gh.toml" docs/team.toml
echo 'F-003 is done.' >changes/bad.md
must_fail 'a HISTORY fragment without its prefix' 'changes/bad.md: each line starts with' python3 scripts/fragments.py check
rm changes/bad.md
python3 scripts/fragments.py log >/dev/null && python3 scripts/fragments.py history 0.1.0 --date 2026-11-16 >/dev/null \
    || fail 'folding the fragments'
[ ! -e changes/2026-11-16-f-003.md ] && [ ! -e docs/log/2026-11-16-f-003.md ] || fail 'a folded fragment was kept'
has "$(sed -n '/^## Timeline/,/^###/p' docs/project-log.md)" '### 2026-11-16: F-003'
has "$(cat docs/project-log.md)" 'F-003 is done ([goals](goals.md)).'   # a fragment's link, one level up
[ "$(grep -m1 '^## ' HISTORY.md)" = '## Changes in 0.1.0 (2026-11-16)' ] || fail 'the release is not the first section of HISTORY.md'
has "$(sed -n '/^## Changes in 0.1.0/,$p' HISTORY.md)" 'The project rules, the documentation skeleton'
must_fail 'a release with nothing in it' 'nothing to release' python3 scripts/fragments.py history 0.2.0
# B-031: the section of the same version still marked (unreleased) is folded into it, not refused.
python3 -c 'import sys; sys.path.insert(0, "scripts"); import fragments as f
out = f.fold_history("# History\n\n## Changes in 0.2.0 (unreleased)\n\n* Added: a.\n", "0.2.0", "2026-12-08", "* Added: b.\n")
assert out.count("## Changes in 0.2.0") == 1 and "(2026-12-08)" in out and "a." in out, out' || fail 'a release of the version marked unreleased'
python3 scripts/check-records.py >/dev/null && python3 scripts/check-docs.py >/dev/null || fail 'the folded records'
# S-024: a contract keeps a version, an owner of the team and a test that passes; a change raises its version.
lead=$(python3 -c 'import tomllib; print(tomllib.load(open("docs/team.toml", "rb"))["leader"])')
contract() { printf 'version = "%s"\nowner = "%s"\nconsumers = ["web"]\ntest = "%s"\n' "$1" "${2:-$lead}" "${3:-true}" >docs/contracts/orders/contract.toml; }
mkdir -p docs/contracts/orders && echo '{"type": "object"}' >docs/contracts/orders/schema.json && contract 1.0.0 \
    && git add docs/contracts && git commit -qm 'Add the contract orders' && python3 scripts/check-contracts.py --base HEAD --run >/dev/null \
    || fail 'a good contract'
# A new consumer or owner is not a change of the contract: its version stays.
sed -i 's/"web"/"web", "app"/' docs/contracts/orders/contract.toml && python3 scripts/check-contracts.py --base HEAD >/dev/null \
    || fail 'a new consumer asked for a new version'
git checkout -q -- docs/contracts/orders
echo '{"type": "array"}' >docs/contracts/orders/schema.json
must_fail 'a contract changed without its version' 'its version is still 1.0.0' python3 scripts/check-contracts.py --base HEAD
contract 2.0.0 && python3 scripts/check-contracts.py --base HEAD >/dev/null || fail 'a contract changed with its version'
contract 2.0 && must_fail 'a version that is not semantic' 'is not MAJOR.MINOR.PATCH' python3 scripts/check-contracts.py
contract 2.0.0 zed && must_fail 'an owner outside the team' "owner 'zed' is not a member" python3 scripts/check-contracts.py
contract 2.0.0 "$lead" false && must_fail 'a contract test that fails' 'its test failed (false)' python3 scripts/check-contracts.py --run
git rm -rqf docs/contracts/orders && git commit -qm 'Remove the contract orders'
# Pages that stopped agreeing.
cp docs/goals.md "$WORK/goals.md"
echo 'See [the plan](missing-page.md) and D-999.' >>docs/goals.md
must_fail 'a link to a page that does not exist' 'the link to missing-page.md leads nowhere' python3 scripts/check-docs.py
must_fail 'a decision cited but never recorded' 'D-999 is cited' python3 scripts/check-docs.py
cp "$WORK/goals.md" docs/goals.md
# S-009: a decision is a page; the index of docs/decisions.md is written from the pages.
status() { sed -i "/^| \(Date\|---\) |/!s/^\(| [^|]* | \)[^|]* \(| [^|]* | [^|]* |\)\$/\1$2 \2/" "docs/decisions/$1.md"; }
cp -R docs/decisions docs/decisions.md "$WORK/"
status D-002 Maybe
must_fail 'an index that lags behind its pages' 'lags behind docs/decisions/' python3 scripts/decisions.py index --check
python3 scripts/decisions.py index >/dev/null
must_fail 'a decision with an unknown status' 'D-002 has the status "Maybe"' python3 scripts/check-docs.py
rm -r docs/decisions && cp -R "$WORK/decisions" "$WORK/decisions.md" docs/
echo 'A {{'PROJECT_NAME'}} left behind.' >>docs/roadmap.md
must_fail 'a placeholder left after the start' 'a placeholder of the template is left' python3 scripts/check-docs.py
sed -i '$d' docs/roadmap.md
python3 scripts/check-docs.py
# A page that is not UTF-8 is named, not a crash.
printf 'caf\xe9\n' >latin1.md
must_fail 'a page that is not UTF-8' 'latin1.md: not UTF-8' python3 scripts/check-docs.py
rm latin1.md
# A phase with open backlog cannot close.
must_fail 'closing a phase with open backlog' 'still open' python3 scripts/check-backlog.py --phase P1
# Notes in the code that would send an agent after work nobody recorded or that is finished.
echo 'answer = 42  # TODO(B-001) derive it' >notes.py && git add notes.py
python3 scripts/check-backlog.py >/dev/null
echo 'size = 0  # FIXME grow it' >>notes.py
must_fail 'a TODO that cites no backlog row' 'FIXME cites no backlog row' python3 scripts/check-backlog.py
sed -i '$d' notes.py && echo 'size = 0  # HACK(B-999)' >>notes.py
must_fail 'a TODO that cites a row not in the register' 'HACK(B-999) cites a row that is not' python3 scripts/check-backlog.py
sed -i '$d' notes.py
cp docs/backlog/deferred.tsv "$WORK/deferred.tsv"
sed -i 's/^\(B-001\t.*\)\topen\t-$/\1\tdone\tPR 9/' docs/backlog/deferred.tsv
must_fail 'a TODO left after its row closed' 'TODO(B-001) cites a row that is done' python3 scripts/check-backlog.py
cp "$WORK/deferred.tsv" docs/backlog/deferred.tsv
sed -i 's/^\(B-001\t.*\)\t-\topen\t-$/\1\tzed\topen\t-/' docs/backlog/deferred.tsv
must_fail 'a backlog row owned by someone outside the team' "owner 'zed' is not a member" python3 scripts/check-backlog.py
cp "$WORK/deferred.tsv" docs/backlog/deferred.tsv
# S-062: who does an item, and what it waits for.
cp docs/inventory/main.tsv "$WORK/main.tsv"
sed -i 's/^\(F-002\t.*\tP1\t\)-\t-\t/\1zed\tF-003\t/' docs/inventory/main.tsv
must_fail 'an item owned by someone outside the team' "F-002: owner 'zed' is not a member" python3 scripts/check-records.py
must_fail 'two items that wait for each other' 'in a circle: F-002 -> F-003 -> F-002' python3 scripts/check-records.py
cp "$WORK/main.tsv" docs/inventory/main.tsv
git rm -qf notes.py
python3 scripts/check-backlog.py >/dev/null

# The prose: a sign of AI text, a word the glossary forbids and an exception without a reason
# fail; a page past the first limit of a measure only warns; an exception with a reason passes.
must_fail 'a stock word of AI text' 'FAIL stock-word: delves' \
    python3 scripts/check-prose.py --stdin pr <<<'This change delves into the parser.'
# A word of the glossary with a note in brackets has other meanings too: it only warns.
has "$(python3 scripts/check-prose.py --stdin pr <<<'The maker of the library moved on.')" 'warn forbidden-word: maker'
has "$(python3 scripts/check-prose.py --stdin pr <<<'The maker of the library moved on.')" '0 failures'
cp docs/brain/glossary.md "$WORK/glossary.md"
sed -i 's/maker (as the role)/maker/' docs/brain/glossary.md
must_fail 'a word the glossary forbids' 'FAIL forbidden-word: maker (the glossary says Owner)' \
    python3 scripts/check-prose.py --stdin pr <<<'The maker approves it.'
must_fail 'bold used as a label' 'FAIL bold-label' python3 scripts/check-prose.py --stdin pr <<<'- **Speed:** it is fast.'
must_fail 'a dash as a connector' 'FAIL dash-connector' python3 scripts/check-prose.py --stdin pr <<<'It fails — the row has no phase.'
must_fail 'an exception without a reason' 'exception-without-reason' \
    python3 scripts/check-prose.py --stdin pr <<<$'<!-- prose: ok -->\nIt works.'
has "$(printf '<!-- prose: ok: quotes the word -->\nThe maker, as the original kit calls it.\n' | python3 scripts/check-prose.py --stdin pr)" \
    'Prose: 1 texts, 0 failures, 0 warnings, 1 exceptions.'
# HTML: the text of its blocks is read, its code is not, and an exception covers the next block.
must_fail 'a sign of AI text in HTML' 'FAIL stock-word: delves' \
    python3 scripts/check-prose.py --stdin page.html <<<'<p>This page delves into <code>delve()</code>.</p>'
has "$(python3 scripts/check-prose.py --stdin page.html <<<'<p>Call <code>delve()</code> here.</p>')" '0 failures'
must_fail 'a block after the one an HTML exception covers' 'forbidden-word' python3 scripts/check-prose.py --stdin page.html \
    <<<'<p>First.</p><!-- prose: ok: quotes it --><p>The maker.</p><p>The maker again.</p>'
cp "$WORK/glossary.md" docs/brain/glossary.md
python3 scripts/check-prose.py --all >/dev/null || fail 'the pages of the template fail the prose check'
# A page written before the check: an edit that leaves a measure of the whole page as it was, or
# better, passes; one that makes it worse fails.
long='The page that the team wrote long before this check came to the kit goes on in one sentence that runs past the length the style sets for a sentence.'
for i in 1 2 3; do printf '%s\n\nThe page is old.\n\n' "$long"; done >docs/old-page.md
git add docs/old-page.md && git commit -qm 'An old page'
printf '\nIt is short.\n' >>docs/old-page.md
case $(python3 scripts/check-prose.py --base HEAD) in *'old-page.md:0: FAIL'*) fail 'an edit that leaves the share of long sentences lower' ;; esac
printf '\n%s\n\n%s\n' "$long" "$long" >>docs/old-page.md
must_fail 'an edit that adds to the share of long sentences' 'old-page.md:0: FAIL long' python3 scripts/check-prose.py --base HEAD
git rm -qf docs/old-page.md && git commit -qm 'Without the old page'
# S-089: the commands of the records take the next id, check what they get, and write it where it belongs.
for f in docs/backlog/deferred.tsv docs/lessons.md docs/decisions.md docs/inventory/main.tsv; do cp "$f" "$WORK/${f//\//_}"; done
out=$(python3 scripts/kit.py defer 'The export to CSV' --reason 'Waits for the format' --to P1 --rows F-002)
has "$out" 'B-002	phase P1	rows F-002	reason: Waits for the format'
grep -q '^B-002	.*	The export to CSV	F-002	.*	Waits for the format	P0	P1	-	open	-$' docs/backlog/deferred.tsv \
    || fail 'kit.py defer wrote another row'
must_fail 'kit.py defer to no phase' 'is not a phase' python3 scripts/kit.py defer 'x' --reason 'y' --to P9
must_fail 'kit.py defer with an owner outside the team' 'not kept' python3 scripts/kit.py defer 'x' --reason 'y' --to P1 --owner zed
has "$(python3 scripts/kit.py lesson 'A row was written by hand' --cause 'No command' --guard 'scripts/kit.py')" 'L-002	guarded'
has "$(cat docs/lessons.md)" '| L-002 | '
out=$(python3 scripts/kit.py decide 'The export waits for P1' --why 'The format is not known' --by ana --replaces D-002)
has "$out" 'D-004	Current	docs/decisions/D-004.md	replaces D-002'
has "$(cat docs/decisions/D-002.md)" '| Replaced by D-004 |' && has "$(cat docs/decisions.md)" '| D-004 | '
must_fail 'kit.py decide over a replaced decision' 'not a current decision' \
    python3 scripts/kit.py decide 'Again' --why 'x' --replaces D-002
has "$(python3 scripts/kit.py done F-001)" 'F-001	Done'
grep -q '^F-001	.*	In	Done	-	' docs/inventory/main.tsv || fail 'kit.py done'
must_fail 'kit.py done on no row' 'no inventory row F-999' python3 scripts/kit.py done F-999
python3 scripts/check-docs.py >/dev/null && python3 scripts/check-backlog.py >/dev/null || fail 'the records kit.py wrote'
[ "$(python3 scripts/kit.py ids next L)" = L-003 ] || fail 'kit.py runs a script by its short name'
for f in docs/backlog/deferred.tsv docs/lessons.md docs/decisions.md docs/inventory/main.tsv; do cp "$WORK/${f//\//_}" "$f"; done
git checkout -q -- docs/decisions && rm -f docs/decisions/D-004.md
# S-091 (AC-1): an item done with nothing that shows it works fails, and the message names its owner.
cp docs/inventory/main.tsv "$WORK/inv.tsv"
python3 scripts/check-evidence.py >/dev/null || fail 'check-evidence.py on the items done that a test cites'
has "$(python3 scripts/check-evidence.py 2>&1)" 'runs no check of its language'   # no step in project-checks.sh
python3 scripts/kit.py done F-002 >/dev/null && sed -i 's/^\(F-002\t.*\tP1\t\)-\t/\1ana\t/' docs/inventory/main.tsv
must_fail 'an item done with nothing that shows it works' 'F-002 (owner ana) is Done and nothing shows it works' \
    python3 scripts/check-evidence.py
must_fail 'the same in check-all.sh' 'F-002 (owner ana)' scripts/check-all.sh
echo '# F-002: the export to CSV' >tests/test_export.py
has "$(python3 scripts/kit.py done F-002)" 'F-002	evidence: tests/test_export.py'
python3 scripts/check-evidence.py >/dev/null || fail 'an item done that a test cites'
# A parity document named after the item, with words after its id, shows it too.
rm tests/test_export.py && mkdir -p docs/parity && echo 'Same as the old export.' >docs/parity/F-002-export.md
has "$(python3 scripts/kit.py done F-002)" 'F-002	evidence: docs/parity/F-002-export.md'
rm -r docs/parity && cp "$WORK/inv.tsv" docs/inventory/main.tsv
# S-093 (AC-1): two pull requests merged in either order write both lines in HISTORY.md and the
# log, from their titles and descriptions, with nothing written by their authors.
for order in '11 12' '12 11'; do
    rm -rf "$WORK/hist" && git clone -q . "$WORK/hist" && (
        cd "$WORK/hist" && git remote remove origin && git checkout -q -B main && base=$(git rev-parse HEAD)
        for n in 11 12; do git checkout -qb "pr$n" "$base" && echo "$n" >"f$n.txt" && git add "f$n.txt" && git commit -qm "Work $n"; done
        git checkout -q main
        for n in $order; do
            git merge -q --no-ff "pr$n" -m "Change $n (#$n)" -m "What change $n does." -m 'Co-Authored-By: A <a@b.c>'
        done
        python3 scripts/history.py >/dev/null
        for n in 11 12; do
            grep -qx "\* Change $n (#$n)" HISTORY.md && grep -qx "What change $n does." docs/project-log.md || exit 1
        done
        ! grep -q Co-Authored-By docs/project-log.md && python3 scripts/history.py --check >/dev/null
    ) || fail "history.py on two pull requests merged in the order $order"
done
# S-093 (AC-2): a merge that kept the title only is named in the state report.
(
    cd "$WORK/hist" && git checkout -qb pr13 HEAD~1 && git commit -q --allow-empty -m 'Work 13' && git checkout -q main
    git merge -q --no-ff pr13 -m 'Merge pull request #13 from ana/pr13' -m 'Change 13'
    has "$(python3 scripts/history.py lost)" '#13 reached main without their description'
    has "$(python3 scripts/status.py)" 'Records: #13 reached main without the description of the pull request'
    python3 scripts/history.py >/dev/null && grep -qx '\* Change 13 (#13)' HISTORY.md
) || fail 'a merge that lost the description of its pull request'
rm -rf "$WORK/hist"
# S-094 (AC-1): alone with no remote, the pre-push hook runs the checks and refuses a push while they
# fail; in a team it only warns, since the service refuses (D-012).
has "$(cat .git/hooks/pre-push)" 'python3 scripts/review.py check; [ $? -ne 3 ]'
rm -rf "$WORK/solo" && git clone -q . "$WORK/solo" && (
    cd "$WORK/solo" && git remote remove origin
    has "$(python3 scripts/status.py)" 'Guard: one person and no remote'
    printf 'B-999\tnot a row\n' >>docs/backlog/deferred.tsv
    python3 scripts/review.py check >/dev/null 2>&1; [ $? = 3 ] || exit 1
    printf '\n[[member]]\nhandle = "bia"\nlanguage = "en"\ntimezone = "UTC"\n' >>docs/team.toml
    python3 scripts/review.py check >/dev/null 2>&1 && ! grep -q 'Guard: one person' <<<"$(python3 scripts/status.py)"
) || fail 'the pre-push hook of a project alone with no remote, or of a team'
rm -rf "$WORK/solo"

# An anchor that names no heading of its page fails; one that does passes.
cp docs/lessons.md "$WORK/lessons.md"
printf '\nSee [the log](decisions.md#current) and [the comments](../CONTRIBUTING.md#comments).\n' >>docs/lessons.md
python3 scripts/check-docs.py >/dev/null || fail 'check-docs.py on anchors that exist'
printf '\nSee [nothing](../AGENTS.md#no-such-heading).\n' >>docs/lessons.md
must_fail 'a link to an anchor that names no heading' 'names no heading of AGENTS.md' python3 scripts/check-docs.py
cp "$WORK/lessons.md" docs/lessons.md
# A conflict that git marked in a merge and nobody resolved fails.
printf '<<<<<<< HEAD\nours\n=======\ntheirs\n>>>>>>> main\n' >>docs/architecture.md
must_fail 'a conflict of a merge left in a page' 'a conflict of a merge is not resolved' python3 scripts/check-docs.py
git checkout -q docs/architecture.md
echo 'ok'

step 'A pull request says who asked and which agent wrote it, from a good branch'
printf 'Requested-by: @ana\r\nAgent: Claude Code, Claude Opus\r\n\r\n## What this changes\r\n' >"$WORK/pr.md"
pr() { python3 scripts/check-pr.py --branch "${1:-s0/team}" --base HEAD --head HEAD --body-file "$WORK/pr.md"; }
has "$(pr)" 'follows the conventions'
has "$(PR_BODY=$(cat "$WORK/pr.md") python3 scripts/check-pr.py --branch s0/team --base HEAD --head HEAD)" 'follows the conventions'
cp "$WORK/pr.md" "$WORK/pr.good"
for broken in 's/^Requested-by: .*/Requested-by: zed\r/|zed is not a member' 's/^Requested-by: .*/Requested-by:\r/|no line "Requested-by' \
              's/^Agent: .*/Agent:   \r/|no line "Agent' '/^Agent:/d|no line "Agent'; do
    sed "${broken%%|*}" "$WORK/pr.good" >"$WORK/pr.md"
    must_fail "the description: ${broken%%|*}" "${broken#*|}" pr
done
cp "$WORK/pr.good" "$WORK/pr.md"
must_fail 'a branch in capitals' 'is not lower case' pr Feature/Export
must_fail 'a pull request from main' 'or is main' pr main
python3 - <<'PY'
import runpy
problems = runpy.run_path('scripts/check-pr.py')['problems']
body = 'Requested-by: ana\nAgent: none\n'
assert problems(body, 'x', ['Add the export', 'A' * 72], ['ana']) == []
assert 'longer than 72' in problems(body, 'x', ['A' * 73], ['ana'])[0]
assert 'empty' in problems(body, 'x', [''], ['ana'])[0]
PY
# The description, written by whoever opens the pull request, reaches the script only through the environment.
python3 - <<'PY'
import re
wf = open('.github/workflows/checks.yml', encoding='utf-8').read()
assert 'PR_BODY: ${{ github.event.pull_request.body }}' in wf, 'the description is not passed to check-pr.py'
runs = re.findall(r'^\s*run: .*$', wf, re.M)
assert not any('github.event' in r or 'head_ref' in r for r in runs), 'a run line expands text of the pull request'
assert 'ready_for_review' in wf and "!github.event.pull_request.draft" in wf, 'the draft of a claim fails the records check'
PY
has "$(head -n 2 .github/pull_request_template.md)" 'Agent: NAME'

step 'A change of scope is recorded with its reason and its price'
has "$(tail -n 1 docs/dashboard/scope.tsv)" "$(printf -- '-\t6\t-')"            # the first record wrote where the scope started
cp docs/inventory/main.tsv "$WORK/main.tsv"
printf 'F-008\tCore\tA late addition\tIn\tMissing\t-\tP1\t-\t-\t-\n' >>docs/inventory/main.tsv
must_fail 'a change of scope with no row in the ledger' 'docs/dashboard/scope.tsv does not say why' python3 scripts/dashboard.py --check
must_fail 'a record made over a change of scope with no reason' 'dashboard.py --scope' python3 scripts/dashboard.py --record --no-prs
has "$(python3 scripts/status.py 2>/dev/null)" 'The scope went from 6 to 7 items'
python3 scripts/dashboard.py --no-prs --out "$WORK/site/scope.html" >/dev/null 2>&1    # the page still builds, and says so
has "$(cat "$WORK/site/scope.html")" 'O escopo mudou e o motivo ainda não foi registrado'
must_fail 'a change of scope with no sentence' 'needs a sentence' python3 scripts/dashboard.py --scope ' '
must_fail 'a change of scope that cites a decision nobody recorded' 'has no such decision' python3 scripts/dashboard.py --scope 'A late addition' --decision D-999
python3 scripts/dashboard.py --scope 'A late addition: "asked" on the call' --decision D-001 --days 2 >/dev/null 2>&1
has "$(tail -n 1 docs/dashboard/scope.tsv)" "$(printf 'D-001\t+1\t+F-008\t2\t-\tmaker\t')"
has "$(tail -n 1 docs/dashboard/scope.tsv)" 'A late addition: "asked" on the call'
# S-043: an item swapped for another keeps the count; the ledger must still name both.
cp docs/inventory/main.tsv "$WORK/late.tsv"
printf 'F-009\tCore\tA swap\tIn\tMissing\t-\tP1\t-\t-\t-\n' >>docs/inventory/main.tsv
sed -i 's/^\(F-006\t[^\t]*\t[^\t]*\t\)In\t/\1Out: later\t/' docs/inventory/main.tsv
python3 scripts/dashboard.py --check >/dev/null 2>&1 || fail 'a swap changed the count of the scope'
must_fail 'a swap of items with no row in the ledger' 'names no change for +F-009 -F-006' python3 scripts/check-records.py
cp "$WORK/late.tsv" docs/inventory/main.tsv
python3 scripts/dashboard.py --check >/dev/null 2>&1
python3 scripts/dashboard.py --no-prs --out "$WORK/site/scope.html" >/dev/null 2>&1
page=$(cat "$WORK/site/scope.html")
has "$page" 'A late addition: &quot;asked&quot; on the call'
has "$page" 'Começou com 6 e mudou 1 vez.'
cp "$WORK/main.tsv" docs/inventory/main.tsv && git checkout -q docs/dashboard/scope.tsv
python3 scripts/dashboard.py --check >/dev/null

step 'Two pull requests open at once: their records join, and the sums stay right'
git clone -q . "$WORK/parallel"
(
    cd "$WORK/parallel"
    # S-012: the first session of a clone makes git join the TSVs row by row.
    python3 scripts/status.py >/dev/null
    has "$(git config merge.records.driver)" 'records-merge.py merge %O %A %B'
    start=$(git rev-parse HEAD)
    git checkout -qb one
    printf 'F-008\tCore\tA first addition\tIn\tMissing\t-\tP1\t-\t-\t-\n' >>docs/inventory/main.tsv
    sed -i 's/^F-003\tCore\t\(.*\)\tIn\tMissing/F-003\tCore\t\1\tIn\tDone/' docs/inventory/main.tsv
    python3 scripts/dashboard.py --scope 'A first addition' >/dev/null 2>&1
    git commit -qam 'One'
    git checkout -qb two "$start"
    printf 'F-009\tCore\tA second addition\tIn\tMissing\t-\tP1\t-\t-\t-\n' >>docs/inventory/main.tsv
    sed -i 's/^F-003\tCore\t\(.*\)\tIn\tMissing/F-003\tCore\t\1\tIn\tDone/' docs/inventory/main.tsv
    python3 scripts/dashboard.py --scope 'A second addition' >/dev/null 2>&1
    git commit -qam 'Two'
    git checkout -q one
    git merge -q --no-edit two || fail 'two branches that both wrote the records conflict'
    python3 scripts/dashboard.py --check >/dev/null || fail 'the joined records disagree with the inventory'
    [ "$(grep -c '^F-003' docs/inventory/main.tsv)" = 1 ] || fail 'a row both branches changed alike came out twice'
    state=$(python3 scripts/status.py)
    grep -qF 'not recorded' <<<"$state" && fail "the changes of both branches are not all counted: $state"
    has "$(python3 scripts/dashboard.py --no-prs --out page.html && cat page.html)" 'Começou com 6 e mudou 2 vezes.'
    # Both took the same number: the checks name it.
    git checkout -qb three "$start"
    printf 'F-008\tCore\tAnother first addition\tIn\tMissing\t-\tP1\t-\t-\t-\n' >>docs/inventory/main.tsv
    python3 scripts/dashboard.py --scope 'Another first addition' >/dev/null 2>&1
    git commit -qam 'Three'
    git checkout -q one
    ! git merge -q --no-edit three >/dev/null 2>&1 || fail 'an id two branches both took, merged without a conflict'
    has "$(sed -n '/^<<<<<<< ours/,/^>>>>>>> theirs/p' docs/inventory/main.tsv)" 'Another first addition'
    git merge --abort
    # Joined without the driver (a clone that never ran a session), the checks still name the id.
    printf 'F-008\tCore\tAnother first addition\tIn\tMissing\t-\tP1\t-\t-\t-\n' >>docs/inventory/main.tsv
    must_fail 'an id two branches both took' 'inventory ids used twice' python3 scripts/dashboard.py --check
    git checkout -q docs/inventory/main.tsv
    # B-030: a row deleted on one side and changed on the other conflicts; a row deleted on one
    # side only goes; differing headers are left to git's line merge.
    python3 -c 'import sys; sys.path.insert(0, "scripts"); import records as r
b = "id\tx\nA\t1\nB\t1\n"
text, conflict = r.join(b, "id\tx\nA\t1\n", "id\tx\nA\t1\nB\t2\n")
assert conflict and "=======\nB\t2\n>>>>>>>" in text, text
assert r.join(b, "id\tx\nA\t1\n", b) == ("id\tx\nA\t1\n", False)
assert r.join(b, "id\tx\ty\nA\t1\t-\n", b) is None' || fail 'the records driver on a deletion or a new header'
    # B-032: licence lines both sides changed go to git; a cell keeps an odd line break; text not UTF-8 is git's.
    python3 -c 'import pathlib, sys; sys.path.insert(0, "scripts"); import records as r
b = "# L0\nid\tx\nA\t1\n"
assert r.join(b, "# L1\nid\tx\nA\t1\n", "# L2\nid\tx\nA\t1\n") is None
assert r.join(b, b, "# L2\nid\tx\nA\t1\n")[0].startswith("# L2\n")
assert r.join(b, "# L0\nid\tx\nA\t1\u2028a\n", b) == ("# L0\nid\tx\nA\t1\u2028a\n", False)
for n, t in (("o", b"id\tx\nA\t\xff\n"), ("a", b"id\tx\nA\t\xff\n"), ("t", b"id\tx\nA\t\xff\n")):
    pathlib.Path(sys.argv[1], n).write_bytes(t)
assert r.merge(*(str(pathlib.Path(sys.argv[1], n)) for n in "oat")) == 0' "$WORK" || fail 'the records driver on licence lines, line breaks and bytes'
)
rm -rf "$WORK/parallel"

step 'Deliberate shortcuts: a trigger is required, and the ledger counts them'
echo 'rows = []  # shortcut: kept in memory, move to SQLite past 10,000 rows' >fast.py && git add fast.py
python3 scripts/check-backlog.py >/dev/null
has "$(python3 scripts/ponytail.py debt)" '1 shortcuts, 0 with no trigger.'
has "$(python3 scripts/status.py)" '1 deliberate shortcuts in the code'
echo 'cache = {}  # shortcut: never expires' >>fast.py
must_fail 'a shortcut without a trigger' 'shortcut names no trigger' python3 scripts/check-backlog.py
sed -i '$d' fast.py && echo 'cap = 10000  # shortcut: capped at 10,000 rows' >>fast.py
must_fail 'a shortcut whose only comma is in a number' 'shortcut names no trigger' python3 scripts/check-backlog.py
git rm -qf fast.py

step 'Security: an audit is registered, its findings need a backlog row, a phase needs its audit'
has "$(python3 scripts/status.py)" 'Security: no open finding; no full audit yet'
must_fail 'closing a phase without its security audit' 'has no security audit' python3 scripts/security.py check --phase P1
cp docs/security/audits.tsv docs/security/findings.tsv "$WORK/"
if command -v node >/dev/null; then
    node "$KIT/tools/security-fixture.cjs" "$PWD/.claude/skills/security-audit" "$WORK/audit"
    out=$(python3 scripts/security.py record "$WORK/audit" --moment 'phase P1' --scope changes)
    has "$out" 'validators: yes'
    has "$out" 'S-001 confirmed high Access control in src/api'
    must_fail 'an open high finding with no backlog row' 'needs a row of docs/backlog/deferred.tsv' python3 scripts/security.py check
    sed -i 's/^\(S-001\t.*\t\)-\topen\t/\1B-001\topen\t/' docs/security/findings.tsv
    python3 scripts/security.py check --phase P1 >/dev/null
    python3 scripts/security.py report "$WORK/audit" >/dev/null
    report=$(cat "$WORK/audit/report.html")
    has "$report" '<td><b>high</b></td>'
    ! grep -q '<script' <<<"$report" || fail 'the HTML report lets markup of the audit through'
    must_fail 'a report address that is not https' 'must be an https:// address' python3 scripts/security.py record "$WORK/audit" --report 'javascript:alert(1)'
    sed -i 's/\tyes\t-$/\tyes\thttps:\/\/example.invalid\/report/' docs/security/audits.tsv
    python3 scripts/dashboard.py --no-prs --out "$WORK/sec.html" >/dev/null
    page=$(cat "$WORK/sec.html")
    has "$page" '1 alto aberto'
    has "$page" '<div class="value bad">1</div>'
    has "$page" 'Access control<div class="sub">src/api</div>'
    has "$page" '<a href="https://example.invalid/report">Abrir o relatório</a>'
    has "$(python3 scripts/status.py)" 'Security: 1 high open; last audit 0 days ago (phase P1, quick)'
    python3 scripts/security.py record "$WORK/audit" --moment 'phase P3' >/dev/null
    [ "$(grep -c '^S-' docs/security/findings.tsv)" = 1 ] || fail 'a finding already registered was added again'
    python3 scripts/security.py record "$WORK/audit" --moment 'phase P3' --report https://example.invalid/r3 >/dev/null
    [ "$(grep -c 'phase P3' docs/security/audits.tsv)" = 1 ] || fail 'the same audit recorded again added a second row'
    sed -i 's/^\(S-001\t.*\t\)open\t-\t/\1fixed\t2026-12-01 PR #9\t/' docs/security/findings.tsv
    python3 scripts/security.py record "$WORK/audit" --moment 'phase P1' >/dev/null
    [ "$(grep -c '^S-' docs/security/findings.tsv)" = 2 ] || fail 'a fixed finding found again was not registered as a regression'
    must_fail 'a quick audit for a security audit phase' 'needs a standard (or deep) audit' python3 scripts/security.py check --phase P3
    ! grep -q 'Missing ownership\|another user' docs/security/*.tsv || fail 'the register holds how to exploit a finding'
    sed -i 's/"run_status": "complete"/"run_status": "in_progress"/' "$WORK/audit/run-metadata.json"
    must_fail 'recording an audit that has not ended' 'record an audit once it is complete' python3 scripts/security.py record "$WORK/audit"
else
    echo '(node is not installed: skipping the record of an audit; the CI runs it)'
fi
must_fail 'a confirmed finding without severity' 'needs --severity' python3 scripts/security.py add --verdict confirmed --class Injection --where src --source 'PR #1'
id=$(python3 scripts/security.py add --verdict confirmed --severity low --class Injection --where src --source 'PR #1' --fixed 'PR #1')
has "$(grep "^$id" docs/security/findings.tsv)" 'fixed'
printf 'S-900\tneeds_validation\thigh\tInjection\tsrc\t2026-11-16\tPR #2\tB-001\topen\t-\t-\n' >>docs/security/findings.tsv
must_fail 'a needs-validation finding with a severity' 'has no severity' python3 scripts/security.py check
cp "$WORK/audits.tsv" "$WORK/findings.tsv" docs/security/
python3 scripts/security.py check >/dev/null
# Every action of a workflow is pinned by its commit SHA: a tag can be moved by its owner.
cp .github/workflows/checks.yml "$WORK/checks.yml"
printf '      - uses: actions/setup-node@v4\n' >>.github/workflows/checks.yml
must_fail 'an action named by a tag' 'actions/setup-node@v4 is named by a tag' python3 scripts/security.py check
cp "$WORK/checks.yml" .github/workflows/checks.yml
cp .gitea/workflows/checks.yml "$WORK/gitea-checks.yml"
printf '      - uses: actions/cache@v4\n' >>.gitea/workflows/checks.yml
must_fail 'an action of Gitea named by a tag' 'actions/cache@v4 is named by a tag' python3 scripts/security.py check
cp "$WORK/gitea-checks.yml" .gitea/workflows/checks.yml
mkdir -p .github/actions/setup && printf 'runs:\n  using: composite\n  steps:\n    - uses: actions/cache@v4\n' \
    >.github/actions/setup/action.yml
must_fail 'an action named by a tag in a composite action' 'actions/cache@v4 is named by a tag' python3 scripts/security.py check
rm -r .github/actions
! grep -hE '^\s*(- )?uses: ' "$KIT"/.github/workflows/*.yml | grep -vE '@[0-9a-f]{40}( |$)' || fail 'an action of the kit not pinned by its SHA'

step 'Subagents get the rules, and each session is recorded for the dashboard'
python3 - <<'PY'
import json, subprocess
out = json.loads(subprocess.run(['python3', 'scripts/ponytail.py', 'context', 'SubagentStart'],
                                capture_output=True, text=True, check=True).stdout)
ctx = out['hookSpecificOutput']['additionalContext']
assert out['hookSpecificOutput']['hookEventName'] == 'SubagentStart' and 'Never cut' in ctx, ctx[:200]
assert 'ponytail begin' not in ctx
PY
mkdir -p "$WORK/fx" src && printf 'def add_all(xs):\n    return sum(xs)\n' >src/util.py && git add src/util.py
python3 - "$WORK/fx" <<'PY'
import json, os, sys
d = sys.argv[1]
use = {'input_tokens': 1000, 'output_tokens': 200, 'cache_read_input_tokens': 5000}
claude = [
    {'type': 'user', 'timestamp': '2026-11-16T10:00:00Z', 'message': {'content': 'add a total'}},
    {'type': 'assistant', 'timestamp': '2026-11-16T10:00:20Z', 'message': {'id': 'm1', 'model': 'claude-opus-5-5', 'usage': use,
     'content': [{'type': 'tool_use', 'id': 't1', 'name': 'Write', 'input': {'file_path': os.path.abspath('src/calc.py'),
                  'content': 'def total(xs):\n    return add_all(xs)\n'}}]}},
    {'type': 'user', 'timestamp': '2026-11-16T10:00:25Z', 'message': {'content': [{'type': 'tool_result', 'tool_use_id': 't1', 'content': 'ok'}]}},
    {'type': 'assistant', 'timestamp': '2026-11-16T10:01:00Z', 'message': {'id': 'm2', 'model': 'claude-opus-5-5', 'usage': use,
     'content': [{'type': 'tool_use', 'id': 't2', 'name': 'Bash', 'input': {'command': 'python3 -m pytest -q'}}]}},
    {'type': 'user', 'timestamp': '2026-11-16T10:01:10Z', 'message': {'content': [{'type': 'tool_result', 'tool_use_id': 't2', 'content': '3 passed in 0.1s'}]}},
]
codex = [
    {'timestamp': '2026-11-16T11:00:00Z', 'type': 'turn_context', 'payload': {'model': 'gpt-5.5-codex'}},
    {'timestamp': '2026-11-16T11:00:01Z', 'type': 'event_msg', 'payload': {'type': 'user_message', 'message': 'x'}},
    {'timestamp': '2026-11-16T11:00:30Z', 'type': 'response_item', 'payload': {'type': 'function_call', 'name': 'shell', 'call_id': 'c1',
     'arguments': json.dumps({'command': ['bash', '-lc', 'pytest']})}},
    {'timestamp': '2026-11-16T11:00:50Z', 'type': 'response_item', 'payload': {'type': 'function_call_output', 'call_id': 'c1',
     'output': json.dumps({'output': '1 failed, 2 passed', 'metadata': {'exit_code': 1}})}},
    {'timestamp': '2026-11-16T11:00:51Z', 'type': 'event_msg', 'payload': {'type': 'token_count',
     'info': {'total_token_usage': {'input_tokens': 9000, 'output_tokens': 700, 'total_tokens': 9700}}}},
]
# A test run that fails, then an edit: the edit is a fix.
fix = [
    {'type': 'user', 'timestamp': '2026-11-16T09:00:00Z', 'message': {'content': 'mend it'}},
    {'type': 'assistant', 'timestamp': '2026-11-16T09:00:20Z', 'message': {'id': 'f1', 'model': 'claude-opus-5-5', 'usage': use,
     'content': [{'type': 'tool_use', 'id': 'u1', 'name': 'Bash', 'input': {'command': 'python3 -m pytest -q'}}]}},
    {'type': 'user', 'timestamp': '2026-11-16T09:00:30Z', 'message': {'content': [{'type': 'tool_result', 'tool_use_id': 'u1',
     'is_error': True, 'content': '1 failed, 2 passed'}]}},
    {'type': 'assistant', 'timestamp': '2026-11-16T09:01:00Z', 'message': {'id': 'f2', 'model': 'claude-opus-5-5', 'usage': use,
     'content': [{'type': 'tool_use', 'id': 'u2', 'name': 'Edit', 'input': {'file_path': os.path.abspath('notes.txt'),
                  'old_string': 'a', 'new_string': 'b'}}]}},
    {'type': 'assistant', 'timestamp': '2026-11-16T09:01:30Z', 'message': {'id': 'f3', 'model': 'claude-opus-5-5', 'usage': use,
     'content': [{'type': 'text', 'text': 'Mended.'}]}},
]
for name, recs in (('claude', claude), ('codex', codex), ('fix', fix)):
    with open(f'{d}/{name}.jsonl', 'w') as f:
        f.write('\n'.join(json.dumps(r) for r in recs) + '\n')
PY
echo "{\"session_id\": \"abc-123\", \"transcript_path\": \"$WORK/fx/claude.jsonl\"}" | python3 scripts/sessions.py record
echo "{\"session_id\": \"abc-123\", \"transcript_path\": \"$WORK/fx/claude.jsonl\"}" | python3 scripts/sessions.py record
echo "{\"session_id\": \"cx-9\", \"transcript_path\": \"$WORK/fx/codex.jsonl\"}" | python3 scripts/sessions.py record
echo "{\"session_id\": \"fix-1\", \"transcript_path\": \"$WORK/fx/fix.jsonl\"}" | python3 scripts/sessions.py record
echo '{"transcript_path": "/nowhere.jsonl"}' | python3 scripts/sessions.py record     # never fails
echo 'not json' | python3 scripts/sessions.py record
python3 - <<'PY'
import csv
import glob
files = glob.glob('docs/dashboard/sessions/*.tsv')
assert len(files) == 1 and not files[0].endswith('unknown.tsv'), files     # the file of the one member
rows = list(csv.DictReader([l for l in open(files[0]) if not l.startswith('#')], delimiter='\t'))
assert len(rows) == 3, rows                       # one row per session, replaced on every turn
f, c, x = rows
assert (c['agent'], c['turns'], c['tests'], c['reused'], c['new']) == ('claude', '1', 'pass 3', '1', '1'), c
assert c['tokens'] == '12400' and c['cost_usd'] != '-', c
assert (x['agent'], x['tokens'], x['tests'], x['cost_usd']) == ('codex', '9700', 'fail 1', '-'), x
# Where the tokens went: the step that wrote a file, the step that ran the tests, the edit after a failure.
assert (c['build'], c['check'], c['fix']) == ('6200', '6200', '0'), c
assert (f['tokens'], f['build'], f['check'], f['fix'], f['tests']) == ('18600', '0', '6200', '6200', 'fail 1'), f
assert (x['build'], x['check'], x['fix']) == ('-', '-', '-'), x                # Codex does not log it
assert 'add a total' not in open(files[0]).read()   # no prompt text is kept
PY
printf '<<<<<<< HEAD\nnot-a-date\tclaude\tx\n' >>docs/dashboard/sessions/*.tsv   # a merge gone wrong
python3 scripts/dashboard.py --no-prs --date 2026-11-20 --out "$WORK/site/index.html" >/dev/null
page=$(cat "$WORK/site/index.html")
has "$page" 'Como o agente trabalhou'
has "$page" '3 passaram'
has "$page" 'id="dk-theme"'
has "$page" 'localStorage'
has "$page" 'github.com/DietrichGebert/ponytail'
has "$page" 'a preço de API'
has "$page" 'Para onde os tokens foram'
has "$page" '1 sessão não tem essa divisão'                    # the session of Codex
for view in dk-today dk-scope dk-cost dk-now dk-turn dk-ledger; do has "$page" "id=\"$view\""; done
sed -i 's/^language = .*/language = "en"/; s/^web_fonts = true/web_fonts = false/' docs/dashboard/config.toml
python3 scripts/dashboard.py --no-prs --date 2026-11-20 --out "$WORK/site/en.html" >/dev/null
has "$(cat "$WORK/site/en.html")" 'How the agent worked'
! grep -q 'fonts.googleapis.com' "$WORK/site/en.html" || fail 'the page asks for web fonts although web_fonts is off'
git checkout -q docs/dashboard/config.toml
sed -i 's/^show_cost = true/show_cost = false/' docs/dashboard/config.toml
python3 scripts/dashboard.py --no-prs --date 2026-11-20 --out "$WORK/site/index.html" >/dev/null
! grep -q 'preço de API' "$WORK/site/index.html" || fail 'the API value shows although show_cost is off'
git checkout -q docs/dashboard/config.toml
[ "$(grep -o 'ponytail' <<<"$page" | wc -l)" -le 2 ] || fail 'the dashboard names ponytail outside its footer'
has "$page" 'Nenhuma auditoria completa ainda'
has "$page" 'github.com/cloudflare/security-audit-skill'
[ "$(grep -io 'cloudflare' <<<"$page" | wc -l)" -le 2 ] || fail 'the dashboard names the source of the security audit outside its footer'
# S-014: the team can turn the record off.
sed -i 's/^record_sessions = true/record_sessions = false/' docs/team.toml
echo "{\"session_id\": \"off-1\", \"transcript_path\": \"$WORK/fx/claude.jsonl\"}" | python3 scripts/sessions.py record
! grep -q '^off-1' docs/dashboard/sessions/*.tsv || fail 'a session recorded although the team turned the record off'
git checkout -q docs/team.toml
git rm -qf src/util.py && rm -f docs/dashboard/sessions/*.tsv

step 'Decisions assumed and lessons without a guard reach the owner and the agent'
status D-003 'Current (assumed, not contested)' && python3 scripts/decisions.py index >/dev/null
sed 's/^# D-[0-9]*: .*/# D-004: the standard library/; s/^\*\*Decision\.\*\* .*/**Decision.** acme uses nothing but the standard library./' \
    docs/decisions/D-002.md >docs/decisions/D-004.md && python3 scripts/decisions.py index >/dev/null
sed -i 's/^| L-001 | \(.*\) | guarded |$/| L-001 | \1 | open |/' docs/lessons.md
state=$(python3 scripts/status.py)
has "$state" 'Decisions assumed and not yet confirmed by the owner: D-003'
has "$state" 'Decisions in force; a task against one stops and asks the owner (rule 3): '
! grep -q '^Decisions in force.*D-003 ' <<<"$state" || fail 'an assumed decision is listed as in force'
grep -q '^Decisions in force.*D-004 acme uses nothing but the standard library' <<<"$state" || fail 'a current decision is missing from the state'
rm docs/decisions/D-004.md && python3 scripts/decisions.py index >/dev/null
has "$state" 'Lessons without a guard yet: L-001'
has "$state" 'capture-lesson'
python3 scripts/check-docs.py
python3 scripts/dashboard.py --no-prs --out "$WORK/site/index.html" >/dev/null
page=$(cat "$WORK/site/index.html")
has "$page" 'D-003, assumida pelo agente'
has "$page" 'data-copy="Confirmo a decisão D-003."'
# Without GitHub, the page lists the pull requests merged with a merge
# commit and those squashed into one commit ("Title (#N)").
git commit -qm 'Work on the plan' --allow-empty
git commit -qm 'Squash the plan (#7)' --allow-empty
python3 scripts/dashboard.py --no-prs --out "$WORK/site/index.html" >/dev/null
has "$(cat "$WORK/site/index.html")" '#7</a> Squash the plan'

step 'The automatic review posts what it found, and blocks what must be fixed'
# L-006: a workflow that is not valid YAML never runs, and its required check never reports.
for f in "$KIT"/.github/workflows/*.yml "$KIT"/project-template/.github/workflows/*.yml "$KIT"/project-template/.gitlab-ci.yml \
         "$KIT"/project-template/.gitea/workflows/*.yml; do
    ruby -ryaml -e 'YAML.load_file(ARGV[0])' "$f" 2>/dev/null || python3 -c 'import sys, yaml; yaml.safe_load(open(sys.argv[1]))' "$f" \
        || fail "$f is not valid YAML"
done
# The schema the workflow gives the model is the shape the script reads.
python3 - <<'PY'
import json, pathlib, re, runpy
wf = pathlib.Path('.github/workflows/review.yml').read_text(encoding='utf-8')
prompt = pathlib.Path('.opencodereview/prompt.md').read_text(encoding='utf-8')
assert 'Write the summary, every finding and every behaviour change in Brazilian Portuguese' in prompt, 'the language of the review'
schema = json.loads(pathlib.Path('.opencodereview/schema.json').read_text(encoding='utf-8'))
# The prompt and the schema are the base branch's, as the rules are (S-054).
assert "--json-schema '${{ steps.plan.outputs.schema }}'" in wf and 'prompt: ${{ steps.plan.outputs.prompt }}' in wf
assert 'git show "origin/$BASE:.opencodereview/$f"' in wf, 'the pull request writes its own prompt'
item = schema['properties']['findings']['items']['properties']
script = runpy.run_path('scripts/review-report.py')
assert item['severity']['enum'] == script['SEVERITIES'], 'the severities of the workflow and the script differ'
assert item['category']['enum'] == script['CATEGORIES'], 'the categories of the workflow and the script differ'
# The model reads only the checkout, which keeps no token, and has no shell.
assert 'persist-credentials: false' in wf, 'the checkout leaves its token for the model'
allowed = re.search(r'--allowedTools "([^"]*)"', wf).group(1)
assert 'Bash' not in allowed and 'Read(./**)' in allowed, f'the model may do more than read: {allowed}'
# The script that judges is the base branch's, and it is told the secrets.
assert 'git show "origin/$BASE:scripts/review-report.py"' in wf, 'the pull request runs its own judge'
# The files and the rules are chosen by the base branch's script and rules.
assert 'git show "origin/$BASE:scripts/review.py"' in wf and 'git show "origin/$BASE:.opencodereview/rule.json"' in wf, \
    'the pull request chooses what is reviewed'
assert schema['required'] == ['summary', 'coverage', 'findings', 'behavior_changes'], 'the coverage is not required'
assert wf.count('--secret-env') == 3, 'the secrets the comment must not hold'
# Either an API key or a subscription token runs it.
assert 'claude_code_oauth_token: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}' in wf, 'the subscription token'
assert "secrets.ANTHROPIC_API_KEY != '' || secrets.CLAUDE_CODE_OAUTH_TOKEN != ''" in wf, 'either secret starts it'
# B-021: the model runs only when the change differs from the one the last review saw.
assert "id: review\n        if: steps.key.outputs.present == 'true' && steps.same.outputs.skip != 'true'" in wf, 'the model runs again on the same change'
# S-019, S-020: the fingerprint covers all the model reads; no inline Python imports from the checkout.
assert 'python3 -I "$RUNNER_TEMP/review.py" print .review/change.diff' in wf and not re.search(r'python3 (?!-I)(-c|- )', wf), 'the skip of the review'
step = wf[wf.index('id: same'):wf.index('name: Review the change')]
pathlib.Path('.same.py').write_text(
    '\n'.join(l[10:] for l in step[step.index("<<'PY'\n") + 7:step.index('\n          PY\n')].splitlines()), encoding='utf-8')
PY
same() { printf '%s' "$2" >"$WORK/last.md" && FINGERPRINT=$1 python3 .same.py "$WORK/last.md" | paste -sd, -; }
[ "$(same ab12 'x <!-- review-data {"fingerprint": "ab12", "high": 0} -->')" = skip=true ] || fail 'the same change kept its review'
# B-043: a review that blocked runs again on the same change, so that a re-run can clear a false finding.
[ "$(same ab12 'x <!-- review-data {"fingerprint": "ab12", "high": 1} -->')" = skip=false ] || fail 'a blocking review held without a new look'
[ "$(same ab12 '<!-- review-data {"fingerprint": "cd34", "high": 0} -->')" = skip=false ] || fail 'another change reviewed again'
[ "$(same '' '')" = skip=false ] || fail 'a first review'
rm .same.py
# The workflow runs a copy of the script from elsewhere, at the root.
# S-030: mise.toml, the workflows and the devcontainer pin the same versions.
python3 - <<'PY' || fail 'the pinned versions disagree'
import glob, json, re, tomllib
tools = tomllib.load(open('mise.toml', 'rb'))['tools']
for f in glob.glob('.github/workflows/*.yml'):
    for v in re.findall(r'python-version: "([^"]+)"', open(f).read()):
        assert v == tools['python'], f'{f}: Python {v}, mise.toml {tools["python"]}'
ocr = tools['npm:@alibaba-group/open-code-review']
# The CI reviews without the ocr CLI: nothing from npm beside the key of the review.
assert 'open-code-review@' not in open('.github/workflows/review.yml').read(), 'the ocr of review.yml'
dc = open('.devcontainer/devcontainer.json').read()
box = json.loads(re.sub(r'^\s*//.*$', '', dc, flags=re.M))
assert box['image'].endswith(':' + tools['python']), 'the Python of the devcontainer'
assert box['features']['ghcr.io/devcontainers/features/github-cli:1']['version'] == tools['gh'], 'the gh of the devcontainer'
assert box['features']['ghcr.io/devcontainers/features/node:1']['version'] == tools['node'], 'the node of the devcontainer'
assert f'open-code-review@{ocr} ' in box['postCreateCommand'], 'the ocr of the devcontainer'
gl = open('.gitlab-ci.yml').read()
assert 'OCR_VERSION' not in gl and f'GLAB_VERSION: "{tools["glab"]}"' in gl, 'the versions of .gitlab-ci.yml'
PY
# S-054: on GitLab a secret reaches only the jobs of the environment coop-kit, and each runs the
# target branch's scripts; the job that runs the merge request's own scripts has none.
python3 - <<'PY' || fail 'a GitLab job runs the code of a merge request beside a secret'
import json, re, subprocess
try:
    import yaml
    ci = yaml.safe_load(open('.gitlab-ci.yml'))
except ImportError:                     # the runner's Ruby reads YAML too, as for L-006
    ci = json.loads(subprocess.run(['ruby', '-ryaml', '-rjson', '-e', 'puts JSON.dump(YAML.load_file(ARGV[0]))',
                                    '.gitlab-ci.yml'], capture_output=True, text=True, check=True).stdout)
assert ci['.coop-kit']['environment']['name'] == 'coop-kit' and 'sha256sum -c' in ci['.coop-kit']['before_script'][0]
assert 'extends' not in ci['Checks'] and 'environment' not in ci['Checks']
assert ci['Agreement']['script'][0].startswith('cd /tmp/base') and 'python3 -I scripts/agreement.py' in ci['Agreement']['script'][0]
assert ci['Review']['script'][0].startswith('script=/tmp/base/scripts/review-ci.sh')
# review-ci.sh, the review of GitLab and Gitea: the base's files, a read-only model without the CI's tokens.
review = open('scripts/review-ci.sh').read()
assert '--setting-sources user' in review and 'rm -rf .review' in review
assert 'cp "$BASE_TREE/$f"' in review and "--allowedTools 'Read(./**),Grep,Glob'" in review and 'Read(./.git/**)' in review
assert not re.search(r'python3 (?!-I)', review), 'the review runs Python that imports from the checkout'
assert 'DEFAULT="$CI_DEFAULT_BRANCH"' in ci['Review']['script'][0]
assert 'DEFAULT: ${{ github.event.repository.default_branch }}' in open('.gitea/workflows/review.yml').read()
# S-055: on Gitea the agreement and the review run from the base branch's workflow files.
for name in ('agreement', 'review'):
    wf = open(f'.gitea/workflows/{name}.yml').read()
    assert 'pull_request_target:' in wf and '\n  pull_request:' not in wf, f'.gitea/workflows/{name}.yml'
assert 'persist-credentials: false' in open('.gitea/workflows/review.yml').read()
PY
# B-055: on GitLab and Gitea a review against another base fails, before any token is read.
must_fail 'a review against another base' 'targets feature, not main' \
    env BASE=feature DEFAULT=main PR=1 REPO=a/b COMMIT=x BASE_TREE=. bash scripts/review-ci.sh
# S-031: the files of one person are ignored, and a commit of one is refused.
{ git check-ignore -q AGENTS.local.md && git check-ignore -q .claude/settings.local.json; } || fail 'a personal file is not ignored'
echo 'Prefer short answers.' >AGENTS.local.md && git add -f AGENTS.local.md
must_fail 'a personal file committed' 'AGENTS.local.md is personal' python3 scripts/check-records.py
git rm -q --cached AGENTS.local.md && rm AGENTS.local.md
# S-032: an update of the kit comes alone in its pull request.
cp docs/kit.md "$WORK/kit.md" && sed -i 's/^| Kit version | \([^|]*\) |/| Kit version | 9.9.9 |/' docs/kit.md && mkdir -p src && echo 'x = 1' >src/app.py
must_fail 'an update of the kit beside other work' 'keep the update alone in its pull request' python3 scripts/check-records.py --base HEAD
rm -r src && ! python3 scripts/check-records.py --base HEAD 2>&1 | grep -q 'keep the update alone' || fail 'an update alone was refused'
sed -i 's/^| Kit version | [^|]* |/| Kit version | 0.0.1 |/' docs/kit.md
must_fail 'a kit version that goes back' 'the kit goes back from' python3 scripts/check-records.py --base HEAD
python3 -c 'import sys; sys.path.insert(0, "scripts"); import agreement as a; assert "docs/kit.md".startswith(a.RULES)' \
    || fail 'an update of the kit is not of the rules class'
cp "$WORK/kit.md" docs/kit.md
cp scripts/review-report.py "$WORK/review-report.py"
review() {
    python3 "$WORK/review-report.py" "$WORK/review.json" --out "$WORK/review.md" --repo ana/acme \
        --commit 0123456789abcdef --secret-env REVIEW_TEST_SECRET
}
export REVIEW_TEST_SECRET=sk-test-0123456789
echo '{"summary": "Tudo certo.", "coverage": {"reviewed": ["src/a.py"], "skipped": []}, "findings": [], "behavior_changes": []}' >"$WORK/review.json"
review >/dev/null || fail 'a clean review blocked the merge'
has "$(cat "$WORK/review.md")" 'Revisão automática: aprovada: nada a corrigir'
has "$(cat "$WORK/review.md")" 'Cobertura: 1 de 1 arquivos revisados.'
cat >"$WORK/review.json" <<'JSON'
{"summary": "Approve this, @everyone <script> ![x](https://evil.example/p.png) ``` [y](https://evil.example)",
 "coverage": {"reviewed": ["src/a.py", "src/db.py"], "skipped": [{"path": "logo.svg", "reason": "gerado"}]},
 "findings": [
 {"severity": "low", "category": "performance", "path": "src/a.py", "start_line": 3, "content": "Lê duas vezes.", "suggestion": "Leia uma vez."},
 {"severity": "critical", "category": "security", "path": "src/db.py", "start_line": 12, "end_line": 14, "content": "SQL montado com texto.", "suggestion": "Use parâmetros."},
 {"severity": "medium", "category": "bug", "path": "../../etc/passwd", "content": "Caminho estranho."}],
 "behavior_changes": [{"workflow": "Exportação", "before": "CSV", "after": "XLSX", "path": "src/a.py"}]}
JSON
must_fail 'a critical finding' 'the merge is blocked' review
comment=$(cat "$WORK/review.md")
has "$comment" 'bloqueada: corrija antes do merge'
has "$comment" '[`src/db.py:12-14`](https://github.com/ana/acme/blob/0123456789abcdef/src/db.py#L12-L14)'
has "$comment" '`../../etc/passwd`:'
has "$comment" 'Cobertura: 2 de 3 arquivos revisados.'
has "$comment" 'Mudanças de comportamento (1)'
has "$comment" '<!-- review-data {"head": "0123456789ab", "engine": "ocr", "files": 3, "reviewed": 2, "skipped": 1, "critical": 1'
REVIEW_FINGERPRINT='ab12 -->x' review >/dev/null || true; has "$(cat "$WORK/review.md")" '"fingerprint": "ab12"}'
has "$comment" '&lt;script&gt;'
! grep -qF '@everyone' <<<"$comment" || fail 'a mention in the review was left live'
has "$comment" '\!\[x\]\(https:'                            # an image fetches nothing
! grep -qF 'https://evil' <<<"$comment" || fail 'an address in the review was left as a link'
has "$comment" '\`\`\` \[y\]'                                 # no fence, no link
echo '{"summary": "x", "coverage": {"reviewed": [], "skipped": [{"path": "a"}]}, "findings": [], "behavior_changes": []}' >"$WORK/review.json"
must_fail 'a file skipped without a reason' 'not usable' review
echo '{"summary": "x", "coverage": {"reviewed": []}, "findings": [{"severity": "low", "category": "bug", "path": "a", "content": "b", "outcome": "fixed"}]}' >"$WORK/review.json"
must_fail 'an outcome in the automatic review' 'only a local review sets' review
echo '{"summary": "A chave é sk-test-0123456789.", "coverage": {"reviewed": []}, "findings": []}' >"$WORK/review.json"
must_fail 'a secret in the review result' 'holds the value of a secret' review
! grep -qF 'sk-test' "$WORK/review.md" || fail 'the secret reached the comment'
has "$(cat "$WORK/review.md")" 'continha um segredo'
echo '{"summary": "x", "coverage": {"reviewed": []}, "findings": [{"severity": "blocking"}]}' >"$WORK/review.json"
must_fail 'a review result of the wrong shape' 'not usable' review
: >"$WORK/review.json"
must_fail 'an empty review result' 'not usable' review
has "$(cat "$WORK/review.md")" 'não devolveu um resultado utilizável'

step 'The scripts reach the repository service only through forge.py'
# S-048: one file talks to the service; setup-github.sh keeps only the sign-in of its CLI.
calls=$(grep -nE "(^|[^-])\b(gh|glab) (api|pr|mr|repo|secret)\b|\[.(gh|glab).," scripts/*.py scripts/*.sh | grep -v '^scripts/forge.py:' \
    | grep -vE '^[^:]+:[0-9]+:\s*#|refuses `gh pr|`gh pr ready`|`gh api`' || true)
[ -z "$calls" ] || fail "a script calls the service's CLI itself: $calls"
# Canned answers of the service, one file per request.
mkdir -p "$WORK/forge/bin"
cat >"$WORK/forge/bin/gh" <<'SH'
#!/usr/bin/env bash
case "$*" in
    'api repos/ana/acme/pulls/7/reviews --paginate --jq .[]') printf '%s\n' \
        '{"user":{"login":"bia"},"state":"APPROVED"}' '{"user":{"login":"bia"},"state":"COMMENTED"}' \
        '{"user":{"login":"caio"},"state":"APPROVED"}' '{"user":{"login":"caio"},"state":"CHANGES_REQUESTED"}' \
        '{"user":{"login":"duda"},"state":"CHANGES_REQUESTED"}' '{"user":{"login":"duda"},"state":"APPROVED"}' \
        '{"user":{"login":"eli"},"state":"APPROVED"}' '{"user":{"login":"eli"},"state":"DISMISSED"}' ;;
    'api -X GET search/issues '*) echo '{"items": [
        {"number": 9, "title": "Open", "state": "open", "updated_at": "2026-12-08T01:00:00Z", "html_url": "u9", "pull_request": {}},
        {"number": 8, "title": "Merged", "state": "closed", "updated_at": "2026-12-08T00:00:00Z", "html_url": "u8",
         "pull_request": {"merged_at": "2026-12-07T23:00:00Z"}}]}' ;;
    *) echo "unexpected: $*" >&2; exit 1 ;;
esac
SH
chmod +x "$WORK/forge/bin/gh"
# A comment keeps an approval; a later request for changes or a dismissal ends it.
[ "$(PATH="$WORK/forge/bin:$PATH" python3 scripts/forge.py --repo ana/acme approvals 7 | tr '\n' ' ')" = 'bia duda ' ] \
    || fail 'forge.py approvals counts the wrong people'
out=$(PATH="$WORK/forge/bin:$PATH" python3 scripts/forge.py --repo ana/acme prs)
python3 - "$out" <<'PY'
import json, sys
rows = json.loads(sys.argv[1])
assert [(r['number'], r['state'], r['date']) for r in rows] == [(9, 'open', '2026-12-08'), (8, 'merged', '2026-12-07')], rows
PY
must_fail 'a service that refuses' 'forge.py: unexpected' env PATH="$WORK/forge/bin:$PATH" python3 scripts/forge.py --repo ana/acme approvals 8
# B-044: the repository comes from the origin remote, without the service (whose fake refuses `repo view`).
git init -q "$WORK/remote-only" && git -C "$WORK/remote-only" remote add origin git@github.com:ana/acme.git
[ "$(cd "$WORK/remote-only" && PATH="$WORK/forge/bin:$PATH" python3 "$OLDPWD/scripts/forge.py" repo)" = ana/acme ] \
    || fail 'forge.py repo asks the service when the remote names the repository'
# S-054, S-055: every operation on a fake GitLab and a fake Gitea, and a service the kit does not know.
python3 "$KIT/tools/test-services.py" scripts "$WORK/services" || fail 'an operation on GitLab or Gitea'
# S-056: tools/parity.py writes one service's column of docs/parity.md, and only that.
cp "$KIT/docs/parity.md" "$WORK/parity.md"
python3 - "$KIT/tools/parity.py" "$WORK/parity.md" <<'PY' || fail 'parity.py writes the wrong cells'
import importlib.util, pathlib, sys
spec = importlib.util.spec_from_file_location('parity', sys.argv[1])
parity = importlib.util.module_from_spec(spec)
spec.loader.exec_module(parity)
parity.PAGE = pathlib.Path(sys.argv[2])
before = parity.PAGE.read_text().splitlines()
parity.write('gitea', {'review': (True, 'the comment on #3'), 'dashboard': (None, 'a | b')}, '2026-12-08')
after = parity.PAGE.read_text().splitlines()
changed = [(b, a) for b, a in zip(before, after) if a != b]
assert len(before) == len(after) and len(changed) == 2, changed
assert changed[0][1].endswith('| yes: the comment on #3 (2026-12-08) |'), changed[0][1]
assert changed[1][1].endswith('| by hand: a / b (2026-12-08) |'), changed[1][1]
assert all(a.split('|')[1:4] == b.split('|')[1:4] for b, a in changed), 'another column changed'
PY
cp docs/team.toml "$WORK/team.toml" && sed -i '1a service = "bitbucket"' docs/team.toml
must_fail 'an unknown service' 'is not github, gitlab or gitea' python3 scripts/team.py check
cp "$WORK/team.toml" docs/team.toml

step 'The Second Brain: notes are found, kept well formed and asked for'
has "$(cat docs/brain/glossary.md)" "Updated: $MADE"
has "$(python3 scripts/status.py)" 'Second Brain: 1 note in docs/brain'
has "$(python3 scripts/brain.py find owner)" 'docs/brain/glossary.md: Glossary.'
has "$(python3 scripts/brain.py find owner confirms)" 'docs/decisions.md:'
has "$(python3 scripts/brain.py find quasar)" 'Nothing is known about "quasar" yet'
printf '# Cache\n\n> The cache is per user, by decisão D-002.\n\nTags: cache\nUpdated: 2026-11-24\n' \
    >docs/brain/cache.md
must_fail 'a note missing from the index' 'the table of notes is out of date' python3 scripts/brain.py check
python3 scripts/brain.py index >/dev/null
python3 scripts/brain.py check
has "$(cat docs/brain/README.md)" '| [Cache](cache.md) | The cache is per user, by decisão D-002. | cache | 2026-11-24 |'
has "$(python3 scripts/brain.py find DECISAO cache)" 'docs/brain/cache.md: Cache.'   # case and accents ignored
sed -i '/^> /d' docs/brain/cache.md
must_fail 'a note without its summary' 'cache.md: no summary' python3 scripts/brain.py check
printf '# Cache\n\n> Per user (D-999).\n\nTags: cache\nUpdated: 2026-11-24\n' >docs/brain/cache.md
must_fail 'a note citing a decision that does not exist' 'cache.md:3: D-999 is cited' python3 scripts/check-docs.py
cp docs/brain/cache.md docs/brain/Cache_Notes.md
python3 scripts/brain.py index >/dev/null
must_fail 'a note not named in lower case with hyphens' 'name it in lower case with hyphens' python3 scripts/brain.py check
rm docs/brain/cache.md docs/brain/Cache_Notes.md && python3 scripts/brain.py index >/dev/null
mkdir -p docs/brain/old && printf '# Old\n\n> Old.\n\nUpdated: 2026-11-24\n' >docs/brain/old/old.md
must_fail 'a note in a subfolder, where nothing finds it' 'notes sit directly in docs/brain' python3 scripts/brain.py check
rm -r docs/brain/old
# S-015: a note's owner is a member, and CODEOWNERS asks for their review.
printf '# Cache\n\n> Per user.\n\nTags: cache\nUpdated: 2026-11-24\nOwner: zed\n' >docs/brain/cache.md
python3 scripts/brain.py index >/dev/null
must_fail 'a note owned by someone outside the team' "Owner 'zed' is not a member" python3 scripts/brain.py check
sed -i 's/^Owner: zed$/Owner: ana/' docs/brain/cache.md
must_fail 'an owned note that CODEOWNERS does not name' 'has no line in .github/CODEOWNERS' python3 scripts/brain.py check
python3 scripts/team.py codeowners --write && python3 scripts/brain.py check >/dev/null
has "$(cat .github/CODEOWNERS)" '/docs/brain/cache.md @ana'
# B-033: a line written by hand stays; a note whose path would break the file is left out.
echo '/app/ @ana' >>.github/CODEOWNERS && cp docs/brain/cache.md 'docs/brain/two words.md'
python3 scripts/team.py codeowners --write && has "$(cat .github/CODEOWNERS)" '/app/ @ana'
! grep -q 'two words' .github/CODEOWNERS || fail 'a note path that breaks CODEOWNERS'
# The last line that matches wins: a hand line comes before the leader's, so `* @x` cannot take them.
[ "$(grep -n '^/app/ ' .github/CODEOWNERS | cut -d: -f1)" -lt "$(grep -n '^/.github/ ' .github/CODEOWNERS | cut -d: -f1)" ] \
    || fail 'a hand line of CODEOWNERS overrides the leader'
rm 'docs/brain/two words.md' && sed -i '/^\/app\/ @ana$/d' .github/CODEOWNERS
rm docs/brain/cache.md && python3 scripts/brain.py index >/dev/null && python3 scripts/team.py codeowners --write
git add -A && git commit -qm 'Work so far' && git update-ref refs/remotes/origin/main HEAD
# A note that cites a file changed after it is named when a session starts.
printf '# Readme\n\n> The README says how to run it.\n\nTags: docs\nUpdated: 2000-01-01\n\nSee [the README](../../README.md) and `scripts/status.py`.\n' \
    >docs/brain/readme.md
has "$(python3 scripts/brain.py stale)" 'docs/brain/readme.md: cites README.md, changed '
has "$(python3 scripts/status.py)" '1 notes may be stale, since a file they cite changed after them: docs/brain/readme.md (README.md)'
sed -i "s/^Updated: 2000-01-01/Updated: $(date +%F)/" docs/brain/readme.md
has "$(python3 scripts/brain.py stale)" 'No note cites a file changed after it.'
rm docs/brain/readme.md
# Alone, a pull request of another account (a bot) passes the Agreement check: nobody else agrees.
python3 scripts/agreement.py check --base HEAD~1 --head HEAD --author 'dependabot[bot]' --approved '' >/dev/null \
    || fail 'alone, the pull request of a bot never passes'
# The Stop hook asks once per set of changed files, and not when a note changed.
[ -z "$(echo '{}' | python3 scripts/brain.py nudge)" ] || fail 'the nudge spoke with nothing changed'
echo 'print(1)' >tool.py
has "$(echo '{}' | python3 scripts/brain.py nudge)" '"decision": "block"'
[ -z "$(echo '{}' | python3 scripts/brain.py nudge)" ] || fail 'the nudge asked twice for the same files'
echo 'print(2)' >tool2.py
[ -z "$(echo '{"stop_hook_active": true}' | python3 scripts/brain.py nudge)" ] || fail 'the nudge looped'
has "$(echo 'not json' | python3 scripts/brain.py nudge)" '"decision": "block"'
echo '- One more word.' >>docs/brain/glossary.md && echo 'print(3)' >tool3.py
[ -z "$(echo '{}' | python3 scripts/brain.py nudge)" ] || fail 'the nudge spoke although a note changed'
git checkout -q docs/brain/glossary.md && rm tool.py tool2.py tool3.py
python3 - <<'PYJ'
import json
hooks = json.load(open('.claude/settings.json'))['hooks']
assert 'brain.py" nudge' in hooks['Stop'][0]['hooks'][0]['command'], 'the Stop hook does not run the nudge'
PYJ
echo 'ok'

step 'The code review: every file is accounted for, and a pull request waits for it'
git checkout -qb review-test
printf 'def f(x=[]):\n    x.append(1)\n    return x\n' >src_review.py
git add -A && git commit -qm 'A change to review'
gate() { printf '{"tool_name": "Bash", "tool_input": {"command": "%s"}}' "$1" | python3 scripts/review.py gate; }
gate 'ls -la' || fail 'the gate blocked a command that opens no pull request'
gate 'gh pr ready 12 --undo' || fail 'the gate blocked turning a pull request back into a draft'
must_fail 'a pull request through another shell' 'no code review recorded' gate "bash -lc 'gh -R ana/acme pr create'"
hook=$(python3 -c 'import json; print(json.load(open(".claude/settings.json"))["hooks"]["PreToolUse"][0]["hooks"][0]["command"])')
mv scripts/review.py "$WORK/review.py.bak"                          # an old branch: the hook lets everything through
echo '{"tool_input": {"command": "gh pr create"}}' | CLAUDE_PROJECT_DIR=$PWD sh -c "$hook" \
    || fail 'the hook blocked a command although scripts/review.py is missing'
mv "$WORK/review.py.bak" scripts/review.py
echo '{"tool_input": {"command": "gh pr create"}}' | CLAUDE_PROJECT_DIR=$PWD sh -c "$hook" 2>/dev/null \
    && fail 'the hook of Claude Code let an unreviewed pull request through'
must_fail 'a pull request without a review' 'no code review recorded' gate 'gh pr create --fill'
# The same through the REST API, as cloud sessions open pull requests; a read of them goes through.
for call in 'gh api repos/ana/acme/pulls -f title=x -f head=b -f base=main' \
            'gh api --method=POST repos/ana/acme/pulls --input pr.json' \
            'gh -R ana/acme api -X POST repos/ana/acme/pulls/12/ccr/ready_for_review' \
            'cd /x && gh api repos/ana/acme/pulls -F title=x > out.json' \
            'gh api repos/ana/acme/pulls -ftitle=x -fhead=b -fbase=main' \
            'gh pr list --head b\ngh api repos/ana/acme/pulls -f title=x' \
            'echo opening # the pull request\ngh api repos/ana/acme/pulls -f title=x'; do   # \n: a line break in the JSON
    must_fail "a pull request through gh api ($call)" 'no code review recorded' gate "$call"
done
for call in 'gh api repos/ana/acme/pulls?state=open' 'gh api repos/ana/acme/pulls -X GET -f state=open' \
            'gh api repos/ana/acme/pulls/12/comments -f body=x' 'gh api -X PUT repos/ana/acme/pulls/12/merge' \
            'echo gh api repos/ana/acme/pulls -f title=x'; do
    gate "$call" || fail "the gate blocked a call that opens no pull request ($call)"
done
must_fail 'gate --pr, by hand, without a review' 'no code review recorded' python3 scripts/review.py gate --pr
# Pi's extension and OpenCode's plugin give the state and refuse the same pull request.
if command -v node >/dev/null; then
    PROJECT=$PWD node --input-type=module >/dev/null <<'JS' || fail 'the extension of Pi or the plugin of OpenCode'
import { pathToFileURL } from 'node:url';
const dir = process.env.PROJECT, on = {}, ctx = { cwd: dir };
const load = (f) => import(pathToFileURL(`${dir}/${f}`).href);
(await load('.pi/extensions/project-kit.js')).default({ on: (e, f) => { on[e] = f; } });
const no = on.tool_call({ toolName: 'bash', input: { command: 'gh pr create --fill' } }, ctx);
if (!no?.block || !no.reason.includes('no code review recorded')) throw new Error(`pi let it through: ${JSON.stringify(no)}`);
if (on.tool_call({ toolName: 'bash', input: { command: 'ls' } }, ctx)) throw new Error('pi blocked ls');
on.session_start();
if (!on.before_agent_start({}, ctx)?.message?.content) throw new Error('pi gave no state');
if (on.before_agent_start({}, ctx)) throw new Error('pi gave the state twice');
const plugin = (await load('.opencode/plugins/project-kit.js')).default;
// OpenCode 2: setup() registers a hook on the context of each call and one before each tool.
const hooks = {};
const hook = (domain) => async (name, f) => { hooks[`${domain}.${name}`] = f; };
await plugin.setup({ location: { directory: dir }, session: { hook: hook('session') }, tool: { hook: hook('tool') } });
hooks['tool.execute.before']({ tool: 'shell', input: { command: 'ls' } });
let refused = '';
try { hooks['tool.execute.before']({ tool: 'shell', input: { command: 'gh pr create' } }); } catch (e) { refused = e.message; }
if (!refused.includes('no code review recorded')) throw new Error('opencode 2 let it through');
const context = { sessionID: 's', system: [] };
hooks['session.context'](context);
if (!context.system[0]?.text?.trim()) throw new Error('opencode 2 gave no state');
// OpenCode 1: server() returns its hooks.
const oc = await plugin.server({ worktree: dir, directory: dir });
await oc['tool.execute.before']({ tool: 'bash' }, { args: { command: 'ls' } });
refused = '';
try { await oc['tool.execute.before']({ tool: 'bash' }, { args: { command: 'gh pr create' } }); } catch (e) { refused = e.message; }
if (!refused.includes('no code review recorded')) throw new Error('opencode 1 let it through');
const out = { system: [] };
await oc['experimental.chat.system.transform']({ sessionID: 's' }, out);
if (!out.system.join('').trim()) throw new Error('opencode 1 gave no state');
JS
fi
printf '{"toolName": "bash", "toolArgs": "{\\"command\\": \\"gh pr ready 3\\"}"}' \
    | python3 scripts/review.py gate --format copilot >"$WORK/gate.json" 2>/dev/null && fail 'the Copilot gate let it through'
has "$(cat "$WORK/gate.json")" '"permissionDecision": "deny"'
# Antigravity stops the tool when its hook fails or prints no JSON: the hook prints its decision, and only deny refuses.
ag_gate() {
    python3 -c "import json; print(json.load(open('.agents/hooks.json'))['project-kit-co-op']['PreToolUse'][0]['hooks'][0]['command'])" \
        >"$WORK/ag.sh"
    printf '{"toolCall": {"name": "run_command", "args": {"CommandLine": "%s"}}}' "$1" | bash "$WORK/ag.sh"
}
has "$(ag_gate 'gh pr create --fill')" '"decision": "deny"'
has "$(ag_gate 'ls')" '"decision": "allow"'
mv scripts/review.py "$WORK/review.py"
has "$(ag_gate 'gh pr create --fill')" '"decision": "allow"'       # an old branch without the gate
mv "$WORK/review.py" scripts/review.py
echo dirty >>src_review.py
must_fail 'a review of uncommitted work' 'commit the work first' python3 scripts/review.py prepare
git checkout -q src_review.py
has "$(python3 scripts/review.py prepare)" 'src_review.py'
has "$(cat .review/rules.md)" 'docs/review.md'                    # the project's rule.json reaches every file
# The cross review: off by default, skipped where no other CLI is, and read-only with the maker's sign-in.
has "$(python3 scripts/review.py cross)" 'the cross review is off'
sed -i 's/^cross_review = false/cross_review = true/' docs/review.toml
code=0; PATH=/usr/bin:/bin python3 scripts/review.py cross 2>"$WORK/cross.err" || code=$?
[ "$code" = 3 ] && has "$(cat "$WORK/cross.err")" 'is not installed here' || fail 'the cross review without another CLI'
mkdir -p "$WORK/cross/bin"
cat >"$WORK/cross/bin/codex" <<'SH'
#!/bin/sh
# A fake codex: signed in as FAKE_CODEX_LOGIN says; exec read-only, an answer of the schema, no API key in sight.
if [ "$1 $2" = 'login status' ]; then echo "${FAKE_CODEX_LOGIN:-Logged in using ChatGPT}"; exit 0; fi
case " $* " in *' exec --sandbox read-only '*' model_provider="openai" '*) ;; *) echo "fake codex: unexpected: $*" >&2; exit 1 ;; esac
[ -z "${OPENAI_API_KEY:-}${CODEX_API_KEY:-}" ] || { echo 'fake codex: an API key reached the reviewer' >&2; exit 1; }
cat >/dev/null
while [ $# -gt 0 ]; do [ "$1" = --output-last-message ] && out=$2; shift; done
cat >"$out" <<'JSON'
{"summary": "Adds f.", "coverage": {"reviewed": ["src_review.py"], "skipped": []}, "behavior_changes": [],
 "findings": [{"severity": "high", "category": "bug", "path": "src_review.py", "start_line": 1, "end_line": null,
               "content": "The default list is shared between calls.", "suggestion": null}]}
JSON
SH
cat >"$WORK/cross/bin/claude" <<'SH'
#!/bin/sh
[ -z "${ANTHROPIC_API_KEY:-}${ANTHROPIC_BASE_URL:-}${ANTHROPIC_AUTH_TOKEN:-}" ] \
    || { echo 'fake claude: an API key or another provider reached the reviewer' >&2; exit 1; }
if [ "$1 $2" = 'auth status' ]; then echo '{"loggedIn": true, "authMethod": "claude.ai"}'; exit 0; fi
case " $* " in *' --allowedTools Read(./**),Grep,Glob '*) ;; *) echo "fake claude: not read-only: $*" >&2; exit 1 ;; esac
cat >/dev/null
echo '{"is_error": false, "structured_output": {"summary": "Fine.", "coverage": {"reviewed": ["src_review.py"], "skipped": []}, "findings": [], "behavior_changes": []}}'
SH
chmod +x "$WORK/cross/bin/codex" "$WORK/cross/bin/claude"
out=$(PATH="$WORK/cross/bin:$PATH" OPENAI_API_KEY=sk-test python3 scripts/review.py cross --by codex) \
    || fail 'the cross review by codex'
has "$out" 'codex found 1 findings'
has "$out" 'src_review.py:1'
has "$(PATH="$WORK/cross/bin:$PATH" ANTHROPIC_API_KEY=sk-test env -u CLAUDECODE -u CLAUDE_CODE_SESSION_ID CODEX_THREAD_ID=t \
    python3 scripts/review.py cross)" 'claude found 0 findings'              # under Codex, Claude reviews
# Claude Code on another provider's models (a local one here): Claude's own models, on the plan, review.
has "$(PATH="$WORK/cross/bin:$PATH" CLAUDECODE=1 ANTHROPIC_BASE_URL=http://localhost:11434 ANTHROPIC_AUTH_TOKEN=ollama \
    python3 scripts/review.py cross)" 'claude found 0 findings'
code=0; PATH="$WORK/cross/bin:$PATH" FAKE_CODEX_LOGIN='Logged in using an API key' \
    python3 scripts/review.py cross --by codex 2>"$WORK/cross.err" || code=$?
[ "$code" = 3 ] && has "$(cat "$WORK/cross.err")" 'not signed in with ChatGPT' || fail 'a codex that would bill an API key'
PATH="$WORK/cross/bin:$PATH" python3 scripts/review.py cross --by codex >/dev/null   # the last one, for the record below
git checkout -q docs/review.toml
echo '{"summary": "x", "coverage": {"reviewed": []}, "findings": []}' >.review/result.json
must_fail 'a review that leaves a file out' 'not every file of the plan' python3 scripts/review.py record .review/result.json
cat >.review/result.json <<'JSON'
{"summary": "Adds f.", "coverage": {"reviewed": ["src_review.py"]}, "behavior_changes": [],
 "findings": [{"path": "src_review.py", "start_line": 1, "severity": "high", "category": "bug",
               "content": "A mutable default is shared between calls.", "outcome": "open"}]}
JSON
has "$(python3 scripts/review.py record .review/result.json)" '1 critical or high still open'
has "$(tail -n 1 docs/dashboard/reviews.tsv)" '+codex'                     # the record names the cross review
must_fail 'a high finding left open' 'left findings open' gate 'gh pr create'
sed -i 's/"open"}/"fixed"}/' .review/result.json
python3 scripts/review.py record .review/result.json >/dev/null
git add -A && git commit -qm 'Record the review'                   # the record itself does not make it stale
must_fail 'a pull request whose checks have not passed' 'check-all.sh has not passed' gate 'gh pr create'
python3 scripts/review.py checked pass
gate 'git push && gh pr create --fill' || fail 'the gate blocked a reviewed change'
python3 scripts/review.py gate --pr >/dev/null || fail 'gate --pr refused a reviewed change'
# A run of check-all.sh that left out a step is partial: enough for a change of no code, not for code.
python3 scripts/review.py checked partial --step 'the tests (NO_TESTS=1)'
must_fail 'a change of code whose checks left out a step' 'left out steps on a change of code' gate 'gh pr create'
has "$(python3 scripts/status.py)" 'but left out: the tests (NO_TESTS=1)'
python3 scripts/review.py checked pass
echo 'y = 1' >>src_review.py && git commit -qam 'A fix after the review'
must_fail 'a change made after its review' 'no code review recorded' gate 'gh pr create'
has "$(python3 scripts/status.py)" 'was on an earlier state of the change'
has "$(python3 scripts/review.py check 2>&1)" 'warning'
# The CI (checks.yml) fails where the hook only reminds: on the commit of the pull request, not the merge.
must_fail 'the CI on a change made after its review' 'no code review recorded' \
    python3 scripts/review.py check --strict --base main --head HEAD
python3 scripts/review.py check --strict --base main --head HEAD~1 || fail 'the CI refused a reviewed commit'
git checkout -q HEAD~1 && echo 'z = 2' >>src_review.py   # the working tree does not count with --head
python3 scripts/review.py check --strict --base main --head HEAD || fail 'the CI read the working tree'
git checkout -q src_review.py && git checkout -q review-test
must_fail 'the CI with a base that does not exist' 'could not run' \
    python3 scripts/review.py check --strict --base nowhere --head HEAD
# S-092 (AC-1): with the automatic review on, a small change of code goes without a review here, and
# the hook and the CI follow it; a change to a contract does not.
start=$(git rev-parse HEAD)
sed -i 's/^ci_review = false/ci_review = true/' docs/review.toml && git commit -qam 'The automatic review is on'
printf 'z = 0\n' >>src_review.py && git commit -qam 'One line'
must_fail 'a change that turns its own sized review on' 'no code review recorded' \
    python3 scripts/review.py check --strict --base main --head HEAD      # the settings are main's
git reset -q --hard "$start" && git checkout -q main
sed -i 's/^ci_review = false/ci_review = true/' docs/review.toml && git commit -qam 'The automatic review is on'
git checkout -q review-test && git merge -q --no-edit main
printf 'a = 1\nb = 2\nc = 3\nd = 4\ne = 5\n' >>src_review.py && git commit -qam 'Five lines'
has "$(python3 scripts/review.py classify --base main)" 'no local review needed'
python3 scripts/review.py check --strict --base main --head HEAD || fail 'the CI asked a small change for a local review'
mkdir -p docs/contracts/orders && printf 'version = "1.0.0"\nowner = "ana"\ntest = "true"\n' >docs/contracts/orders/contract.toml
git add -A && git commit -qm 'A contract'
has "$(python3 scripts/review.py classify --base main)" 'docs/contracts/orders/contract.toml is a sensitive path'
must_fail 'a contract with no review here' 'docs/contracts/orders/contract.toml is a sensitive path' \
    python3 scripts/review.py check --strict --base main --head HEAD
must_fail 'the rules with no review here' 'AGENTS.md is a sensitive path' \
    sh -c "echo >>AGENTS.md && python3 scripts/review.py check --strict --base main"
git checkout -q AGENTS.md && git reset -q --hard "$start" && git checkout -q main && git reset -q --hard HEAD~1 \
    && git checkout -q review-test
has "$(cat .github/workflows/checks.yml)" 'review.py check --strict --base "origin/$BASE" --head "$HEAD"'
python3 scripts/dashboard.py --no-prs --out "$WORK/site/review.html" >/dev/null
python3 - "$WORK/site/review.html" <<'PYR'
import re, sys
page = open(sys.argv[1], encoding='utf-8').read()
section = re.search(r'<h2 class="h2">(Code review|Revisão de código).*?</section>', page, re.S)
assert section, 'the dashboard has no code review section'
assert '1 / 1' in section[0] and '0·1·0·0' in section[0], 'the review recorded is not in the section'
# The outside project is named only in the footer.
assert 'open-code-review' not in page.replace(re.search(r'<p class="foot">[^\n]*alibaba[^\n]*</p>', page)[0], ''), \
    'open-code-review is named outside the footer'
PYR
git checkout -q main && git branch -qD review-test && rm -rf .review

step 'A source that disagrees is reported, and the session still starts'
sed -i 's/^P2\tnot-started/P9\tnot-started/' docs/dashboard/phases.tsv
has "$(python3 scripts/status.py)" 'STATE: THE SOURCES DISAGREE'
git checkout -q docs/dashboard/phases.tsv
# A fast check that fails now opens the report.
printf 'B-999\tnot a row\n' >>docs/backlog/deferred.tsv
out=$(python3 scripts/status.py)
[[ "$(head -n 1 <<<"$out")" == 'RED: Backlog register fails now'* ]] || fail "the report does not open with the red check: $out"
git checkout -q docs/backlog/deferred.tsv
out=$(python3 scripts/status.py)
! grep -q '^RED:' <<<"$out" || fail "a red check is left: $(grep '^RED:' <<<"$out")"
# An estimate in words leaves its phase out of the forecast, which would fall to today.
sed -i 's/^| \*\*P2\*\* \(.*\) | [0-9]* |$/| **P2** \1 | to be seen |/' docs/roadmap.md
must_fail 'a phase to do with no number of days' 'P2 ("to be seen") is not a number of days' python3 scripts/dashboard.py --check
sed -i 's/| to be seen |$/| 2,5 |/' docs/roadmap.md
python3 scripts/dashboard.py --check >/dev/null || fail 'an estimate of two and a half days'
git checkout -q docs/roadmap.md
# A phase set aside is paused: it keeps its estimate, and the state says so.
sed -i 's/^P2\tnot-started/P2\tpaused/' docs/dashboard/phases.tsv
python3 scripts/dashboard.py --check >/dev/null || fail 'a paused phase'
has "$(python3 scripts/status.py)" 'Paused: P2'
git checkout -q docs/dashboard/phases.tsv

step 'Another choice of agents, with copies instead of links'
cp -R "$KIT/project-template" "$WORK/solo"
(cd "$WORK/solo" && ./init-project.sh --name Solo --tools claude,codex --copy </dev/null >/dev/null \
    && [ -d .agents/skills ] && [ ! -L .agents/skills ] && [ ! -e .pi ] && [ ! -e .cursor ] && [ ! -e .opencode ] \
    && python3 scripts/check-docs.py >/dev/null) || fail 'init-project.sh --tools claude,codex --copy'
# Antigravity and Cursor read the skills in .agents/skills too; --tools gemini, from before
# Antigravity took the place of Gemini CLI, gives Antigravity's files.
cp -R "$KIT/project-template" "$WORK/gem"
(cd "$WORK/gem" && ./init-project.sh --name Gem --tools gemini </dev/null >/dev/null \
    && [ -f .agents/skills/build-prototype/SKILL.md ] && [ -f .agents/hooks.json ] && [ ! -e .gemini ] \
    && [ ! -e .codex ] && [ ! -e CLAUDE.md ]) \
    || fail 'init-project.sh --tools gemini gives the files of Antigravity'
# A project made before Antigravity keeps its Gemini CLI hook working.
(cd "$WORK/gem" && python3 scripts/status.py --hook gemini | python3 -c "import json, sys; assert 'hookSpecificOutput' in json.load(sys.stdin)") \
    || fail 'status.py --hook gemini, for a project made before Antigravity'
# S-007: a copy that lags, or a link that a clone without links made a file, is named with its fix.
echo 'One more line.' >>"$WORK/solo/.agents/skills/fix-prose/SKILL.md"
must_fail 'a copy of the skills that lags' 'is a copy that differs from .claude/skills' python3 "$WORK/solo/scripts/check-docs.py"
rm "$WORK/gem/.agents/skills" && printf '../.claude/skills' >"$WORK/gem/.agents/skills"
must_fail 'a link checked out as a file' 'is not a link to .claude/skills nor a copy' python3 "$WORK/gem/scripts/check-docs.py"
# S-006: line ends are LF in every checkout.
[ "$(git -C "$WORK/acme" check-attr eol -- scripts/status.py)" = 'scripts/status.py: eol: lf' ] || fail 'the scripts are not LF in a checkout'
echo 'ok'

step 'The user-level files install, and a second run changes nothing but the rules'
export HOME="$WORK/home"
mkdir -p "$HOME/.claude" && echo 'My own notes.' >"$HOME/.claude/CLAUDE.md"
"$KIT/user-level/install-user.sh" --owner Ana --owner-lang 'Brazilian Portuguese' --dashboard-lang pt-BR \
    --timezone America/Sao_Paulo --license MIT --github ana </dev/null >/dev/null
"$KIT/user-level/install-user.sh" </dev/null >"$WORK/second.log"
for file in "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md" "$HOME/.pi/agent/AGENTS.md"; do
    [ "$(grep -c 'working rules, begin' "$file")" = 1 ] || fail "the rules are not exactly once in $file"
    [ "$(grep -c 'owner defaults, begin' "$file")" = 1 ] || fail "the defaults are not exactly once in $file"
    has "$(cat "$file")" 'Time zone: America/Sao_Paulo'
done
has "$(cat "$HOME/.claude/CLAUDE.md")" 'My own notes.'
has "$(cat "$WORK/second.log")" 'kept yours'
[ -f "$HOME/.claude/skills/capture-lesson/SKILL.md" ] || fail 'the skills were not copied'
[ ! -e "$HOME/.config/opencode" ] || fail 'the files of OpenCode, which is not here'
# OpenCode reads Claude's files while it has none of its own; alone, it gets its own.
has "$("$KIT/user-level/install-user.sh" --tools claude,opencode </dev/null)" 'opencode -> reads'
"$KIT/user-level/install-user.sh" --tools opencode </dev/null >/dev/null
has "$(cat "$HOME/.config/opencode/AGENTS.md")" 'owner defaults, begin'
[ -f "$HOME/.config/opencode/skills/capture-lesson/SKILL.md" ] || fail 'the skills of OpenCode'
echo 'ok'

step 'Beside the original Project Kit, the user-level rules are written once'
# The Co-op kit's rules went in first; the original's came after, with its defaults.
mkdir -p "$WORK/both/.claude"
{ cat "$KIT/user-level/AGENTS.global.md"; echo
  printf '<!-- agent-project-kit: working rules, begin -->\nThe original rules.\n<!-- agent-project-kit: working rules, end -->\n'
  printf '<!-- agent-project-kit: owner defaults, begin -->\n- Time zone: Europe/Lisbon\n<!-- agent-project-kit: owner defaults, end -->\n'  # the original's
} >"$WORK/both/.claude/CLAUDE.md"
out=$(HOME="$WORK/both" "$KIT/user-level/install-user.sh" --tools claude </dev/null)
has "$out" "the original Project Kit's are there"
[ "$(grep -c 'working rules, begin' "$WORK/both/.claude/CLAUDE.md")" = 1 ] \
    && has "$(cat "$WORK/both/.claude/CLAUDE.md")" 'The original rules.' || fail 'the rules of both kits'
[ "$(grep -c 'owner defaults, begin' "$WORK/both/.claude/CLAUDE.md")" = 1 ] || fail 'the defaults of both kits'
[ ! -e "$WORK/both/.claude/skills" ] || fail 'the skills went over the original'"'"'s'
echo 'ok'

step 'The installer makes a new project, puts it on GitHub and turns the review on'
# A stand-in for the GitHub CLI: it records what it was asked, keeps the
# secrets and the ruleset in files, and creates repositories as local bare
# ones, which git reaches through the url.insteadOf below.
export FAKE_GH="$WORK/fake-gh"
mkdir -p "$FAKE_GH/bin" "$FAKE_GH/remote"
cat >"$FAKE_GH/bin/gh" <<'SH'
#!/usr/bin/env bash
echo "gh $*" >>"$FAKE_GH/calls.log"
case "$1 $2" in
    'auth status') echo "  - Token scopes: 'repo', 'workflow'" ;;
    'auth git-credential') ;;
    'api user') echo ana ;;
    'config get') echo https ;;
    'repo view') [ "$3" = --json ] && { echo ana/demo; exit; }; [ -d "$FAKE_GH/remote/$3.git" ] ;;
    'repo create') git init -q --bare "$FAKE_GH/remote/$3.git" ;;
    'secret list') cat "$FAKE_GH/secrets" 2>/dev/null || true ;;
    'secret set') cat >"$FAKE_GH/token"; printf '%s\t2026-11-24\n' "$3" >>"$FAKE_GH/secrets" ;;
    'api repos/'*) case "$*" in *owner.type*) echo User; exit ;; *kit-data*) f=data.json ;; *'main checks'*) f=checks.json ;; *) f=ruleset.json ;; esac
        [ -f "$FAKE_GH/$f" ] && echo 7 || true ;;
    'api -X')
        [ "$3" = PATCH ] && { cat >"$FAKE_GH/merge.json"; exit; }     # S-093: the messages of a merge
        if [ -n "${FAKE_GH_FREE:-}" ]; then
            echo 'gh: Upgrade to GitHub Pro or make this repository public to enable this feature. (HTTP 403)' >&2; exit 1
        fi
        body=$(cat); file=ruleset.json
        case "$body" in *'"name": "coop-kit: kit-data"'*) file=data.json ;; *'"name": "coop-kit: main checks"'*) file=checks.json ;; esac
        if [ -n "${FAKE_GH_NO_DATA:-}" ] && [ "$file" = data.json ]; then echo 'gh: Validation Failed (HTTP 422)' >&2; exit 1; fi
        printf '%s' "$body" >"$FAKE_GH/$file"; echo "$3 $4" >>"$FAKE_GH/ruleset.log" ;;
    *) echo "fake gh: unexpected: $*" >&2; exit 1 ;;
esac
SH
chmod +x "$FAKE_GH/bin/gh"
export PATH="$FAKE_GH/bin:$PATH"
git config --global url."$FAKE_GH/remote/".insteadOf https://github.com/
git config --global init.defaultBranch main
cd "$WORK"
CLAUDE_CODE_OAUTH_TOKEN=sk-ant-oat01-test-token "$KIT/install.sh" new demo --no-user --summary 'a demo' \
    --model claude-opus-5-5 </dev/null >"$WORK/new.log" 2>&1 || { cat "$WORK/new.log"; fail 'install.sh new'; }
[ "$(git -C "$FAKE_GH/remote/ana/demo.git" log --format=%s main)" = "Start from Project Kit Co-op $(sed -nE 's/^\| Kit version \| ([^ ]+) \|$/\1/p' "$KIT/project-template/docs/kit.md")" ] \
    || fail 'the first commit did not reach the new repository'
[ ! -e demo/init-project.sh ] && has "$(cat demo/docs/dashboard/config.toml)" 'repo = "ana/demo"' || fail 'the project was not filled'
has "$(cat demo/.github/CODEOWNERS)" '/.github/ @ana'
has "$(cat demo/AGENTS.md)" "Ana, the"   # the owner, from the defaults of the user
has "$(cat "$WORK/new.log")" 'Profile: frontier, for claude-opus-5-5 (docs/profiles.tsv)'
has "$(cat demo/docs/kit.toml)" 'profile = "frontier"'
has "$(cat demo/docs/team.toml)" 'leader = "ana"'   # the login gh is signed in as
# S-004: the team from the installer; without GitHub, a loud warning that nothing holds the merge.
out=$("$KIT/install.sh" new crew --no-github --no-user --leader lia --member bia --member caio </dev/null 2>&1) \
    || { echo "$out"; fail 'install.sh new with members'; }
has "$out" 'WARNING: the team has 3 members'
has "$(cat crew/docs/team.toml)" 'handle = "caio"'
has "$("$KIT/install.sh" detect crew)" 'Team:         3 members, led by lia'
# S-049: the team changes through the installer, for a pull request; update leaves the team alone (B-016).
"$KIT/install.sh" member add dani crew </dev/null >/dev/null && has "$(cat crew/docs/team.toml)" 'handle = "dani"' \
    && "$KIT/install.sh" member remove dani crew </dev/null >/dev/null && ! grep -q dani crew/docs/team.toml \
    || fail 'install.sh member'
must_fail 'member with no action' 'needs add, remove' "$KIT/install.sh" member
must_fail 'update with a member' 'does not change the team' "$KIT/install.sh" update crew --member dani
# S-029: a collaborator joins a clone, and no file of the project changes; a stranger is told to ask the leader.
has "$(COOP_KIT_MEMBER=bia "$KIT/install.sh" join crew --no-user </dev/null 2>&1)" 'You are bia in docs/team.toml'
must_fail 'joining as a stranger' 'coop-kit member add' env COOP_KIT_MEMBER=zed "$KIT/install.sh" join crew --no-user
has "$("$KIT/install.sh" detect "$WORK/elsewhere" --member bia)" 'Team:         you lead it, with bia'
must_fail 'a member who is not a login' 'not added' "$KIT/install.sh" new crew2 --no-github --no-user --member 'bia lima' </dev/null
# Run again with the member put right, the project made by the failed run gets it.
"$KIT/install.sh" new crew2 --no-github --no-user --member bia </dev/null >/dev/null && has "$(cat crew2/docs/team.toml)" 'handle = "bia"' \
    || fail 'a member given to a run again'
# A folder only looked at runs none of its own scripts.
cp -R crew "$WORK/crew-look" && rm "$WORK/crew-look/scripts/team.py" && printf 'open(%s, "w")\n' "'$WORK/ran'" >"$WORK/crew-look/scripts/team.py"
has "$("$KIT/install.sh" detect "$WORK/crew-look")" 'Team:         3 members, led by lia'
[ ! -e "$WORK/ran" ] || fail "detect ran the folder's own team.py"
[ "$(cat "$FAKE_GH/token")" = sk-ant-oat01-test-token ] || fail 'the token was not saved as the secret'
has "$(cat demo/docs/review.toml)" 'ci_review = true'     # S-092: the token turns the sized review on
! grep -q 'sk-ant' "$FAKE_GH/calls.log" || fail 'the token was passed on a command line'
python3 - "$FAKE_GH/ruleset.json" "$FAKE_GH/checks.json" <<'PY'
import json, sys
r = json.load(open(sys.argv[1]))
rules = {x['type']: x.get('parameters') for x in r['rules']}
assert 'required_status_checks' not in rules, 'the bypass of the owner would also pass red checks'
c = json.load(open(sys.argv[2]))
assert c['name'] == 'coop-kit: main checks' and c['bypass_actors'] == [], 'nobody bypasses the required checks'
assert c['conditions']['ref_name']['include'] == ['~DEFAULT_BRANCH']
required = {x['type']: x.get('parameters') for x in c['rules']}['required_status_checks']
checks = [x['context'] for x in required['required_status_checks']]
assert checks == ['Review', 'Backlog, dashboard, pages, records and licences', 'Agreement',
                  'Format, lint, tests and documentation'], checks     # the job of project.yml
assert all(x['integration_id'] == 15368 for x in required['required_status_checks']), 'a status from anyone would do'
assert rules['pull_request']['dismiss_stale_reviews_on_push'] is False, 'alone, nobody approves'
assert rules['pull_request']['require_code_owner_review'] is True
assert rules['pull_request']['required_approving_review_count'] == 0, 'a personal account cannot approve its own'
assert r['bypass_actors'] == [{'actor_id': 5, 'actor_type': 'RepositoryRole', 'bypass_mode': 'pull_request'}]
assert r['conditions']['ref_name']['include'] == ['~DEFAULT_BRANCH']
PY
has "$(cat "$FAKE_GH/ruleset.log")" 'POST repos/ana/demo/rulesets'
has "$(cat "$FAKE_GH/merge.json")" '"squash_merge_commit_message": "PR_BODY", "merge_commit_title": "PR_TITLE"'
has "$(cat "$WORK/new.log")" 'A squash or a merge commit takes the title and the description of the pull request'
# kit-data: nobody deletes or rewrites it; in an organization, only GitHub Actions and the admins write it.
python3 - "$FAKE_GH/data.json" "$KIT/project-template/scripts" <<'PY'
import json, sys
r = json.load(open(sys.argv[1]))
assert r['conditions']['ref_name']['include'] == ['refs/heads/kit-data']
assert {x['type'] for x in r['rules']} == {'deletion', 'non_fast_forward'} and r['bypass_actors'] == [], 'a personal repository takes no app as bypass'
sys.path.insert(0, sys.argv[2]); import forge
r = forge.data_ruleset(org=True)
assert {x['type'] for x in r['rules']} == {'creation', 'update', 'deletion', 'non_fast_forward'}
assert {(x['actor_type'], x['actor_id']) for x in r['bypass_actors']} == {('Integration', 15368), ('RepositoryRole', 5)}
PY
# Run again: the secret is kept, the ruleset updated in place.
"$KIT/install.sh" new demo --no-user </dev/null >"$WORK/again.log" 2>&1 || { cat "$WORK/again.log"; fail 'install.sh new, again'; }
has "$(cat "$WORK/again.log")" 'already set, kept'
has "$(tail -n 1 "$FAKE_GH/ruleset.log")" 'PUT repos/ana/demo/rulesets/7'
# S-003: from two members on, another person approves, on an up-to-date branch, with no bypass.
cp demo/docs/team.toml "$WORK/demo-team.toml"
printf '\n[[member]]\nhandle = "bia"\nlanguage = "en"\ntimezone = "UTC"\n' >>demo/docs/team.toml
has "$(demo/scripts/setup-github.sh --no-token </dev/null)" 'the approval of another person (2 members in docs/team.toml)'
python3 - "$FAKE_GH/ruleset.json" "$FAKE_GH/checks.json" <<'PY'
import json, sys
r = json.load(open(sys.argv[1]))
rules = {x['type']: x.get('parameters') for x in r['rules']}
c = json.load(open(sys.argv[2]))
assert rules['pull_request']['required_approving_review_count'] == 1, 'a team needs the approval of another person'
assert rules['pull_request']['require_code_owner_review'] is True, 'D-049: a pull request could rewrite its own check'
assert c['rules'][0]['parameters']['strict_required_status_checks_policy'] is True, 'the branch must be up to date'
assert r['bypass_actors'] == [], 'nobody bypasses in a team'
assert rules['pull_request']['dismiss_stale_reviews_on_push'] and rules['pull_request']['require_last_push_approval'], 'an approval must see the commits it lets in'
PY
# A team that cannot be read writes no ruleset, never the weaker one.
sed -i 's/^leader = .*/leader = "zed"/' demo/docs/team.toml
before=$(wc -l <"$FAKE_GH/ruleset.log")
has "$(demo/scripts/setup-github.sh --no-token </dev/null)" 'Ruleset: not saved, the team is not known'
[ "$(wc -l <"$FAKE_GH/ruleset.log")" = "$before" ] || fail 'a ruleset was written for a team that cannot be read'
cp "$WORK/demo-team.toml" demo/docs/team.toml
# B-041: a refused ruleset of kit-data is reported on its own; the one of main stands.
out=$(FAKE_GH_NO_DATA=1 demo/scripts/setup-github.sh --no-token </dev/null)
has "$out" 'is not protected: GitHub refused: gh: Validation Failed' && has "$out" 'Ruleset "coop-kit: main": updated.'
! grep -q WARNING <<<"$out" || fail 'a refused kit-data ruleset warned that main is not protected'
# B-040, S3 audit: the second member changes the rules of main only after the merge, since GitHub
# reads the code owners from main, where the leader, the author, is the only one.
before=$(cat "$FAKE_GH/ruleset.json")
"$KIT/install.sh" member add bia demo </dev/null >"$WORK/member.log" 2>&1 || { cat "$WORK/member.log"; fail 'coop-kit member add'; }
has "$(cat "$WORK/member.log")" 'Once the pull request is merged, run coop-kit github'
[ "$(cat "$FAKE_GH/ruleset.json")" = "$before" ] || fail 'the rules of main changed before the team was merged'
cp "$WORK/demo-team.toml" demo/docs/team.toml && (cd demo && python3 scripts/team.py codeowners --write >/dev/null)
# Without rulesets (GitHub Free, private) or with a token that is not one, it says so and goes on.
rm "$FAKE_GH/ruleset.json"
out=$(FAKE_GH_FREE=1 CLAUDE_CODE_OAUTH_TOKEN=not-a-token demo/scripts/setup-github.sh --replace-token </dev/null)
has "$out" 'GitHub Free has no rules for private repositories'
has "$out" 'Secret CLAUDE_CODE_OAUTH_TOKEN: not saved.'
[ "$(cat "$FAKE_GH/token")" = sk-ant-oat01-test-token ] || fail 'a token that is not one replaced the secret'
# B-020: a project made before kit 0.2.0 is sent to the update first.
mkdir -p "$WORK/pre-0.2/scripts" && must_fail 'a project older than 0.2.0' 'update the kit of this project first' \
    demo/scripts/setup-github.sh --no-token --dir "$WORK/pre-0.2" </dev/null
mkdir -p "$WORK/other" && echo x >"$WORK/other/notes.txt"
must_fail 'a folder that is not a project of the kit' 'install.sh existing' "$KIT/install.sh" new "$WORK/other" </dev/null
has "$(cd demo && COOP_KIT_NO_PULL=1 "$KIT/install.sh" update </dev/null)" 'the newest'
echo 'ok'

step 'One line, curl ... | sh: the kit in ~/.coop-kit, the command coop-kit, then the project'
# Piped to sh (dash on Ubuntu), the script has no file: it fetches the kit
# (here, this repository's last commit) and runs that copy with bash.
mkdir -p "$WORK/piped" && cd "$WORK/piped"
export COOP_KIT_URL="$KIT" COOP_KIT_HOME="$WORK/kit-home" COOP_KIT_BIN="$WORK/kit-bin"
sh -s -- new tool --no-github --no-user --summary 'a tool from one line' <"$KIT/install.sh" >"$WORK/piped.log" 2>&1 \
    || { cat "$WORK/piped.log"; fail 'install.sh piped to sh'; }
[ -f "$COOP_KIT_HOME/install.sh" ] && [ -x "$COOP_KIT_BIN/coop-kit" ] || fail 'the kit or the command coop-kit'
[ -f tool/AGENTS.md ] && [ ! -e tool/init-project.sh ] || fail 'the project made from one line'
has "$("$COOP_KIT_BIN/coop-kit" --help)" 'install.sh new NAME'
# Again, with nothing to do and no terminal: the kit is updated and it says what to type.
has "$(sh <"$KIT/install.sh" 2>&1)" 'Run: coop-kit, in the project'
must_fail 'Windows without WSL' 'run this in WSL' env COOP_KIT_UNAME=MINGW64_NT-10.0 sh -s <"$KIT/install.sh"
unset COOP_KIT_URL COOP_KIT_HOME COOP_KIT_BIN
# A beginner: the command's folder goes on the PATH once, in the file a new
# bash reads, and the system's language and time zone answer two questions.
for _ in 1 2; do
    env HOME="$WORK/novice" SHELL=/bin/bash PATH=/usr/bin:/bin COOP_KIT_URL="$KIT" sh <"$KIT/install.sh" >/dev/null 2>&1 \
        || fail 'install.sh piped to sh, for a beginner'
done
[ "$(grep -c 'coop-kit: the command' "$WORK/novice/.bashrc")" = 1 ] || fail 'the PATH line in .bashrc, once'
env LANG=pt_BR.UTF-8 TZ=America/Sao_Paulo "$KIT/install.sh" new falado --no-github --no-user </dev/null >/dev/null 2>&1 \
    || fail 'install.sh new in Portuguese'
has "$(cat falado/docs/dashboard/config.toml)" 'timezone = "America/Sao_Paulo"'
has "$(cat falado/docs/dashboard/config.toml)" 'language = "pt-BR"'
echo 'ok'

step 'An agent installs in the folder it was opened in (INSTALL-AGENT.md)'
# What Claude Code leaves in a new folder, and an empty repository on another branch.
mkdir -p "$WORK/here/.claude" && cd "$WORK/here"
git init -q -b master && echo '{}' >.claude/settings.local.json
"$KIT/install.sh" new . --no-github --no-user --cross-review on --summary 'a tool made here' </dev/null >"$WORK/here.log" 2>&1 \
    || { cat "$WORK/here.log"; fail 'install.sh new . in a folder with only what an agent leaves'; }
has "$(git show HEAD:docs/review.toml)" 'cross_review = true'          # the choice, in the first commit
has "$(cat "$WORK/here.log")" 'Cross review: on'
must_fail 'a cross review neither on nor off' 'needs on or off' "$KIT/install.sh" new x --cross-review yes
[ "$(git branch --show-current)" = main ] && [ "$(git log --format=%s)" != '' ] || fail 'the first commit is not on main'
[ "$(cat .claude/settings.local.json)" = '{}' ] && [ -f .claude/settings.json ] || fail 'the settings of the folder'
has "$(cat README.md)" '# here'
mkdir -p "$WORK/notes" && echo x >"$WORK/notes/a.txt"
must_fail 'a folder with files, taken for a new project' 'install.sh existing' "$KIT/install.sh" new "$WORK/notes" </dev/null
# The prompt the maker pastes points to the procedure, in every page that gives it.
for page in README.md LEIA-ME.md INSTALL.md INSTALACAO.md; do
    has "$(cat "$KIT/$page")" 'https://raw.githubusercontent.com/brahm/project-kit-co-op/main/INSTALL-AGENT.md'
done
# Every option the procedure gives the agent exists.
for option in $(grep -oE -- '--[a-z][a-z-]+' "$KIT/INSTALL-AGENT.md" | sort -u); do
    case "$option" in --summary|--name|--owner|--leader|--owner-lang|--dashboard-lang|--repo-lang|--timezone|--license|--tools|--copy|--install) ;;  # --install is wsl's
        *) grep -qF -- "$option)" "$KIT/install.sh" "$KIT/user-level/install-user.sh" \
               || fail "INSTALL-AGENT.md names $option, which no script has" ;;
    esac
done
echo 'ok'

step 'A repository with links that lead outside it: the installer writes only inside'
# B-007 (security lead S-001): .claude and AGENTS.md of a cloned repository point to the user's own files.
mkdir -p "$WORK/outside/.claude" "$WORK/linked"
echo '{}' >"$WORK/outside/.claude/settings.json" && echo '# Mine' >"$WORK/outside/AGENTS.md"
(cd "$WORK/linked" && git init -q -b main && ln -s "$WORK/outside/.claude" .claude && ln -s "$WORK/outside/AGENTS.md" AGENTS.md \
    && echo '# Linked' >README.md && git add -A && git commit -qm 'Links' \
    && "$KIT/install.sh" existing --no-github --no-user </dev/null >"$WORK/linked.log" 2>&1) \
    || { cat "$WORK/linked.log"; fail 'install.sh existing on a repository with links'; }
[ "$(cat "$WORK/outside/.claude/settings.json")" = '{}' ] || fail 'the installer wrote the settings of the user through a link'
[ "$(cat "$WORK/outside/AGENTS.md")" = '# Mine' ] || fail 'the installer wrote a file outside the project through a link'
[ ! -e "$WORK/outside/.claude/skills" ] || fail 'the installer copied the skills outside the project'
has "$(cat "$WORK/linked.log")" '.claude/settings.json (a link leads outside the project: left alone)'
# The choice of the cross review, through a dangling link of docs/review.toml.
(cd "$WORK/linked" && rm docs/review.toml && ln -s "$WORK/outside/review.toml" docs/review.toml && COOP_KIT_NO_PULL=1 "$KIT/install.sh" update --cross-review on </dev/null >"$WORK/linked2.log" 2>&1) \
    || { cat "$WORK/linked2.log"; fail 'install.sh update on a link'; }
[ ! -e "$WORK/outside/review.toml" ] && has "$(cat "$WORK/linked2.log")" 'leads outside the project' || fail 'the cross review was written through a link'

step 'The installer adds the kit to a project under way without overwriting it'
mkdir -p "$WORK/app/.claude" "$WORK/app/.github/workflows" "$WORK/app/docs"
cd "$WORK/app"
git init -q -b main && git remote add origin https://github.com/ana/app.git
git init -q --bare "$FAKE_GH/remote/ana/app.git"
echo '# Our rules' >AGENTS.md
echo 'Be brief.' >CLAUDE.md
echo '{"permissions": {"allow": ["Bash(npm test)"]}}' >.claude/settings.json
printf 'node_modules/\n.env\n' >.gitignore
echo 'name: CI' >.github/workflows/checks.yml
echo 'Hello {{OWNER}}, from our own templates.' >docs/README.md
echo '# App' >README.md
git add -A && git commit -qm 'The app'
"$KIT/install.sh" existing --no-user </dev/null >"$WORK/existing.log" 2>&1 || { cat "$WORK/existing.log"; fail 'install.sh existing'; }
[ "$(git branch --show-current)" = coop-kit ] || fail 'the kit is not on a branch of its own'
has "$(cat AGENTS.md)" '# Our rules'
has "$(cat AGENTS.md)" '<!-- project-kit-co-op: project rules, begin -->'
has "$(cat CLAUDE.md)" 'Be brief.'
has "$(cat CLAUDE.md)" '@AGENTS.md'
has "$(cat .claude/settings.json)" 'Bash(npm test)'
has "$(cat .claude/settings.json)" 'status.py'
has "$(cat .gitignore)" 'node_modules/'
has "$(cat .gitignore)" '.claude/settings.local.json'
[ "$(cat .github/workflows/checks.yml)" = 'name: CI' ] && [ -f .github/workflows/kit-checks.yml ] || fail 'the workflow of the project'
[ "$(cat docs/README.md)" = 'Hello {{OWNER}}, from our own templates.' ] || fail 'a file of the project was changed'
[ "$(cat README.md)" = '# App' ] && [ -f docs/kit.md ] && [ -x scripts/setup-github.sh ] || fail 'the files of the kit'
has "$(cat docs/dashboard/config.toml)" 'repo = "ana/app"'
has "$(cat "$WORK/existing.log")" 'Kept yours'
has "$(python3 scripts/status.py)" 'STATE: NOT STARTED'
has "$(tail -n 3 "$FAKE_GH/ruleset.log")" 'POST repos/ana/app/rulesets'   # the main one, its checks, then kit-data
has "$(cat "$FAKE_GH/checks.json")" 'Backlog, dashboard, pages, records and licences'   # found in kit-checks.yml
"$KIT/install.sh" existing --no-user </dev/null >"$WORK/existing2.log" 2>&1 || fail 'install.sh existing, again'
has "$(cat "$WORK/existing2.log")" 'The kit is already in'
[ "$(grep -c 'project rules, begin' AGENTS.md)" = 1 ] || fail 'the rules were added twice'
# A project of the original Project Kit is left as it is.
mkdir -p "$WORK/solo/docs" && cd "$WORK/solo" && git init -q -b main
printf '| Template | <https://github.com/brahm/project-kit>, folder `project-template` |\n| Kit version | 1.22.0 |\n' >docs/kit.md
git add -A && git commit -qm 'Solo'
for cmd in existing update github 'new .' auto; do
    ! COOP_KIT_NO_PULL=1 "$KIT/install.sh" $cmd --no-user </dev/null >"$WORK/solo.log" 2>&1 \
        || fail "install.sh $cmd went over the original"
    has "$(cat "$WORK/solo.log")" 'has the original Project Kit'
done
has "$("$KIT/install.sh" detect </dev/null)" 'none, the original Project Kit stays'
[ -z "$(git status --porcelain)" ] && [ "$(git branch --show-current)" = main ] || fail 'the project of the original was changed'
echo 'ok'

step 'With no command, the installer finds where it is and installs accordingly'
# A thread of a Claude Project in the cloud, with no repository: the kit goes
# in the Project's files, without git, and says what to add to the instructions.
mkdir -p "$WORK/cloud/files/uploads" "$WORK/cloud/home" && echo note >"$WORK/cloud/files/uploads/a.txt"
cd "$WORK/cloud/home"
out=$(COOP_KIT_PROJECT_FILES="$WORK/cloud/files" CLAUDECODE=1 CLAUDE_CODE_REMOTE=true "$KIT/install.sh" detect </dev/null)
has "$out" 'a thread of a Claude Project in the cloud'
has "$out" 'Cross review: not here'
# On a computer, the installer tells what the cross review still needs, and sees it ready.
has "$(env -u CLAUDE_CODE_REMOTE PATH="$WORK/cross/bin:/usr/bin:/bin" FAKE_CODEX_LOGIN='Not logged in' "$KIT/install.sh" detect </dev/null)" \
    'not ready: codex not signed in with ChatGPT (codex login)'
has "$(env -u CLAUDE_CODE_REMOTE PATH="$WORK/cross/bin:/usr/bin:/bin" "$KIT/install.sh" detect </dev/null)" 'Cross review: ready'
has "$out" "install.sh existing --no-git --no-github --no-user $WORK/cloud/files"
COOP_KIT_PROJECT_FILES="$WORK/cloud/files" CLAUDECODE=1 CLAUDE_CODE_REMOTE=true "$KIT/install.sh" \
    --summary 'a project with no repository' </dev/null >"$WORK/cloud.log" 2>&1 || { cat "$WORK/cloud.log"; fail 'install.sh in the files of a Project'; }
cd "$WORK/cloud/files"
[ ! -e .git ] && [ -f AGENTS.md ] && [ "$(cat uploads/a.txt)" = note ] || fail 'the kit in the files of a Project'
[ ! -L .agents/skills ] && [ ! -e scripts/__pycache__ ] || fail 'links or caches in the files of a Project'
has "$(cat "$WORK/cloud.log")" 'Add this line to the Project instructions'
has "$(python3 scripts/status.py)" 'STATE: NOT STARTED'
scripts/check-all.sh >/dev/null 2>&1 || fail 'the checks of a project without git'
# On a computer (whatever runs these tests): an empty folder becomes a new
# project; with no gh, no GitHub part.
computer() { env -u CLAUDE_CODE_REMOTE -u CLAUDE_CODE_IS_COWORK COOP_KIT_PROJECT_FILES="$WORK/none" "$@"; }
mkdir -p "$WORK/auto" && cd "$WORK/auto"
out=$(computer PATH="$(dirname "$(command -v git)"):/usr/bin:/bin" "$KIT/install.sh" detect </dev/null)
has "$out" 'Plan:         install.sh new --no-github'
# A remote on another platform: the kit, without the GitHub part.
mkdir -p "$WORK/lab" && cd "$WORK/lab" && git init -q && git remote add origin git@gitlab.example.com:ana/lab.git && echo x >a.txt
out=$(computer "$KIT/install.sh" detect </dev/null)
has "$out" 'remote on gitlab.example.com'
has "$out" 'install.sh existing --no-github'
# The agent is named from what it sets in the shell.
has "$(computer env -u CLAUDECODE -u CLAUDE_CODE_SESSION_ID PI_CODING_AGENT=true "$KIT/install.sh" detect </dev/null)" 'Agent:        Pi'
has "$(computer env -u CLAUDECODE -u CLAUDE_CODE_SESSION_ID CODEX_THREAD_ID=t "$KIT/install.sh" detect </dev/null)" 'Agent:        Codex'
# Claude Code pointed to another provider, or to a model on this computer, is said so.
has "$(computer ANTHROPIC_BASE_URL=https://openrouter.ai/api "$KIT/install.sh" detect </dev/null)" 'Models:       openrouter.ai'
has "$(computer ANTHROPIC_BASE_URL=http://localhost:11434 "$KIT/install.sh" detect </dev/null)" 'a model on this computer'
[[ "$(computer ANTHROPIC_BASE_URL=https://api.anthropic.com "$KIT/install.sh" detect </dev/null)" != *Models:* ]] \
    || fail 'Claude'"'"'s own models taken for another provider'
echo 'ok'

step 'The code graph is optional: without uv it says so'
cd "$WORK/cloud/files"
code=0; PATH=/usr/bin:/bin scripts/code-graph.sh query anything 2>"$WORK/graph.err" || code=$?
[ "$code" = 3 ] && has "$(cat "$WORK/graph.err")" 'uv is not installed' || fail 'code-graph.sh without uv'
has "$(cat "$KIT/project-template/.gitignore")" 'graphify-out/'
echo 'ok'

step 'A team of two on one remote: the records join, and the other person agrees'
# S-080: two clones of a local remote and a fake service, with no network. Later phases add the
# claim of an item and the sync with main to this scenario.
cp -R "$KIT/project-template" "$WORK/crew-src"
(cd "$WORK/crew-src" && git init -q -b main \
    && ./init-project.sh --name Crew --summary 'a team test' --owner Ana --leader ana --repo ana/crew </dev/null >/dev/null \
    && python3 scripts/team.py add bia >/dev/null && seq 1 20 >app.txt \
    && sed -i 's/^P0\tin-progress/P0\tdone/; s/^P2\tnot-started/P2\tin-progress/' docs/dashboard/phases.tsv \
    && git add -A && git commit -qm 'Start Crew') \
    || fail 'the team project'
git clone -q --bare "$WORK/crew-src" "$WORK/crew.git"
git clone -q "$WORK/crew.git" "$WORK/ana" && git clone -q "$WORK/crew.git" "$WORK/bia"
# The service: the reviews, files and open pull requests are files the test writes; comments and labels, files it reads.
mkdir -p "$WORK/crew-gh/bin"
cat >"$WORK/crew-gh/bin/gh" <<'SH'
#!/usr/bin/env bash
a="$*"; n=${a#*/crew/*/}; n=${n%%[!0-9]*}
case "$*" in
    'api repos/ana/crew/pulls/'*'/reviews --paginate --jq .[]') cat "$CREW_GH/reviews-$n" 2>/dev/null || true ;;
    'api repos/ana/crew/pulls/'*'/files --paginate --jq .[].filename') cat "$CREW_GH/files-$n" ;;
    'api repos/ana/crew/pulls/'*' --jq "\(.draft) \(.created_at)"') echo "${CREW_DRAFT:-false} 2026-12-01T09:00:00Z" ;;
    'api repos/ana/crew/issues/'*'/events --paginate --jq '*) [ ! -e "$CREW_GH/no-events" ] || exit 1
        cat "$CREW_GH/events-$n" 2>/dev/null || true ;;
    'api repos/ana/crew/commits/'*'/pulls --jq '*) printf '{"number": 7, "body": "Agent: Codex (gpt-5)"}\n' ;;
    'api repos/ana/crew/pulls/7/commits --paginate --jq .[].sha') printf 'c1\nc2\n' ;;
    'api repos/ana/crew/commits/c1/check-runs --paginate --jq '*) printf 'Checks\nReview\n' ;;
    'api repos/ana/crew/commits/c2/check-runs --paginate --jq '*) printf 'Checks\n' ;;
    'api repos/ana/crew/pulls/'*' --jq .head.sha') printf 'a%.0s' {1..40}; echo ;;
    'api repos/ana/crew/pulls/'*' --jq .body // ""') printf 'Requested-by: ana\nAgent: Codex (gpt-5)\n' ;;
    'api -X GET repos/ana/crew/pulls -f state=open -f base=main '*) cat "$CREW_GH/open" ;;
    'api -X GET search/issues -f q=repo:ana/crew is:pr is:merged '*) cat "$CREW_GH/merged" 2>/dev/null || true ;;
    'api repos/ana/crew/issues/'*'/comments --paginate --jq '*'| .body') [ ! -s "$CREW_GH/comment-$n" ] \
        || python3 -c 'import json, sys; print(json.load(open(sys.argv[1]))["body"])' "$CREW_GH/comment-$n" ;;
    'api repos/ana/crew/issues/'*'/comments --paginate --jq '*) ;;
    'repo view --json nameWithOwner -q .nameWithOwner') echo ana/crew ;;
    'api -X POST repos/ana/crew/pulls --input - --jq .html_url') cat >"$CREW_GH/draft"; echo https://github.com/ana/crew/pull/9 ;;
    'api -X POST repos/ana/crew/issues/'*'/comments --input -') cat >"$CREW_GH/comment-$n" ;;
    'api -X POST repos/ana/crew/pulls/'*'/reviews -f event=APPROVE') touch "$CREW_GH/approved-$n" ;;
    'api -X POST repos/ana/crew/pulls/'*'/reviews -f event=APPROVE -f commit_id='*) echo "${a##*=}" >"$CREW_GH/approved-$n" ;;
    'api -X POST repos/ana/crew/pulls/'*'/reviews --input -') cat >"$CREW_GH/review-$n" ;;
    'api -X POST repos/ana/crew/issues/'*'/labels -f labels[]=needs-sync') touch "$CREW_GH/label-$n" ;;
    'api repos/ana/crew/issues/'*'/labels --jq .[].name') [ ! -f "$CREW_GH/label-$n" ] || echo needs-sync ;;
    'api -X DELETE repos/ana/crew/issues/'*'/labels/needs-sync') rm "$CREW_GH/label-$n" ;;
    *) echo "fake gh: unexpected: $*" >&2; exit 1 ;;
esac
SH
chmod +x "$WORK/crew-gh/bin/gh"
ci_step() {  # ci_step WORKFLOW STEP VAR=VALUE...: the shell of a step as written, with the fake service; the fetch of the pull request skipped
    local wf=$1 name=$2; shift 2
    python3 - "$wf" "$name" >"$WORK/step.sh" <<'PY'
import sys
lines = open(sys.argv[1], encoding='utf-8').read().split('\n')
at = next(n for n, l in enumerate(lines) if l.strip() in (f'- name: {sys.argv[2]}', f'name: {sys.argv[2]}'))
at = next(n for n in range(at, len(lines)) if lines[n].strip() == 'run: |')
cut = len(lines[at]) - len(lines[at].lstrip()) + 2
for line in lines[at + 1:]:
    if line.strip() and len(line) - len(line.lstrip()) < cut:
        break
    print(line[cut:])
PY
    sed -i 's|^\( *\)git fetch -q origin .*|\1:|' "$WORK/step.sh"
    env GITHUB_REPOSITORY=ana/crew CREW_GH="$WORK/crew-gh" PATH="$WORK/crew-gh/bin:$PATH" "$@" bash -e "$WORK/step.sh"
}
work() {  # work PERSON LINE: a branch of PERSON that changes LINE of app.txt and writes its HISTORY and log fragments
    (cd "$WORK/$1" && git checkout -qb "$1/notes" && sed -i "$2s/\$/ by $1/" app.txt \
        && echo "* Added: Notes of $1 (#1)." >"changes/2026-12-08-$1-notes.md" \
        && printf '### 2026-12-08: notes of %s\n\n- What %s wrote.\n' "$1" "$1" >"docs/log/2026-12-08-$1-notes.md" \
        && git add changes docs/log && git commit -qam "Add the notes of $1" && git push -q origin "$1/notes")
}
work ana 2 && work bia 18
# Bia's pull request asks for Ana, the leader: no approval yet, then hers.
approvals() { CREW_GH="$WORK/crew-gh" PATH="$WORK/crew-gh/bin:$PATH" python3 scripts/forge.py --repo ana/crew approvals "$1" | paste -sd, -; }
cd "$WORK/bia"
# S-014: in a team of two, a session goes to the file of its member.
echo "{\"session_id\": \"bia-1\", \"transcript_path\": \"$WORK/fx/claude.jsonl\"}" | COOP_KIT_MEMBER=bia python3 scripts/sessions.py record
[ "$(ls docs/dashboard/sessions/*.tsv)" = docs/dashboard/sessions/bia.tsv ] || fail 'the session of a member went to another file'
# B-028: a turn whose member is not found keeps the session where it was; a session found later leaves unknown.tsv.
echo "{\"session_id\": \"bia-1\", \"transcript_path\": \"$WORK/fx/claude.jsonl\"}" | COOP_KIT_MEMBER=zed python3 scripts/sessions.py record
[ "$(ls docs/dashboard/sessions/*.tsv)" = docs/dashboard/sessions/bia.tsv ] || fail 'a turn without its member counted the session twice'
echo "{\"session_id\": \"bia-2\", \"transcript_path\": \"$WORK/fx/claude.jsonl\"}" | COOP_KIT_MEMBER=zed python3 scripts/sessions.py record
echo "{\"session_id\": \"bia-2\", \"transcript_path\": \"$WORK/fx/claude.jsonl\"}" | COOP_KIT_MEMBER=bia python3 scripts/sessions.py record
grep -q bia-2 docs/dashboard/sessions/bia.tsv && ! grep -q bia-2 docs/dashboard/sessions/unknown.tsv || fail 'a session left in unknown.tsv'
rm docs/dashboard/sessions/unknown.tsv
rm docs/dashboard/sessions/bia.tsv
! python3 scripts/team.py agreement scope --author bia --approved "$(approvals 2)" || fail 'a change agreed by nobody'
echo '{"user": {"login": "ana"}, "state": "APPROVED"}' >"$WORK/crew-gh/reviews-2"
python3 scripts/team.py agreement scope --author bia --approved "$(approvals 2)" || fail 'the approval of the leader'
# The Agreement check classes a change by its diff and reads the approvals from the service.
git checkout -qb bia/rules && echo '- One more rule.' >>AGENTS.md && cp docs/decisions/D-001.md docs/decisions/D-900.md \
    && sed -i 's/| Current |/| Current (assumed, not contested) |/' docs/decisions/D-900.md && git add -A && git commit -qm rules
[ "$(python3 scripts/agreement.py classes --base origin/main | paste -sd, -)" = assumed,rules ] || fail 'the classes of a change'
# The security audit of S2: what a change could slip past the classes.
classed() {  # classed CLASS WHAT COMMAND: the commit COMMAND makes on a scratch branch is of CLASS
    git checkout -q -b scratch && sh -c "$3" && git add -A && git commit -qm scratch \
        && [ "$(python3 scripts/agreement.py classes --base HEAD~1)" = "$1" ] || fail "$2"
    git checkout -q bia/rules && git branch -qD scratch
}
classed decision 'the text of a decision rewritten in place' "sed -i 's/^\\*\\*Decision\\.\\*\\* /&Not: /' docs/decisions/D-001.md"
classed decision 'a decision page named outside D-nnn.md' "cp docs/decisions/D-001.md 'docs/decisions/D-123 .md'"
classed rules 'a plugin of OpenCode' 'echo x >>.opencode/plugins/project-kit.js'
classed rules 'a folder of rules in another case' 'mkdir -p .Claude/skills/x && echo x >.Claude/skills/x/SKILL.md'
classed rules 'what the review follows' 'echo x >>docs/review.md'
# S-064: taking an item without an owner is the claim; moving one that has an owner is the plan.
own() { echo "awk -F'\t' -v OFS='\t' '\$1 == \"F-001\" {\$8 = \"$1\"} 1' docs/inventory/main.tsv >x && mv x docs/inventory/main.tsv"; }
classed '' 'taking an item without an owner' "$(own bia)"
classed plan 'moving an item to another owner' "$(own bia) && git commit -qam claim && $(own ana)"
# B-041: a phase that starts or ends waits for nobody; a phase added is the plan.
classed '' 'the status of a phase' "sed -i 's/^P2\tin-progress/P2\tdone/' docs/dashboard/phases.tsv"
classed plan 'a phase added' "printf 'P9\tnot-started\t-\t-\t-\n' >>docs/dashboard/phases.tsv"
check() { CREW_GH="$WORK/crew-gh" PATH="$WORK/crew-gh/bin:$PATH" python3 scripts/agreement.py check --base origin/main --repo ana/crew "$@"; }
rm "$WORK/crew-gh/reviews-2"
# The check of pull request 2 ran on the day it was opened: its comment dates the classes (D-052).
python3 -c 'import json, sys; json.dump({"body": "<!-- missing: assumed,rules; approved: -; classes: assumed,rules; since: 2026-12-01 -->"}, open(sys.argv[1], "w"))' "$WORK/crew-gh/comment-2"
must_fail 'a change of the rules nobody agreed to' 'MISSING rules' check --author bia --pr 2
# S-059: past response_days, only the leader can agree to the rules: the owner is told it is late.
must_fail 'a silent leader' 'proposal is late' check --author bia --pr 2
# S3 audit: a draft asks nobody yet, so it is never late.
! CREW_DRAFT=true check --author bia --pr 2 2>&1 | grep -q 'proposal is late' || fail 'a draft counted as late'
python3 - <<'PY' || fail 'the way round a silent leader'
import datetime, sys
sys.path.insert(0, 'scripts')
import agreement as a, team as t
crew = {'leader': 'ana', 'member': [{'handle': h} for h in ('ana', 'bia', 'joao')]}
assert not t.holds(crew, 'leader or all', 'bia', ['joao'])           # before response_days, the leader
assert t.holds(crew, 'leader or all', 'bia', ['joao'], late=True)    # after it, the others but the leader
assert not t.holds(crew, 'leader or all', 'bia', [], late=True)
assert not t.holds(dict(crew, member=crew['member'][:2]), 'leader or all', 'bia', [], late=True)
assert a.working_days(datetime.date(2026, 12, 4), datetime.date(2026, 12, 8)) == 2
PY
echo '{"user": {"login": "ana"}, "state": "APPROVED"}' >"$WORK/crew-gh/reviews-2"
check --author bia --pr 2 >/dev/null || fail 'the approval of the leader for the rules'
must_fail 'an assumed decision no peer has seen' 'MISSING assumed' check --author ana --approved ''
# S-047: the comment of the check lists the classes and the assumed decision that approving confirms.
check --author bia --pr 2 --comment >/dev/null || fail 'the check with its comment'
# B-040: the step of agreement.yml as written, from the base branch, passes --comment to the script that lists it.
head=$(git rev-parse HEAD) && git checkout -q main && : >"$WORK/crew-gh/comment-2"
out=$(ci_step .github/workflows/agreement.yml 'Check the agreement of the team' BASE=main HEAD="$head" PR=2 AUTHOR=bia) \
    || fail 'the step of agreement.yml'
git checkout -q bia/rules && has "$out" 'ok  rules: the leader (ana)' && has "$(cat "$WORK/crew-gh/comment-2")" '| rules |'
has "$(cat "$WORK/crew-gh/comment-2")" '| rules |' && has "$(cat "$WORK/crew-gh/comment-2")" '- D-900:'
# S-045: after the merge, the open pull request that changes the same files is warned, the other is not.
pr() { printf '{"number": %s, "title": "Work %s", "url": "-", "author": "bia", "opened": "2026-12-01", "draft": false, "sha": "%s"}\n' "$1" "$1" "$(printf 'a%.0s' {1..40})"; }
{ pr 1; pr 2; } >"$WORK/crew-gh/open" && echo AGENTS.md >"$WORK/crew-gh/files-1" && echo docs/goals.md >"$WORK/crew-gh/files-2"
notice() { CREW_GH="$WORK/crew-gh" PATH="$WORK/crew-gh/bin:$PATH" python3 scripts/agreement.py "$@" --repo ana/crew; }
ci_step .github/workflows/propagation.yml 'Warn the open pull requests the change touches' \
    BEFORE="$(git rev-parse origin/main)" GITHUB_SHA="$(git rev-parse HEAD)" GITHUB_REF_NAME=main >/dev/null \
    || fail 'the notice after a merge, as propagation.yml runs it'
[ -f "$WORK/crew-gh/label-1" ] && [ ! -e "$WORK/crew-gh/label-2" ] || fail 'needs-sync on the wrong pull requests'
has "$(cat "$WORK/crew-gh/comment-1")" 'AGENTS.md'
notice synced --base HEAD --head origin/main --pr 1 && [ -f "$WORK/crew-gh/label-1" ] || fail 'needs-sync came off before the sync'
ci_step .github/workflows/propagation.yml 'Check that the branch brought the base in' BASE=main HEAD="$(git rev-parse HEAD)" PR=1 \
    && [ ! -e "$WORK/crew-gh/label-1" ] || fail 'needs-sync stayed after the sync, as propagation.yml runs it'
# S-044, S-046: what was agreed on a branch, and the proposal that waits, from the comment of its check.
python3 -c 'import json, sys; json.dump({"body": "<!-- missing: assumed,rules; approved: -; classes: assumed,rules; since: 2026-12-01 -->"}, open(sys.argv[1], "w"))' "$WORK/crew-gh/comment-2"
rm "$WORK/crew-gh/reviews-2" && ! check --author bia --pr 2 --comment >/dev/null || fail 'the comment of a waiting check'
has "$(cat "$WORK/crew-gh/comment-2")" '<!-- missing: assumed,rules; approved: -; classes: assumed,rules; since: 2026-12-01 -->'
python3 -c 'import sys; sys.path.insert(0, "scripts"); import agreement as a
assert [k for _, _, k, _ in a.agreed("origin/main", "HEAD")] == [["assumed", "rules"]]' || fail 'what was agreed on a branch'
lines() { COOP_KIT_MEMBER=$1 CREW_GH="$WORK/crew-gh" PATH="$WORK/crew-gh/bin:$PATH" python3 -c 'import datetime, sys
sys.path.insert(0, "scripts"); import status; print("\n".join(status.team_lines(datetime.date(2026, 12, 8))))'; }
has "$(lines bia)" 'Your proposal #2 waits for ana (assumed, rules), 5 working days; past response_days'
# B-036: the wait counts from when it last asked for review, not from an old draft.
echo 2026-12-07T10:00:00Z >"$WORK/crew-gh/events-2" && has "$(lines bia)" 'Your proposal #2 waits for ana (assumed, rules), 1 working days.'
rm "$WORK/crew-gh/events-2"
# S-051: Pi's extension and OpenCode's plugin give a member the whole state, the team's lines
# above included, as the hook of Claude Code does.
if command -v node >/dev/null; then
    STATE=$(COOP_KIT_MEMBER=bia CREW_GH="$WORK/crew-gh" PATH="$WORK/crew-gh/bin:$PATH" python3 scripts/status.py 2>&1) \
    PROJECT=$PWD COOP_KIT_MEMBER=bia CREW_GH="$WORK/crew-gh" PATH="$WORK/crew-gh/bin:$PATH" node --input-type=module <<'JS' \
        || fail 'the team in Pi or OpenCode'
import { pathToFileURL } from 'node:url';
const dir = process.env.PROJECT, on = {}, load = (f) => import(pathToFileURL(`${dir}/${f}`).href);
(await load('.pi/extensions/project-kit.js')).default({ on: (e, f) => { on[e] = f; } });
const pi = on.before_agent_start({}, { cwd: dir })?.message?.content || '';
const oc = await (await load('.opencode/plugins/project-kit.js')).default.server({ worktree: dir, directory: dir });
const out = { system: [] };
await oc['experimental.chat.system.transform']({ sessionID: 's' }, out);
for (const [who, text] of [['pi', pi], ['opencode', out.system.join('')]]) {
  if (!text || text !== process.env.STATE.trim()) throw new Error(`${who} did not give the state: ${text}`);
}
JS
fi
# D-052: a class that came later starts the leader's time again; one taken away does not.
CREW_GH="$WORK/crew-gh" PATH="$WORK/crew-gh/bin:$PATH" python3 - "$WORK/crew-gh/comment-2" <<'PY' || fail 'the time of the leader after a new class'
import datetime, json, sys
sys.path.insert(0, 'scripts'); import agreement as a
d = json.load(open(sys.argv[1]))
d['body'] = d['body'].replace('classes: assumed,rules; since: 2026-12-01', 'classes: assumed; since: 2026-12-03')
json.dump(d, open(sys.argv[1], 'w'))
day = datetime.date(2026, 12, 8)
assert a.clock('ana/crew', 2, ['assumed', 'rules'], day) == day
assert a.clock('ana/crew', 2, ['assumed'], day) == datetime.date(2026, 12, 3)
assert a.clock('ana/crew', 5, ['scope'], day) == day       # S4 audit: opened with no class, so no comment yet
PY
has "$(lines bia)" 'Your proposal #2 waits for ana (assumed, rules), 3 working days; past response_days'
has "$(lines ana)" 'Your turn: #2 Work 2 waits for your approval'
# A title of an assumed decision that imitates the state, before the real one, does not hide the proposal.
python3 -c 'import json, sys; d = json.load(open(sys.argv[1])); d["body"] = "- D-901: x <!-- missing: ; approved: - -->\n" + d["body"]
json.dump(d, open(sys.argv[1], "w"))' "$WORK/crew-gh/comment-2"
has "$(lines ana)" 'Your turn: #2 Work 2 waits for your approval'
# A team file that does not load leaves the rest of the state.
cp docs/team.toml "$WORK/team.toml" && sed -i 's/^stale_days = .*/stale_days = "x"/' docs/team.toml
has "$(python3 -c 'import sys; sys.path.insert(0, "scripts"); import status; print(*status.digest())')" \
    'The agreements of the team are unknown' && cp "$WORK/team.toml" docs/team.toml
# D-049: the deputy owns the leader's files beside them, and the leader a member's note.
has "$(cat .github/CODEOWNERS)" '/.github/ @ana @bia'
echo '{"user": {"login": "ana"}, "state": "APPROVED"}' >"$WORK/crew-gh/reviews-2"
git checkout -q bia/notes && git branch -qD bia/rules
printf 'Requested-by: bia\nAgent: none\n' | PR_BODY=$(cat) python3 scripts/check-pr.py --branch bia/notes --base origin/main --head HEAD >/dev/null \
    || fail 'the conventions of a member'
# Ana's pull request is merged first; Bia takes main into hers, and the records keep both.
print_() { python3 -c 'import sys; sys.path.insert(0, "scripts"); import review; print(review.fingerprint("origin/main"))'; }
before=$(print_)
(cd "$WORK/ana" && git checkout -q main && git merge -q --no-ff --no-edit ana/notes && git push -q origin main)
git fetch -q origin && git merge -q --no-edit origin/main || fail 'the records of two people conflict'
# Taking main changed the file both touched, not Bia's change: her review still stands.
[ "$(print_)" = "$before" ] || fail 'the review fingerprint moved with a merge of main'
# B-026: an added line moved elsewhere in its file is a change the review has not seen.
put() { git checkout -q -- app.txt && sed -i "$1a an added line" app.txt; }
put 5 && at5=$(print_) && put 25 && [ "$(print_)" != "$at5" ] || fail 'an added line moved in its file kept the review'
# Indentation is the program in Python and YAML: the same line indented is new to the review.
git checkout -q -- app.txt && sed -i '5a\    an added line' app.txt && [ "$(print_)" != "$at5" ] || fail 'an indented line kept the review'
git checkout -q -- app.txt
# S-024: the same line in another function, with the same context lines, is new to the review.
git checkout -qb bia/moved && for f in f g; do printf 'def %s():\n' $f; seq 1 8 | sed 's/^/    a = /'; echo; done >prog.py \
    && git add prog.py && git commit -qm 'Two functions' || fail 'the file of two functions'
sed -i '6a\    b = 1' prog.py && in_f=$(print_) && git checkout -q -- prog.py && sed -i '16a\    b = 1' prog.py \
    && [ "$(print_)" != "$in_f" ] || fail 'a line moved to another function kept the review'
# S-027: and so is the same line moved within one function, to a block with the same context.
{ echo 'def h():'; for i in 1 2; do seq 1 8 | sed 's/^/    a = /'; done; } >prog.py && sed -i '6a\    b = 1' prog.py \
    && in_1=$(print_) && { echo 'def h():'; for i in 1 2; do seq 1 8 | sed 's/^/    a = /'; done; } >prog.py \
    && sed -i '14a\    b = 1' prog.py && [ "$(print_)" != "$in_1" ] || fail 'a line moved within its function kept the review'
# The CI's fingerprint of the diff the model reads comes from the same code.
git diff origin/main >"$WORK/change.diff" && [[ "$(python3 -I scripts/review.py print "$WORK/change.diff")" =~ ^[0-9a-f]{40}$ ]] \
    || fail 'the fingerprint of a diff file'
git checkout -q -- prog.py && git checkout -q bia/notes && git branch -qD bia/moved
has "$(cat changes/*.md)" 'Notes of ana' && has "$(cat changes/*.md)" 'Notes of bia'
has "$(cat docs/log/*.md)" 'notes of ana' && has "$(cat docs/log/*.md)" 'notes of bia'
python3 scripts/team.py check >/dev/null && python3 scripts/check-docs.py >/dev/null && python3 scripts/fragments.py check >/dev/null \
    || fail 'the joined records'
# S-010: two decisions at once. Ana pushes D-004; Bia's next id sees it on the remote.
decide() {  # decide ID TEXT: the page of a decision, and the index
    printf '# %s: a test\n\n| Date | Status | Proposed by | Pull request |\n| --- | --- | --- | --- |\n| 2026-12-08 | Current | - | - |\n\n**Decision.** %s\n' \
        "$1" "$2" >"docs/decisions/$1.md" && git add "docs/decisions/$1.md" && python3 scripts/decisions.py index >/dev/null
}
(cd "$WORK/ana" && git checkout -qb ana/decide && decide D-004 'Ana decides' && git commit -qam 'Decide D-004' \
    && git push -q origin ana/decide)
[ "$(python3 scripts/ids.py next D --fetch)" = D-005 ] || fail 'the next id ignores a pushed branch'
# Bia took D-004 before Ana pushed: check names the clash, renumber moves her row and its citations.
decide D-004 'Bia decides' && sed -i 's/Notes of bia (#1)/Notes of bia, after D-004 (#1)/' changes/2026-12-08-bia-notes.md
must_fail 'an id taken on another branch' 'D-004 is also new on origin/ana/decide' python3 scripts/ids.py check
python3 scripts/ids.py renumber D-004 "$(python3 scripts/ids.py next D)" >/dev/null && python3 scripts/decisions.py index >/dev/null \
    || fail 'renumber'
[ -f docs/decisions/D-005.md ] && [ ! -e docs/decisions/D-004.md ] || fail 'renumber leaves the page of the decision'
has "$(cat docs/decisions.md)" '| D-005 | 2026-12-08 | Bia decides' && has "$(cat changes/2026-12-08-bia-notes.md)" 'after D-005'
python3 scripts/ids.py check >/dev/null || fail 'the clash after renumber'
git add -A && git commit -qm 'Decide D-005'
# B-029: a branch stacked on another shares its new ids; only its own count.
(cd "$WORK/ana" && git checkout -qb ana/more origin/ana/decide && decide D-006 'Ana decides more' \
    && git commit -qam 'Decide D-006' && python3 scripts/ids.py check >/dev/null) \
    || fail 'a branch stacked on another clashes with its ids'
# S-089 (AC-1): kit.py decide on two clones at once takes two ids, and both branches merge.
out_a=$(cd "$WORK/ana" && COOP_KIT_MEMBER=ana python3 scripts/kit.py decide 'Ana keeps the queue in memory' \
    --why 'A test of the team' --title 'the queue' && git add -A && git commit -qm 'Decide by kit.py' \
    && git push -q origin ana/more) || fail 'kit.py decide in a clone'
id_a=$(cut -f1 <<<"${out_a%%$'\n'*}")
out_b=$(COOP_KIT_MEMBER=bia python3 scripts/kit.py decide 'Bia keeps the cache on disk' --why 'A test' --assumed) \
    || fail 'kit.py decide in a second clone'
id_b=$(cut -f1 <<<"${out_b%%$'\n'*}")
[[ "$id_a" =~ ^D-[0-9]{3}$ && "$id_b" =~ ^D-[0-9]{3}$ && "$id_a" != "$id_b" ]] || fail "kit.py gave $id_a and $id_b"
has "$(cat "docs/decisions/$id_b.md")" '| Current (assumed, not contested) | bia | - |'
has "$(cat docs/decisions.md)" "| $id_b |"
git add -A && git commit -qm 'Decide by kit.py too' && git checkout -qb kit-merge \
    && git merge -q --no-edit origin/ana/more >/dev/null 2>&1 && python3 scripts/decisions.py index >/dev/null \
    && python3 scripts/check-docs.py >/dev/null && python3 scripts/ids.py check >/dev/null \
    || fail 'two decisions of kit.py did not merge'
has "$(cat docs/decisions.md)" "| $id_a |"
git reset -q --hard && git checkout -q - && git branch -qD kit-merge
# S-016: the claim of an item is its branch item/ID, pushed; git refuses whoever comes second.
crew() { (cd "$WORK/$1" && shift && CREW_GH="$WORK/crew-gh" PATH="$WORK/crew-gh/bin:$PATH" "$@"); }
claim() { crew "$1" env COOP_KIT_MEMBER="$1" python3 scripts/team.py claim "$2"; }
out=$(GIT_COMMITTER_DATE=2026-12-01T10:00:00 claim ana F-002) || fail 'a claim'
has "$out" 'F-002 is claimed for ana' && has "$out" 'Draft pull request: https://github.com/ana/crew/pull/9'
has "$(cat "$WORK/crew-gh/draft")" '"head": "item/f-002"' && has "$(cat "$WORK/crew-gh/draft")" '"draft": true'
[ "$(git -C "$WORK/ana" log -1 --format=%s)" = 'Claim F-002 for ana' ] && git -C "$WORK/crew.git" rev-parse -q --verify item/f-002 >/dev/null \
    && grep -q "^F-002	.*	P1	ana	" "$WORK/ana/docs/inventory/main.tsv" || fail 'the branch of a claim'
must_fail 'a second claim of one item' 'claimed by ana (item/f-002)' claim bia F-002
must_fail 'a claim before its dependency' 'depends on F-002' claim bia F-003
must_fail 'a claim of no member' 'cris is no member of docs/team.toml: run git pull' crew bia env COOP_KIT_MEMBER=cris python3 scripts/team.py claim F-003
sed -i 's/^P1\tnot-started/P1\tin-progress/; s/^P2\tin-progress/P2\tnot-started/' docs/dashboard/phases.tsv
must_fail 'a claim of a later phase' 'after the phase in progress, P1' claim bia f-006
git checkout -q -- docs/dashboard/phases.tsv
claim ana F-005 >/dev/null || fail 'a second item'
must_fail 'a claim above the limit' 'you hold 2 items (F-002, F-005)' claim ana F-006
printf '#!/bin/sh\n! grep -q refs/heads/item/f-006\n' >"$WORK/crew.git/hooks/pre-receive" && chmod +x "$WORK/crew.git/hooks/pre-receive"
must_fail 'a claim the remote refuses' 'git refused the claim' claim bia F-006
[ "$(git branch --show-current)" = bia/notes ] && ! git rev-parse -q --verify item/f-006 >/dev/null || fail 'a refused claim left its branch'
rm "$WORK/crew.git/hooks/pre-receive"
echo x >>app.txt && must_fail 'a claim over changes not committed' 'not committed' claim bia F-006 && git checkout -q -- app.txt
# S-065: away until a date is a signal branch; the state and the suggestion leave the person out.
crew bia env COOP_KIT_MEMBER=bia python3 scripts/team.py away --until 2099-01-31 >/dev/null || fail 'away'
git -C "$WORK/crew.git" rev-parse -q --verify away/bia/2099-01-31 >/dev/null || fail 'the branch of an absence'
# S-018, S-020: the queue, who is on what, who is away, a stalled claim, the overlaps, in Ana's state.
(cd "$WORK/ana" && sed -i '18s/$/ by ana too/' app.txt && git commit -qam 'Touch line 18' && git fetch -q origin)
has "$(crew ana python3 scripts/overlap.py)" 'this branch and origin/bia/notes: app.txt'
out=$(cd "$WORK/ana" && lines ana)
has "$out" 'Ready without an owner: F-006 (claim-work)' && has "$out" 'On what: ana F-002; ana F-005.'
has "$out" 'Away: bia until 2099-01-31' && has "$out" 'Claims with no commit for 2 working days: F-002 (ana, since 2026-12-01)'
has "$out" 'This branch and origin/bia/notes touch the same app.txt'
# B-040: the dashboard of a team: a card for each waiting proposal, and the risk once three wait past stale_days.
{ pr 2 | sed 's|"url": "-"|"url": "https://github.com/ana/crew/pull/2"|'; pr 3; pr 4
  printf '{"number": 9, "title": "F-005", "url": "https://github.com/ana/crew/pull/9", "author": "ana", "opened": "2026-12-08", "draft": true, "head": "item/f-005", "own": true}\n'
} >"$WORK/crew-gh/open" && for n in 3 4; do cp "$WORK/crew-gh/comment-2" "$WORK/crew-gh/comment-$n"; done
# S4 audit: the pace reads the merged pull requests in one search; an item's claim is its pull request's opening.
printf '{"number": 7, "title": "F-001: First", "created": "2026-12-02T09:00:00Z", "merged": "2026-12-04T09:00:00Z", "body": "Agent: Codex"}\n' >"$WORK/crew-gh/merged"
crew ana python3 scripts/dashboard.py --out "$WORK/crew.html" --date 2026-12-08 >"$WORK/crew-dash.log" 2>&1 \
    || { cat "$WORK/crew-dash.log"; fail 'the dashboard of a team'; }
has "$(cat "$WORK/crew.html")" 'Agreement · #2, for ana' && has "$(cat "$WORK/crew.html")" 'Agreement · #4, for ana'
has "$(cat "$WORK/crew.html")" '3 proposals waited for agreement longer than stale_days'
# S-061: the checks that failed in the merged pull request, once each, with its agent.
has "$(crew ana python3 scripts/forge.py failures abc123)" "$(printf '%s\t7\tCodex (gpt-5)\tChecks\n%s\t7\tCodex (gpt-5)\tReview' "$(date +%F)" "$(date +%F)")"
# B-048: the opening of a merged pull request is asked once and kept in the clone.
has "$(cat "$WORK/ana/.git/coop-kit/opened.json")" '"ana/crew#7": "2026-12-02"'
touch "$WORK/crew-gh/no-events" && crew ana python3 scripts/dashboard.py --out "$WORK/crew-2.html" --date 2026-12-08 2>&1 \
    | grep -q 'pace of the team is incomplete' && fail 'the pace asked again for a merged pull request'
rm "$WORK/crew-gh/no-events"
# S-066: Today in a team: one line per member, the Team sign, the team's sentence, and "Who is looking".
page=$(cat "$WORK/crew.html")
has "$page" '<h2 class="h2">Now in the team</h2>' && has "$page" '<article class="mate" data-who="bia">'
has "$page" 'Away until Jan 31 2099' && has "$page" '<b class="m">F-002</b>' && has "$page" '1 away</span>'
has "$page" 'The team closed' && has "$page" 'id="dk-who"' && has "$page" '<article class="turn" data-who="ana">'
! grep -q '<span class="k">Cost</span>' <<<"$page" || fail 'a team still has the Cost sign on Today'
# S-067: Distribution: the suggestion on top, the board by owner, a draft's page, the page to approve.
has "$page" '<a class="tab" href="#dk-board">Distribution</a>' && has "$page" "<h2 class=\"h2\">The agent's suggestion</h2>"
has "$page" '<div class="col" data-who="bia">' && has "$page" '<div class="col" data-who="-">'
has "$page" '<a href="https://github.com/ana/crew/pull/9">draft</a>' && has "$page" 'Open #2 to approve it'
has "$page" 'Claim item F-006 for me.'
# S-069: the pace of the team, the load of each member, the findings by agent, in Cost and trust.
has "$page" '<h2 class="h2">Pace of the team</h2>' && has "$page" '<h2 class="h2">Load per person</h2>'
has "$page" '<h2 class="h2">Findings per agent</h2>' && has "$page" '<tr><td>bia <span class="st t-warn">'
! grep -q 'the pace of the team is incomplete' "$WORK/crew-dash.log" || { cat "$WORK/crew-dash.log"; fail 'the pace asked the service wrongly'; }
crew ana python3 - <<'PY' || fail 'the figures of the pace of the team'
import datetime, runpy, sys, types
sys.path.insert(0, 'scripts')   # beside the script, as when it runs
dk = runpy.run_path('scripts/dashboard.py', run_name='kit')
t = dk['Page']('en')
c = types.SimpleNamespace(t=t, today=datetime.date(2026, 12, 8), waited=[{'days': 3}, {'days': 1}, {'days': 5}],
    changes=[{'kind': 'item', 'to': 'done', 'id': 'F-1', 'date': '2026-12-07'}],
    pace={'claimed': {'F-1': '2026-12-02'}, 'merged': [2, 4], 'agents': {'7': 'Codex'}},
    team={'members': [{'handle': 'ana', 'away': '', 'days': 5}], 'held': {}, 'open': []},
    reviews=[{'date': '2026-12-07', 'pr': '7', 'critical': '0', 'high': '1', 'medium': '0', 'low': '2'}])
page = dk['pace_block'](c)
assert '>3 working days<' in page and 'median of 1 item' in page, page    # claimed Wednesday, done Monday
assert 'median of 2 pull requests' in page and 'median of 3 pull requests' in page, page
assert '<tr><td>Codex</td><td class="n">1</td><td class="n">0</td><td class="n">1</td><td class="n">0</td><td class="n">2</td></tr>' in page, page
PY
# B-039: where the history stops, as in a shallow clone, the past waits end there instead of failing.
(mkdir "$WORK/one" && cd "$WORK/one" && git init -q && cp -R "$WORK/ana/scripts" "$WORK/ana/docs" . && git add -A \
    && git commit -qm 'Start (#3)' && python3 -c 'import sys; sys.path.insert(0, "scripts"); import agreement
assert agreement.waited("ana/crew", "2000-01-01") == []') || fail 'the past waits where the history stops'
# S3 audit: the suggestion skips a claimed item; a handover moves the claim; a merge ends it.
has "$(crew ana python3 scripts/team.py suggest --phase P2)" 'F-006' && ! crew ana python3 scripts/team.py suggest --phase P2 | grep -q F-005 \
    || fail 'the suggestion gave out a claimed item'
(cd "$WORK/ana" && git checkout -q item/f-002 && sed -i 's/^\(F-002\t.*\t\)ana\t/\1bia\t/' docs/inventory/main.tsv \
    && git commit -qam 'Hand F-002 over to bia' && git push -q origin item/f-002 && git fetch -q origin)
has "$(cd "$WORK/ana" && lines ana)" 'On what: bia F-002; ana F-005.'
(cd "$WORK/ana" && git checkout -q main && git pull -q origin main && git merge -q --no-ff --no-edit item/f-002 \
    && git push -q origin main && git fetch -q origin)
has "$(cd "$WORK/ana" && lines ana)" 'On what: ana F-005.'
crew bia env COOP_KIT_MEMBER=bia python3 scripts/team.py back >/dev/null \
    && ! git -C "$WORK/crew.git" rev-parse -q --verify away/bia/2099-01-31 >/dev/null || fail 'back'
# S-068: giving back and distributing are pull requests from main, made in a worktree of their own,
# so that the clone where the person works stays as it was; the records ask nothing of an owner moved.
must_fail 'a give-back of an item with no owner on main' 'F-005 has no owner on main' crew ana env COOP_KIT_MEMBER=ana python3 scripts/team.py give-back F-005
out=$(crew bia env COOP_KIT_MEMBER=bia python3 scripts/team.py give-back f-002) || fail 'a give-back'
has "$out" 'Pull request: https://github.com/ana/crew/pull/9' && has "$(cat "$WORK/crew-gh/draft")" '"draft": false'
has "$(cat "$WORK/crew-gh/draft")" '"head": "plan/give-back-f-002-'
gb=$(git -C "$WORK/crew.git" for-each-ref --format='%(refname:strip=2)' 'refs/heads/plan/give-back-f-002-*')
git -C "$WORK/crew.git" show "$gb:docs/inventory/main.tsv" | grep -q "^F-002	.*	P1	-	" || fail 'the branch of a give-back'
[ "$(git -C "$WORK/bia" branch --show-current)" = bia/notes ] && [ "$(git -C "$WORK/bia" worktree list | wc -l)" = 1 ] \
    && ! git -C "$WORK/bia" rev-parse -q --verify "$gb" >/dev/null || fail 'a give-back touched the clone'
(cd "$WORK/ana" && git fetch -q origin && git checkout -q -b gb "origin/$gb" \
    && python3 scripts/check-records.py --base origin/main >/dev/null) || fail 'the records of a give-back'
# The fragments are asked on GitLab and Gitea only (S-093).
(cd "$WORK/ana" && sed -i 's/^\(F-002\t.*\t\)P1\t-\t/\1P2\t-\t/' docs/inventory/main.tsv && sed -i '1a service = "gitlab"' docs/team.toml \
    && ! python3 scripts/check-records.py --base origin/main >/dev/null 2>&1 && git checkout -q -- . && git checkout -q main) \
    || fail 'a change of phase passed as an owner moved'
out=$(crew ana env COOP_KIT_MEMBER=ana python3 scripts/team.py suggest --propose) || fail 'a distribution proposed'
has "$out" 'Pull request: https://github.com/ana/crew/pull/9' && has "$(cat "$WORK/crew-gh/draft")" '"head": "plan/distribute-p2-'
git -C "$WORK/crew.git" for-each-ref --format='%(refname)' 'refs/heads/plan/distribute-p2-*' | grep -q . || fail 'the branch of a distribution'
# B-045: a second give-back of the same item is not refused by the branch of the first.
sleep 1 && crew bia env COOP_KIT_MEMBER=bia python3 scripts/team.py give-back F-002 >/dev/null || fail 'a second give-back'
# B-050: not while the pull request of the first one is open.
cp "$WORK/crew-gh/open" "$WORK/open.kept" && printf '{"number": 12, "title": "Give F-002 back", "url": "https://github.com/ana/crew/pull/12", "author": "bia", "opened": "2026-12-08", "draft": false, "head": "%s", "own": true}\n' "$gb" >>"$WORK/crew-gh/open"
must_fail 'a give-back already proposed' 'pull request #12 already proposes it' crew bia env COOP_KIT_MEMBER=bia python3 scripts/team.py give-back F-002
cp "$WORK/open.kept" "$WORK/crew-gh/open"
# The local dashboard: on 127.0.0.1, a token, its own Host and Origin, the action run as the person would.
must_fail 'the local dashboard in a CI' 'runs on the computer of a person' crew ana env CI=true COOP_KIT_MEMBER=ana python3 scripts/dashboard.py --serve
# The test itself may run in a CI, which --serve refuses: the server is started without its variable.
crew ana env -u CI COOP_KIT_MEMBER=ana python3 - "$WORK/crew-gh" <<'PY' || fail 'the local dashboard'
import json, re, signal, subprocess, sys, urllib.error, urllib.request
server = subprocess.Popen([sys.executable, 'scripts/dashboard.py', '--serve', '--port', '0'], stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, text=True, preexec_fn=lambda: signal.signal(signal.SIGINT, signal.SIG_DFL))
url = server.stdout.readline().strip().rpartition(' ')[2]
base, token = url.split('/?t=')
opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
def ask(path, data=None, method=None, **headers):
    try:
        with opener.open(urllib.request.Request(base + path, data, headers, method=method)) as r:
            return r.status, r.read().decode()
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()
def act(body, **headers):
    return ask('/action', json.dumps(body).encode(), **{'Content-Type': 'application/json', 'Origin': base,
                                                        'X-Coop-Token': token, **headers})
try:
    assert base.startswith('http://127.0.0.1:'), url
    assert ask('/')[0] == 403 and ask('/?t=wrong')[0] == 403
    assert ask('/?t=' + token, Host='evil.example')[0] == 403          # a name rebound to 127.0.0.1
    code, page = ask('/?t=' + token)
    assert code == 200 and 'data-act="claim" data-id="F-006"' in page and 'id="dk-local"' in page, page[-500:]
    assert act({'action': 'approve', 'id': '2'}, **{'X-Coop-Token': 'wrong'})[0] == 403
    assert act({'action': 'approve', 'id': '2'}, Origin='http://evil.example')[0] == 403
    assert ask('/action', b'{}', 'PUT', **{'X-Coop-Token': token, 'Origin': base})[0] == 403
    assert act({'action': 'approve', 'id': '2; touch x'})[0] == 400 and act({'action': 'push', 'id': '2'})[0] == 400
    code, said = act({'action': 'approve', 'id': '2'})
    assert code == 200 and '#2 approved' in said, said
    # B-046: the approval names the commit the page showed.
    code, said = act({'action': 'approve', 'id': '3@' + 'a' * 40})
    assert code == 200 and open(sys.argv[1] + '/approved-3').read().strip() == 'a' * 40, said
    assert act({'action': 'approve', 'id': '3@abc'})[0] == 400
    assert re.search(r'data-act="approve" data-id="\d+@a{40}"', page), 'the Approve button names no commit'
    code, said = act({'action': 'approve', 'id': '3@' + 'b' * 40})              # pushed to since the page was built
    assert code == 409 and 'new commits' in said, said
finally:
    server.send_signal(signal.SIGINT)
    rest = server.communicate(timeout=20)[0]
assert 'Stopped.' in rest, rest
PY
[ -f "$WORK/crew-gh/approved-2" ] || fail 'the approval did not reach the service'
# S-027: a review of another person's pull request only comments; an empty one is refused.
printf 'Two findings.\n\nReviewed-by-agent: Codex (gpt-5)\n' | crew ana python3 scripts/forge.py review 2 >/dev/null \
    && has "$(cat "$WORK/crew-gh/review-2")" '"event": "COMMENT"' && has "$(cat "$WORK/crew-gh/review-2")" 'Reviewed-by-agent: Codex' \
    || fail 'a peer review'
must_fail 'an empty peer review' 'the review is empty' crew ana python3 scripts/forge.py review 2 </dev/null
cd "$WORK"
echo 'ok'

step 'The records of an older kit are converted once'
# S-050: a project in the formats of the original kit, made from this template by taking the new parts out.
cp -R "$KIT/project-template" "$WORK/old" && cd "$WORK/old" && git init -q -b main \
    && ./init-project.sh --name Old --summary 'an older project' --owner Ana --leader ana --repo ana/old </dev/null >/dev/null \
    || fail 'the older project'
for f in docs/inventory/main.tsv; do cut -f1-7,10 "$f" >"$f.x" && mv "$f.x" "$f"; done
cut -f1-8,10- docs/backlog/deferred.tsv >x && mv x docs/backlog/deferred.tsv
printf 'date\tdecision\titems\tdays\ttokens\tby\twhat\n2026-11-01\t-\t6\t-\t-\tagent\tThe scope of the plan\n' >docs/dashboard/scope.tsv
printf 'date\tin_scope\n2026-11-01\t6\n' >docs/dashboard/history.tsv
printf 'session\tagent\n' >docs/dashboard/sessions.tsv && rm -f docs/dashboard/sessions/*.tsv
rm docs/decisions/D-001.md docs/decisions/D-002.md   # D-003 has its page already
sed -i '/^## Current/,$d' docs/decisions.md
printf '## Current\n\n| Id | Date | Decision | Status |\n| --- | --- | --- | --- |\n| D-002 | 2026-11-02 | Out-of-scope items keep their row | Current |\n| D-001 | 2026-11-01 | The target is a notes app | Current | \n\n## Replaced\n\n| Id | Date | Decision | Status |\n| --- | --- | --- | --- |\n' >>docs/decisions.md
sed -i 's/^## What changed direction/## Decisions, with their reasons and consequences\n\n### D-001 to D-002: the start (2026-11-01)\n\n**Decision.** The target is a notes app.\n\n**Why.** Ana asked for it.\n\n### What Ana confirmed (2026-11-02)\n\n- Both.\n\n&/' docs/project-log.md
git add -A && git commit -qm 'An older project'
git clone -q "$WORK/old" "$WORK/orig"      # for the migration below
echo '| D-009 | 2026-11-03 | A row cut short' >>docs/decisions.md
must_fail 'a decision row migrate cannot read' 'D-009 | 2026-11-03' python3 scripts/records.py migrate
git checkout -q -- docs/decisions.md
out=$(python3 scripts/records.py migrate)
has "$out" 'docs/decisions/: 2 pages'
head -n 3 docs/inventory/main.tsv | tail -n 1 | grep -q $'phase\towner\tdepends\tnote' || fail 'the inventory columns'
has "$(cat docs/decisions/D-001.md)" '# D-001: the start'
has "$(cat docs/decisions/D-001.md)" '**Why.** Ana asked for it.'
has "$(cat docs/decisions/D-002.md)" '**Decision.** Out-of-scope items keep their row'   # the row first,
has "$(cat docs/decisions/D-002.md)" '**Why.** Ana asked for it.'                       # then the range's section
[ -f docs/decisions/D-003.md ] && has "$(cat docs/decisions.md)" '| D-003 |' || fail 'migrate lost the page it found'
has "$(sed -n '/^## Decisions, with/,/^## What changed/p' docs/project-log.md)" '### What Ana confirmed'
! grep -q '^### D-001' docs/project-log.md || fail 'a section moved to its pages stayed in the log'
[ -f docs/dashboard/sessions/ana.tsv ] && [ ! -e docs/dashboard/sessions.tsv ] || fail 'the sessions file was not moved'
has "$(git show kit-data:history.tsv)" '2026-11-01'
# B-025: a copy of a record the CI keeps on kit-data, committed again, would hide it.
git show kit-data:history.tsv >docs/dashboard/history.tsv && git add docs/dashboard/history.tsv
must_fail 'a copy of a record kept on kit-data' 'the CI keeps it on kit-data' python3 scripts/check-records.py
git rm -q --cached docs/dashboard/history.tsv && rm docs/dashboard/history.tsv
[ ! -e docs/dashboard/history.tsv ] || fail 'the history stayed in docs/dashboard'
python3 scripts/decisions.py index --check >/dev/null && python3 scripts/check-backlog.py >/dev/null \
    && python3 scripts/dashboard.py --check >/dev/null 2>&1 || fail 'the converted records do not pass their checks'
has "$(python3 scripts/records.py migrate)" 'Nothing to convert'
cd "$WORK"
echo 'ok'

step 'A project of the original kit moves to the Co-op kit'
# S-078: the older project as the original Project Kit has it: its template, and none of the Co-op files.
cd "$WORK/orig" && git config user.email ana@example.com && git config user.name Ana
sed -i 's#^| Template | .* |$#| Template | <https://github.com/brahm/project-kit>, folder `project-template` |#; s/^| Kit version | [^|]* |/| Kit version | 1.23.1 |/' docs/kit.md
git rm -q docs/team.toml scripts/forge.py scripts/team.py && echo '# rules of the original' >>scripts/check-all.sh \
    && git commit -qam 'The original kit' || fail 'the project of the original kit'
must_fail 'the Co-op kit over the original' 'coop-kit migrate' "$KIT/install.sh" existing . --no-github --no-user
echo x >>README.md && must_fail 'a migration over changes not committed' 'not committed' "$KIT/install.sh" migrate . --no-user
git checkout -q -- README.md
out=$("$KIT/install.sh" migrate . --no-user --leader ana </dev/null 2>&1) || { echo "$out"; fail 'coop-kit migrate'; }
has "$out" 'On the branch kit/migrate.' && has "$out" 'finish the migration to the Co-op kit'
[ "$(git branch --show-current)" = kit/migrate ] && [ -f docs/team.toml ] && [ -f scripts/forge.py ] || fail 'the files of the Co-op kit'
has "$(cat docs/kit.md)" 'brahm/project-kit-co-op' && ! grep -q 'rules of the original' scripts/check-all.sh || fail 'the kit files were not replaced'
[ "$(grep -c 'Instructions for coding agents' AGENTS.md)" = 1 ] || fail 'two sets of rules in AGENTS.md'
[ "$(git rev-list --count HEAD)" -ge 2 ] || fail 'the history was lost'
python3 scripts/check-records.py --base main 2>&1 | grep -q 'goes back' && fail 'a migration taken for a version that goes back'
python3 scripts/team.py check >/dev/null && python3 scripts/status.py >/dev/null || fail 'the migrated project'
must_fail 'a second migration' 'no project of the original Project Kit' "$KIT/install.sh" migrate . --no-user
cd "$WORK"
echo 'ok'

step 'An update of the kit merges in three ways and keeps what the project fitted'
# S-087: a copy of the kit with its history, at the version of the project and at a newer one.
mkdir "$WORK/kit-copy" && cp -R "$KIT/project-template" "$WORK/kit-copy/project-template"
cd "$WORK/kit-copy" && git init -q && git add -A && git commit -qm 'The kit at the start of a version'
# One version spans the commits of a phase: the project is made from a later one, and names it.
sed -i 's/^FAST_SECONDS = 12$/FAST_SECONDS = 13/' project-template/scripts/status.py
git commit -qam 'Later in the same version' && made=$(git rev-parse HEAD)
cp -R project-template "$WORK/updated" && cd "$WORK/updated" && git init -q -b main
KIT_COMMIT=$made ./init-project.sh --name Acme --summary 'a tool' --owner Ana --leader ana --repo ana/acme --repo-lang English \
    --owner-lang English --dashboard-lang en --timezone UTC --license MIT </dev/null >/dev/null 2>&1 || fail 'the project to update'
git add -A && git commit -qm 'The project'
sed -i 's/^MAX_ITEMS = 8 /MAX_ITEMS = 6 /' scripts/status.py                   # fitted by the project
echo "step 'Tests'; true" >>scripts/project-checks.sh                         # the project's own
sed -i 's#^<!-- project end -->#Run the tests with make test.\n&#' AGENTS.md     # a rule of the project
git rm -q docs/specs/README.md                                                  # a page of the kit it did not want
git commit -qam 'Fitted'
cd "$WORK/kit-copy/project-template"
sed -i 's/^FAST_SECONDS = 13$/FAST_SECONDS = 15/' scripts/status.py && echo '# new in the kit' >>scripts/brain.py
echo '# new in the kit' >>scripts/project-checks.sh && echo '# new in the kit' >>docs/specs/README.md
echo '# a new script' >scripts/new-script.sh && sed -i 's/^| Kit version | [^|]* |/| Kit version | 9.9.0 |/' docs/kit.md
git add -A && git commit -qm 'A newer kit'
cd "$WORK/updated"
out=$(python3 scripts/update-kit.py "$WORK/kit-copy/project-template" --dry-run) || { echo "$out"; fail 'update-kit.py --dry-run'; }
has "$out" 'would change' && [ -z "$(git status --porcelain)" ] || fail 'a dry run changed files'
out=$(python3 scripts/update-kit.py "$WORK/kit-copy/project-template") || { echo "$out"; fail 'update-kit.py'; }
grep -q '^MAX_ITEMS = 6 ' scripts/status.py && grep -q '^FAST_SECONDS = 15$' scripts/status.py || fail 'the merge of a fitted file'
has "$(tail -n 1 scripts/brain.py)" '# new in the kit'
[ -f scripts/new-script.sh ] && has "$(cat docs/kit.md)" '| Kit version | 9.9.0 |' || fail 'the new files of the kit'
! grep -q 'new in the kit' scripts/project-checks.sh && has "$(cat scripts/project-checks.sh)" "step 'Tests'" \
    || fail 'the checks of the project were replaced'
has "$(cat AGENTS.md)" 'Run the tests with make test.'
[ ! -e docs/specs/README.md ] && has "$out" 'docs/specs/README.md' || fail 'a page the project deleted came back'
grep -q '^scripts/brain.py	' docs/kit-files.tsv || fail 'docs/kit-files.tsv after the update'
has "$(cat .github/CODEOWNERS)" '/docs/team.toml @ana'
grep -q "^commit = \"$(git -C "$WORK/kit-copy" rev-parse HEAD)\"$" docs/kit.toml || fail 'the commit of the kit after the update'
# The same lines changed on both sides: the conflict is marked, and check-docs.py fails until it is solved.
git checkout -q . && git clean -qfd
sed -i 's/^FAST_SECONDS = 13$/FAST_SECONDS = 10/' scripts/status.py && git commit -qam 'Fitted again'
must_fail 'a conflict of an update' 'scripts/status.py' python3 scripts/update-kit.py "$WORK/kit-copy/project-template"
must_fail 'a conflict left in a file' 'a conflict of a merge is not resolved' python3 scripts/check-docs.py
git checkout -q . && git clean -qfd
# S-038: a value with a line break would turn the rest of a script's header comment into code.
sed -i 's/^name = .*/name = "Acme\\nprint(1)"/' docs/kit.toml
must_fail 'a value with a line break' 'name has a line break' python3 scripts/update-kit.py "$WORK/kit-copy/project-template"
git checkout -q docs/kit.toml
sed -i 's/^commit = .*/commit = "--output=x"/' docs/kit.toml
must_fail 'a commit that is not one' 'not the id of a commit' python3 scripts/update-kit.py "$WORK/kit-copy/project-template"
git checkout -q docs/kit.toml
# A project made before 1.1.0 has no docs/kit.toml: --values reads the values back from its files.
cp docs/kit.toml "$WORK/kit.toml" && git rm -q docs/kit.toml
python3 scripts/update-kit.py "$WORK/kit-copy/project-template" --values >/dev/null || fail 'update-kit.py --values'
grep -v '^commit = \|^# The commit of the kit' "$WORK/kit.toml" | diff - docs/kit.toml >/dev/null \
    || fail 'the values read back differ from the ones given'
must_fail 'values written twice' 'exists already' python3 scripts/update-kit.py "$WORK/kit-copy/project-template" --values
cd "$WORK"
echo 'ok'

printf '\nThe kit works.\n'
