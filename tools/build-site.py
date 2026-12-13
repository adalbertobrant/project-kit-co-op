#!/usr/bin/env python3
"""Builds the kit's landing page (site/) into a folder for GitHub Pages.

The page's text lives in site/index.html (Brazilian Portuguese, at the
site's root) and site/en/index.html (English, under en/). What changes with
the kit is read from the repository at build time, so the page follows
every change to main:

- the version, from HISTORY.md;
- the skills, from project-template/.claude/skills/, grouped by the table
  of README.md ("The N skills, and when they run");
- the credits, from the Credits section of README.md;
- the hero illustration, from assets/project-kit-logo.svg;
- the manual (site/manual/, site/en/manual/), from INSTALACAO.md and
  INSTALL.md, so the page never differs from the file.

The guides (site/guias/index.html and site/en/guides/index.html) and the
manual of a team (site/manual/time/index.html and
site/en/manual/team/index.html) are built the same way, with the version.

Usage: tools/build-site.py [--out _site]

It stops with a message, and builds nothing, when the repository and the
page disagree: a skill missing from the README table, a placeholder left
in the page, a credit it cannot read.
"""
import argparse
import html
import os
import pathlib
import re
import shutil
import subprocess
import sys

KIT = pathlib.Path(__file__).resolve().parent.parent
SITE = KIT / 'site'
REPO_URL = 'https://github.com/brahm/project-kit-co-op'
SITE_URL = 'https://brahm.github.io/project-kit-co-op/'

# The README's skill groups, in Portuguese for the page. A group the README
# adds later keeps its English name until it gets a line here.
GROUPS_PT = {
    'Plan': 'Planejar',
    'Build': 'Construir',
    'Review and audit': 'Revisar e auditar',
    'Record': 'Registrar',
    'Close and evolve': 'Fechar e evoluir',
}

# What each source gave the kit, in Portuguese, by its address. A source the
# README adds later shows the README's English text until it gets a line here.
CREDITS_PT = {
    'https://github.com/DietrichGebert/ponytail':
        'O jeito de escrever código, <code>ponytail-audit</code>, <code>ponytail-debt</code>, o checklist da revisão e as métricas de sessão do painel.',
    'https://github.com/alibaba/open-code-review':
        'A skill <code>open-code-review</code>: regras por arquivo, métricas e a CLI <code>ocr</code>, quando ela está instalada.',
    'https://github.com/cloudflare/security-audit-skill':
        '<code>security-audit</code> e <code>security-review</code>: o método de toda revisão e auditoria de segurança.',
    'https://github.com/mattpocock/skills':
        'As skills que viraram <code>interview-owner</code>, <code>build-prototype</code>, <code>diagnose-bug</code> e <code>write-setup-wizard</code>.',
    'https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing':
        'Os sinais de texto de IA que o <code>check-prose.py</code> reprova e a <code>fix-prose</code> reescreve, tirados do Project Kit original 2.0.10, com <em>The Elements of Style</em>, de William Strunk (1918, domínio público), e os princípios do ASD-STE100 para a linguagem simples. Da 0.1.0 à 1.0.0, o kit usou para isso o <a href="https://github.com/blader/humanizer">humanizer</a>, de Siqi Chen (MIT).',
    'https://developers.googleblog.com/agent-distraction/':
        'As regras contra TODOs esquecidos e trabalho fora da tarefa.',
    'https://github.com/anthropics/claude-code-action':
        'A revisão automática de cada pull request no CI.',
    'https://github.com/Graphify-Labs/graphify':
        'O grafo do código, opcional: o <code>scripts/code-graph.sh</code> roda uma versão fixa dele pelo <code>uvx</code>, só a partir do código, sem modelo. Nada dele é copiado para o kit.',
}
LICENCE_PT = {'Article': 'artigo'}
BRICKS = ['brick-blue', 'brick-green', 'brick-cream']

# The pages: which page, its language, template, where it is written, the
# path back to the site's root, and the other language's page as seen from
# this one. The two languages of each page must have the same shape.
PAGES = [
    ('home', 'pt', 'index.html', 'index.html', '', 'en/'),
    ('home', 'en', 'en/index.html', 'en/index.html', '../', '../'),
    ('guides', 'pt', 'guias/index.html', 'guias/index.html', '../', '../en/guides/'),
    ('guides', 'en', 'en/guides/index.html', 'en/guides/index.html', '../../', '../../guias/'),
    ('manual', 'pt', 'manual/index.html', 'manual/index.html', '../', '../en/manual/'),
    ('manual', 'en', 'en/manual/index.html', 'en/manual/index.html', '../../', '../../manual/'),
    ('team', 'pt', 'manual/time/index.html', 'manual/time/index.html', '../../', '../../en/manual/team/'),
    ('team', 'en', 'en/manual/team/index.html', 'en/manual/team/index.html', '../../../', '../../../manual/time/'),
]
MANUALS = {'pt': 'INSTALACAO.md', 'en': 'INSTALL.md'}
TEXT = {
    'pt': {
        'creator': ('criador do kit',
                    'Idealizou o kit e escreveu o conjunto de regras em que ele se apoia, '
                    'vindo das boas práticas de uma carreira em desenvolvimento de software.'),
        'other_name': 'English version', 'other_code': 'en', 'other_hreflang': 'en',
        'to_dark': 'Usar o tema escuro', 'to_light': 'Usar o tema claro', 'copy': 'Copiar',
    },
    'en': {
        'creator': ('creator of the kit',
                    'Conceived the kit and wrote its core set of rules, drawn from the '
                    'practices of a career in software development.'),
        'other_name': 'Versão em português', 'other_code': 'pt', 'other_hreflang': 'pt-BR',
        'to_dark': 'Use the dark theme', 'to_light': 'Use the light theme', 'copy': 'Copy',
    },
}


class SiteError(Exception):
    pass


def esc(text):
    return html.escape(text, quote=True)


def inline_md(text, files=None):
    """The little Markdown a README cell or a manual holds: code, links and
    bold, the rest escaped. With FILES, a link to a file of the repository
    (README.md#x, OTHER-MODELS.md) goes to it on GitHub."""
    out, pos = [], 0
    for m in re.finditer(r'`([^`]+)`|\[([^\]]+)\]\(([^)\s]+)\)|\*\*(.+?)\*\*', text):
        out.append(esc(text[pos:m.start()]))
        if m.group(1) is not None:
            out.append(f'<code>{esc(m.group(1))}</code>')
        elif m.group(4) is not None:
            out.append(f'<strong>{inline_md(m.group(4), files)}</strong>')
        else:
            url = m.group(3)
            if files and re.match(r'[\w./-]+(#[\w-]*)?$', url):
                url = f'{files}/{url}'
            if re.match(r'(https?://|#|[\w./-]+$)', url):
                out.append(f'<a href="{esc(url)}">{inline_md(m.group(2), files)}</a>')
            else:
                out.append(inline_md(m.group(2), files))
        pos = m.end()
    out.append(esc(text[pos:]))
    return ''.join(out)


def slug(heading):
    """The anchor GitHub gives a heading, so the manual's own links work."""
    return re.sub(r'[^\w\- ]', '', heading.lower()).replace(' ', '-')


def md_blocks(lines, files, copy, ids):
    """Markdown blocks to HTML: fenced code (with a copy button), tables,
    lists whose items hold blocks, and paragraphs. IDS numbers the code
    boxes across the page."""
    out, i = [], 0
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
        elif line.startswith('```'):
            end = next((j for j in range(i + 1, len(lines)) if lines[j].startswith('```')), None)
            if end is None:
                raise SiteError(f'a code block of the manual is not closed: {line}')
            ids.append(len(ids) + 1)
            code = esc('\n'.join(lines[i + 1:end]))
            out.append(f'<div class="codebox"><pre id="m-{ids[-1]}">{code}</pre><button class="copy" '
                       f'type="button" aria-live="polite" data-copy="m-{ids[-1]}">{copy}</button></div>')
            i = end + 1
        elif line.startswith('|'):
            rows = []
            while i < len(lines) and lines[i].startswith('|'):
                if not re.match(r'\|[\s:|-]+\|$', lines[i]):
                    rows.append([c.strip() for c in lines[i].strip().strip('|').split(' | ')])
                i += 1
            head = ''.join(f'<th>{inline_md(c, files)}</th>' for c in rows[0])
            body = ''.join('<tr>' + ''.join(f'<td>{inline_md(c, files)}</td>' for c in r) + '</tr>'
                           for r in rows[1:])
            out.append(f'<div class="table-wrap"><table class="says"><thead><tr>{head}</tr></thead><tbody>{body}</tbody></table></div>')
        elif re.match(r'(- |\d+\. )', line):
            tag = 'ul' if line.startswith('- ') else 'ol'
            items = []
            while i < len(lines) and (re.match(r'(- |\d+\. | )', lines[i])
                                      or (not lines[i].strip() and i + 1 < len(lines)
                                          and re.match(r'(- |\d+\. | )', lines[i + 1]))):
                mark = re.match(r'(- |\d+\. )', lines[i])
                if mark:
                    width = len(mark.group(1))
                    items.append([lines[i][width:]])
                else:
                    # A continuation is indented to the item's text: 2 after "- ", 3 after "1. ".
                    items[-1].append(lines[i][width:] if lines[i][:width].isspace() else lines[i].lstrip())
                i += 1
            lis = ''.join(f'<li>{md_blocks(item, files, copy, ids)}</li>' for item in items)
            out.append(f'<{tag}>{lis}</{tag}>')
        else:
            para = []
            while i < len(lines) and lines[i].strip() and not re.match(r'(```|\||- |\d+\. )', lines[i]):
                para.append(lines[i].strip())
                i += 1
            out.append(f'<p>{inline_md(" ".join(para), files)}</p>')
    return ''.join(out)


def render_manual(lang):
    """The manual of LANG as sections of the page, one per "## " heading,
    after its introduction and a list of them; the title and the line that
    points to the other language are the page's."""
    text = (KIT / MANUALS[lang]).read_text(encoding='utf-8')
    parts = re.split(r'^## (.+)$', text, flags=re.M)
    intro = [l for l in parts[0].splitlines() if not l.startswith('# ') and not l.startswith('(')]
    files, copy, ids = f'{REPO_URL}/blob/main', TEXT[lang]['copy'], []
    toc = ''.join(f'<li><a href="#{esc(slug(title))}">{inline_md(title)}</a></li>' for title in parts[1::2])
    html_ = [f'<section class="guide" id="intro"><div class="wrap"><div class="manual reveal">'
             f'{md_blocks(intro, files, copy, ids)}<ol class="manual__toc">{toc}</ol></div></div></section>']
    for title, body in zip(parts[1::2], parts[2::2]):
        html_.append(f'<section class="guide" id="{esc(slug(title))}"><div class="wrap">'
                     f'<div class="guide__head reveal"><h2>{inline_md(title, files)}</h2></div>'
                     f'<div class="manual reveal">{md_blocks(body.splitlines(), files, copy, ids)}</div>'
                     f'</div></section>')
    return '\n'.join(html_)


def read_history():
    text = (KIT / 'HISTORY.md').read_text(encoding='utf-8')
    heads = re.findall(r'^## Changes in (\S+) \((\d{4}-\d{2}-\d{2})\)$', text, re.M)
    if not heads:
        raise SiteError('HISTORY.md has no "## Changes in X.Y.Z (YYYY-MM-DD)" heading')
    return {'version': heads[0][0]}


def table_rows(lines):
    rows = []
    for line in lines:
        if not line.startswith('|'):
            break
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        if all(re.fullmatch(r':?-+:?', c) for c in cells):
            continue
        rows.append(cells)
    return rows


def section(readme, heading_re):
    m = re.search(heading_re, readme, re.M)
    if not m:
        raise SiteError(f'README.md has no heading matching {heading_re!r}')
    rest = readme[m.end():]
    end = re.search(r'^## ', rest, re.M)
    return rest[:end.start()] if end else rest


def read_skills(readme):
    folder = KIT / 'project-template/.claude/skills'
    present = sorted(p.name for p in folder.iterdir() if (p / 'SKILL.md').is_file())
    body = section(readme, r'^## The \S+ skills, and when they run$')
    lines = body.splitlines()
    start = next((i for i, l in enumerate(lines) if l.startswith('|')), None)
    if start is None:
        raise SiteError('README.md: the section of the skills has no table')
    rows = table_rows(lines[start:])
    header, groups, seen = rows[0], {}, []
    for h in header:
        groups[h] = []
    for row in rows[1:]:
        for h, cell in zip(header, row):
            m = re.match(r'`([a-z0-9-]+)`(.*)', cell)
            if m:
                groups[h].append((m.group(1), 'asks' in m.group(2)))
                seen.append(m.group(1))
    missing = [s for s in present if s not in seen]
    extra = [s for s in seen if s not in present]
    if missing or extra:
        raise SiteError('the skills table of README.md and project-template/.claude/skills/ differ: '
                        f'missing from the table {missing}, not a skill folder {extra}')
    return present, groups


def render_skills(groups, lang):
    out = []
    for i, (name, skills) in enumerate(groups.items()):
        if not skills:
            continue
        items = ''.join(
            f'<li><a href="{REPO_URL}/blob/main/project-template/.claude/skills/{esc(s)}/SKILL.md">'
            f'{esc(s)}{" *" if asks else ""}</a></li>'
            for s, asks in skills)
        label = GROUPS_PT.get(name, name) if lang == 'pt' else name
        out.append(f'      <div class="skills__group reveal" style="--i:{i}"><h3>{esc(label)}</h3><ul>{items}</ul></div>')
    return '\n'.join(out)


def read_credits(readme):
    body = section(readme, r'^## Credits$')
    creator = re.search(r'conceived by \[([^\]]+)\]\(([^)]+)\)', body)
    if not creator:
        raise SiteError('README.md: the Credits section does not name who conceived the kit')
    lines = body.splitlines()
    start = next((i for i, l in enumerate(lines) if l.startswith('| Source')), None)
    if start is None:
        raise SiteError('README.md: the Credits section has no "| Source |" table')
    sources = []
    for cells in table_rows(lines[start:])[1:]:
        if len(cells) < 3:
            raise SiteError(f'README.md: a credits row has {len(cells)} cells: {cells}')
        m = re.match(r'\[([^\]]+)\]\(([^)]+)\)\s*(?:by\s+|,\s*)(.+)$', cells[0])
        if not m:
            raise SiteError(f'README.md: cannot read the credits source {cells[0]!r}')
        name, url, author = m.group(1).strip('"'), m.group(2), m.group(3).strip()
        if not url.startswith('https://'):
            raise SiteError(f'README.md: the credits source {name!r} has no https address')
        sources.append({'name': name, 'url': url, 'author': author,
                        'licence': cells[1], 'what': cells[2]})
    return {'name': creator.group(1), 'url': creator.group(2)}, sources


def render_creator(creator, lang, root):
    handle = creator['url'].rstrip('/').rsplit('/', 1)[-1]
    role, about = TEXT[lang]['creator']
    return (
        '    <div class="card card--dark creator reveal">\n'
        f'      <img src="{root}img/brick-blue.webp" alt="" width="92" height="60" loading="lazy">\n'
        f'      <div><h3><a href="{esc(creator["url"])}" style="color:inherit">{esc(creator["name"])}</a></h3>'
        f'<p class="who">@{esc(handle)} · {role}</p><p>{about}</p></div>\n'
        '    </div>')


def render_credits(sources, lang, root):
    out = []
    for i, s in enumerate(sources):
        what = CREDITS_PT.get(s['url']) if lang == 'pt' else None
        if what:
            what_html = what
        elif lang == 'pt':
            what_html = f'<span lang="en">{inline_md(s["what"])}</span>'
        else:
            what_html = inline_md(s['what'])
        licence = LICENCE_PT.get(s['licence'], s['licence']) if lang == 'pt' else s['licence'].lower()
        out.append(
            f'      <li class="card reveal" style="--i:{i % 2}">'
            f'<img src="{root}img/{BRICKS[i % len(BRICKS)]}.webp" alt="" width="52" height="34" loading="lazy">'
            f'<div><h3>{esc(s["author"])}</h3>'
            f'<span class="meta"><a href="{esc(s["url"])}">{esc(s["name"])}</a> · {esc(licence)}</span>'
            f'<p>{what_html}</p></div></li>')
    return '\n'.join(out)


def head_script(lang, other):
    """Runs before the first paint: the theme the visitor chose, and the page
    in their language. A choice made on the page (?lang= or the stored one)
    wins over the browser's language; any Portuguese gets the Portuguese page."""
    return (
        '<script>(function () {\n'
        '  var d = document.documentElement, s = null, q;\n'
        '  d.classList.replace("no-js", "js");\n'
        '  try { s = localStorage; } catch (e) {}\n'
        '  var theme = s && s.getItem("pk-theme");\n'
        '  if (theme === "dark" || theme === "light") d.setAttribute("data-theme", theme);\n'
        '  q = /[?&]lang=(pt|en)\\b/.exec(location.search);\n'
        '  if (q) { try { s && s.setItem("pk-lang", q[1]); } catch (e) {} return; }\n'
        '  var lang = s && s.getItem("pk-lang");\n'
        '  if (lang !== "pt" && lang !== "en") {\n'
        '    var first = (navigator.languages && navigator.languages[0]) || navigator.language || "";\n'
        '    lang = /^pt(-|$)/i.test(first) ? "pt" : "en";\n'
        '  }\n'
        f'  if (lang !== "{lang}") location.replace("{other}" + location.hash);\n'
        '})();</script>')


def nav_tools(lang):
    x = TEXT[lang]
    return (
        '    <div class="nav__tools">\n'
        f'      <button class="theme-toggle" type="button" data-label-dark="{x["to_dark"]}" '
        f'data-label-light="{x["to_light"]}" aria-label="{x["to_dark"]}" title="{x["to_dark"]}">\n'
        '        <svg class="i-moon" viewBox="0 0 24 24" aria-hidden="true"><path d="M20 14.5A8.5 8.5 0 0 1 9.5 4a8.5 8.5 0 1 0 10.5 10.5Z"/></svg>\n'
        '        <svg class="i-sun" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="4.2"/>'
        '<path d="M12 2v2.5M12 19.5V22M2 12h2.5M19.5 12H22M4.9 4.9l1.8 1.8M17.3 17.3l1.8 1.8M4.9 19.1l1.8-1.8M17.3 6.7l1.8-1.8"/></svg>\n'
        '      </button>\n'
        '    </div>')


def lang_link(lang, other):
    x = TEXT[lang]
    return (f'<a class="footer__lang" href="{other}?lang={x["other_code"]}" hreflang="{x["other_hreflang"]}" '
            f'lang="{x["other_hreflang"]}" data-lang="{x["other_code"]}">{x["other_name"]}</a>')


def hero_svg():
    """The logo, with each brick in its own group so that they can move."""
    svg = (KIT / 'assets/project-kit-logo.svg').read_text(encoding='utf-8')
    svg = re.sub(r'<\?xml[^>]*\?>\s*', '', svg)
    svg = re.sub(r'\s(width|height)="[^"]*"', '', svg, count=2)
    svg = svg.replace(' role="img" aria-labelledby="pk3-name pk3-desc"', ' focusable="false"', 1)
    tilt = '<g transform="matrix(1 .085 0 1 0 0)">'
    blue = '<path d="M10 24l24 -18h180v48'
    if svg.count(tilt) == 1 and svg.count(blue) == 1 and svg.rstrip().endswith('</g></svg>'):
        svg = svg.replace(tilt, tilt + '\n<g class="brick brick-kit">', 1)
        svg = svg.replace(blue, '</g>\n<g class="brick brick-project">\n' + blue, 1)
        svg = svg.rstrip()[:-len('</g></svg>')] + '</g>\n</g></svg>'
    else:
        print('build-site: the logo changed shape; the hero shows it without the bricks moving',
              file=sys.stderr)
    return svg


def commit():
    sha = os.environ.get('GITHUB_SHA')
    if not sha:
        try:
            sha = subprocess.run(['git', '-C', str(KIT), 'rev-parse', 'HEAD'], capture_output=True,
                                 text=True, check=True).stdout.strip()
        except (OSError, subprocess.CalledProcessError):
            sha = 'main'
    return sha


def render_page(lang, template, root, other, common):
    values = dict(common)
    values.update({
        'skill_groups': render_skills(common['groups'], lang),
        'creator': render_creator(common['creator_data'], lang, root),
        'credits': render_credits(common['sources'], lang, root),
        'head_script': head_script(lang, other),
        'nav_tools': nav_tools(lang),
        'lang_link': lang_link(lang, other),
    })
    page = (SITE / template).read_text(encoding='utf-8')
    if '{{manual}}' in page:
        values['manual'] = render_manual(lang)
    page = re.sub(r'\{\{(\w+)\}\}', lambda m: str(values.get(m.group(1), m.group(0))), page)
    left = sorted(set(re.findall(r'\{\{\w+\}\}', page)))
    if left:
        raise SiteError(f'site/{template} has placeholders the build does not know: {left}')
    return page


def build(out):
    readme = (KIT / 'README.md').read_text(encoding='utf-8')
    hist = read_history()
    skills, groups = read_skills(readme)
    creator, sources = read_credits(readme)
    sha = commit()
    common = {
        'version': esc(hist['version']),
        'skill_count': str(len(skills)),
        'groups': groups, 'creator_data': creator, 'sources': sources,
        'hero_svg': hero_svg(),
        'repo_url': REPO_URL,
        'site_url': SITE_URL,
        'commit': esc(sha),
        'commit_short': esc(sha[:7]),
    }
    pages = {target: render_page(lang, template, root, other, common)
             for _, lang, template, target, root, other in PAGES}
    groups = {}
    for page, _, _, target, _, _ in PAGES:
        groups.setdefault(page, []).append(target)
    for targets in groups.values():
        shape = {target: (pages[target].count('<section'), len(re.findall(r'\sid="', pages[target])),
                          len(re.findall(r'class="[^"]*\breveal\b', pages[target])),
                          pages[target].count('data-copy='), pages[target].count('class="shot"'),
                          pages[target].count('data-replay'))
                 for target in targets}
        if len(set(shape.values())) != 1:
            raise SiteError('the languages of a page differ in shape (sections, ids, revealed blocks, '
                            'copy buttons, illustrations, animations): '
                            + '; '.join(f'{k} {v}' for k, v in shape.items()))

    if out in (KIT, SITE) or out in KIT.parents or out.is_relative_to(SITE):
        raise SiteError(f'refusing to write the page into {out}')
    if out.exists():
        if any(out.iterdir()) and not (out / '.nojekyll').exists():
            raise SiteError(f'{out} is not empty and is not an earlier build; choose another --out')
        shutil.rmtree(out)
    shutil.copytree(SITE, out, ignore=shutil.ignore_patterns('README.md', 'index.html'))
    for target, page in pages.items():
        (out / target).parent.mkdir(parents=True, exist_ok=True)
        (out / target).write_text(page, encoding='utf-8')
    (out / '.nojekyll').write_text('', encoding='utf-8')
    print(f'Built {out}: version {hist["version"]}, {len(skills)} skills, '
          f'{len(sources)} credits, {len(pages)} pages, commit {sha[:7]}')


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--out', default=str(KIT / '_site'), help='folder to write (default: _site)')
    args = parser.parse_args()
    try:
        build(pathlib.Path(args.out).resolve())
    except SiteError as err:
        sys.exit(f'build-site: {err}')


if __name__ == '__main__':
    main()
