# Progress dashboard

One page that tells the owner of {{PROJECT_NAME}} where the project
stands and what to do about it. It has three views, four in a team.
Today shows how the project is, what the agent is doing now, what waits
for the owner, and the work done and to come. Distribution, in a team,
shows who does what and suggests who takes the rest. Scope and decisions
shows what was agreed, every item under its phase, each change of the
scope with its price, and the backlog. Cost and trust shows the tokens
and where they went, what is left to spend, tests, code review, security
and risks. `scripts/dashboard.py` generates it from files of this
repository, so nothing on it is typed by hand. The page is in
{{OWNER_LANGUAGE}} (`language` in [config.toml](config.toml)). It is
written for someone who does not read code: it says what each number
means and what to do next.

## Where it is published

| Where | How it is updated |
| --- | --- |
| A file in the repository's site (optional) | `.github/workflows/dashboard.yml` regenerates it from `main` and publishes it with GitHub Pages |
| A hosted page of the owner (optional, for example a claude.ai Artifact) | By the agent that ends a set of tasks, with step 3 below, always at the same address: {{DASHBOARD_URL}} |

## Update it when a set of tasks ends

A set of tasks is a pull request, a phase or a thread of work. Before its
last commit:

1. Bring the sources up to date (next section).
2. Run `python3 scripts/dashboard.py --artifact _site/dashboard.html`.
   The change does not record the dashboard: after each merge into
   `main`, the job `record` of `checks.yml` runs `--record` and keeps
   today's row of `history.tsv`, the changes of status in `changes.tsv`
   and the first `snapshot.tsv` on the branch `kit-data`, which only it
   writes. A project without that CI runs `--record` by hand, and
   the three files stay in `docs/dashboard/`.
3. If the owner has a hosted page, publish `_site/dashboard.html` to it **at
   the same address**. With a claude.ai Artifact: read the address first,
   then publish the file with `url` set to it. Never publish without the
   address, which would create a second page.

The same moment is when the set of tasks gets its entry in the
[project log](../project-log.md) and its lines in
[HISTORY.md](../../HISTORY.md). The dashboard does not read them, but the
three are kept up to date together.

## The sources, and who changes them

| File | What the page reads | When to change it |
| --- | --- | --- |
| [`config.toml`](config.toml) | Title, target, repository, time zone, language, tracks, `show_cost`, `web_fonts` | When the project starts, or adds a track |
| [`../goals.md`](../goals.md) | "What was agreed": the sentence under the title, the first paragraph of the first section and the first numbered list, whatever the language of the page | When the goal or its rules change |
| [`../inventory/*.tsv`](../inventory/README.md) | Scope, status, phase and note of every item | When an item changes status |
| [`../roadmap.md`](../roadmap.md) | The table of phases: id, name, what it delivers, rows, estimate in days | When the plan changes |
| [`phases.tsv`](phases.tsv) | The status of each phase (`not-started`, `in-progress`, `done`), the days it started and ended, and its track (`-` for none) | When a phase starts or ends |
| [`forecast.tsv`](forecast.tsv) | The estimate of the plan: its day and the least, likely and most days | When the roadmap corrects its estimate |
| [`scope.tsv`](scope.tsv) | The ledger of the scope: the items it started with, then one row per change with its decision, the items it adds (`+`) or cuts (`-`) and their ids, the days and tokens it costs or saves, who proposed it, its branch and why | Only by `scripts/dashboard.py --scope`, when a row enters or leaves the scope |
| [`../backlog/deferred.tsv`](../backlog/README.md) | What was left undone, and the phase it moved to | By the rules of the backlog |
| [`../decisions.md`](../decisions.md) | The decisions an agent assumed and the owner has not confirmed, each shown under "Your turn" with the sentence that confirms it; the decisions a change of scope cites | When a decision is assumed, confirmed or replaced |
| [`reviews.tsv`](reviews.tsv) | The code reviews: one row per review, local or of the pull request, with the files reviewed and skipped, the findings by severity and category, what became of them and the behaviour changes | Only by `scripts/review.py record` (`--ci PR` for the automatic review); commit it with the set of tasks |
| [`sessions/`](sessions/README.md) | How the agent worked: one file per member of the team, one row per Claude Code or Codex session, with agent time, turns, tokens, code reuse, the last test run and, for Claude Code, the tokens spent building, checking and fixing | Only by the hook that runs `scripts/sessions.py record`; commit it with the set of tasks |
| [`../security/*.tsv`](../security/README.md) | The block "Security" and the third layer of "Trust": open findings by severity, those to validate, fixes and the time they took, the coverage of the last audit, the audits with the link to the report of each standard one, and the findings of the pull requests of the last 30 days. Only ids, classes, folders and severities, never how to exploit | By `scripts/security.py` and the security skills |
| `shortcut:` comments in the code | The deliberate shortcuts, their limit and when to revisit them (`python3 scripts/ponytail.py debt`) | When a shortcut is taken or removed |
| `history.tsv`, `snapshot.tsv`, `changes.tsv`, on the branch `kit-data` | One row per recorded day; the status of everything at the first record; what changed since, record by record | Only through `--record`, which the CI runs after each merge |

## Pull requests open at the same time

Two pull requests open at the same time write the same sources (the
inventory, the backlog, `scope.tsv`). They never write the history: the
CI records it after each merge, one merge at a time. Each source is kept
as rows that are only added, and no file holds a total. The scripts work
the totals out: the scope is the first row of `scope.tsv` plus the items
of the others. `.gitattributes` has git keep the rows of both branches
when one is merged into the other, so the sums stay right. The registers
with ids (inventory, backlog, decisions, lessons, security) join the
same way. The checks name an id that comes out twice. GitHub's merge
button does not read `.gitattributes`. When a pull request shows a
conflict, the agent merges the main branch into it with git, as
`close-task-set` says.

The pull requests come from GitHub (`gh api search/issues`) when `repo` is
set and `gh` answers. Otherwise the page lists the pull requests of the
local git history, merged with a merge commit or squashed into one
commit ("Title (#N)").

## Today

The top says in one sentence how the project is. It gives how many
items are done, the day the work should end and how far that is from
the plan. It reads "needs attention" when a review holds a merge, when a
critical or high security finding is open, or when the forecast left the
margin. Under it, one segment per item shows each phase. Four signs sum
up the deadline, the scope, the cost and the trust, each with a link to
the block that explains it. A band counts what happened in the last
seven days. When the owner comes back, their browser narrows it to the
days since their last visit.

**Now** shows the item in progress and where it stands (started, partial,
done), the item finished just before it and the one that follows. The
item in progress is the `Started` or `Partial` row of the phase in
progress whose status changed last. It is as current as the last
`--record`.

Your turn lists what only the owner can move: a merge held by the
review, a critical or high security finding, each decision the agent
assumed. Each comes with a sentence ready to paste to the agent. In a
team it also lists each open pull request that waits for agreement. It
shows whom the pull request waits for and its age in working days, as
the comment of its `Agreement` check left them (`scripts/agreement.py`).

In a team of two or more members (`docs/team.toml`), Today speaks of
the team. The sentence counts the items the team closed in seven days.
The Team sign takes the place of Cost: members active, members away,
stalled claims and ready items with no owner. Now in the team has one
card per member. It reads the branches `item/ID` and `away/HANDLE/DATE`
(`scripts/team.py`) and the member's file in `sessions/`. A card shows
what they claim and since when, the date they return, their next ready
item and their last session. After the cards come the ready items nobody
owns, each with the sentence that claims it. Who is looking filters
"Your turn" to what waits for one person. The leader gets the review,
the security findings and the assumed decisions, and each proposal goes
to whom it waits for. It is a filter of the page, not a login, and the
browser remembers it. The page is as fresh as its last build, after a
merge or the weekday run of the workflow, which fetches those branches
first.

The work has three columns. The first is what is done, by the day
`--record` saw it done, with the latest pull requests. Then come the
phases in progress with their open items, and the queue of what comes
next, in the order of the roadmap. A track only offers its next phase when every phase without a
track before it is done, so a common base comes first.

## Distribution

In a team, Distribution is a fourth view (D-029). On top, the
agent's suggestion: `scripts/team.py suggest` for the phase in progress,
a whole area to the member with the least open work per day of capacity
(`days_per_week`), nobody away, with the sentence that asks the agent to
write it. Below, one column per member and one for the items without an
owner, with the open items of the phase: state, claim and the page of its
draft, open dependencies, and a sentence for each action (claim, give
back, redistribute). A column is marked when its open items per day pass
half again the team's mean. The approval of a pull request that waits
for agreement is a link to its page on the service, in "Your turn".

On the computer of a member, `python3 scripts/dashboard.py --serve`
serves the same page on 127.0.0.1 (`--port`, 8765 by default) and
prints its address, with a token made for that run. There each action
is a button that runs what the person would run by hand, as them: take
(`team.py claim`), give back (`team.py give-back`, a pull request that
leaves the owner `-`), distribute (`team.py suggest --propose`, a pull
request from main) and approve (`forge.py approve`). The page is made
again on each load, and Ctrl-C stops the server. A request without the
token, from another page (`Origin`) or another name (`Host`) is refused,
and it does not start in a CI or for someone who is not a member. A pull
request that only moves owners needs no line in the records; the
agreement of the `plan` class still holds.

## The scope and its changes

"What was agreed" quotes [goals.md](../goals.md) and lists the rows
marked `Out` with their reason. The map shows every item in scope under
its phase, with the decisions its note cites.

The ledger is the part to keep honest. Every time a row enters the scope
or leaves it, the agent that made the change records it:

    python3 scripts/dashboard.py --scope "what changed and why" [--decision D-nnn] [--days N] [--by maker|agent]

`--days` is the working days the change adds to the plan, negative when
it saves them. The tokens are an estimate the script makes: what an item
done has cost so far, times the items added or cut. Without `--by`, a
change is the owner's when its decision is theirs, and the agent's when
it cites no decision or one still assumed. While the inventory and the
sum of `scope.tsv` disagree, `--check` and `--record` stop and name
this command, the page shows the change as "not recorded yet", and
`scripts/status.py` says so when a session starts. While `scope.tsv`
has no rows, the scope starts where the first recorded day found it,
and each later day it changed counts as a change without a reason; the
first `--scope` writes those rows into the file.

Each row also names the items it changed, `+F-008 -F-006` in `change`,
and the branch it was written on. `--scope` finds them by comparing the
inventory with where the branch left `main`, so two pull requests that
change the scope at once each record their own items, and the totals
add up once both are merged. `scripts/check-records.py` fails while an
item entered or left the scope and no row the change added names it: a
swap of one item for another keeps the count and would pass the other
checks.

The chart draws the scope and the work done since the first record, the
forecast ahead as a cone from the earliest to the latest day, and a mark
at each row of the ledger.

## Cost and trust

**In a team**, the view opens with **Pace of the team**: items done a
week (the mean of the last four weeks, with bars for the last eight),
and the medians of the last 30 days of the working days from claim to
done (the claim commit on `main`), from ready to merge, and of the wait
for agreement. **Load per person** gives each member's claims, open
items, days a week and sessions in seven days, never as a ranking
(D-028). **Findings per agent** sums the findings of the reviews of the
last 30 days by the `Agent:` line of their pull request.

Tokens come from `sessions/`, every member's file added up: the total,
per week, per item done, and by the task (the git branch) that cost the
most. "Where the tokens went"
splits the sessions of Claude Code into building (the steps that wrote
files), checking (the steps that ran the tests), fixing (the edits made
while the last test run was failing) and reading and planning (the
rest). Sessions recorded before this measure, and those of Codex, are
left out of the split and the page says how many. "What is left to
spend" multiplies the items still to do by what each item done has cost,
with the same margin as the plan's deadline. It is an estimate.

Next to the tokens is what they would cost at API prices, marked as
such: a Pro or Max plan does not bill it, and a session without a price
(Codex) is left out. `show_cost = false` in `config.toml` hides it. The
page does not know the limits or the price of the owner's plan, so it
shows neither.

"Trust" names four layers between the agent saying "done" and the owner
counting on it: the last test run, the code reviews of the last 30 days,
the security register, and the items `Done` whose `review` column asks
for a second look. "Risks" are worked out from the records, each with
what to do: a forecast outside the margin, a scope more than 20% over
its start, a change of scope not recorded, a decision assumed for more
than a week, failing tests, a shortcut without a trigger, backlog due in
the phase in progress, a phase closed with no security audit yet, and in
a team three or more proposals in 30 days that waited past `stale_days`,
with the median wait per class of change and the two ways out.

The blocks "How the agent worked", "Code review" and "Security" keep the
detail: the latest sessions with agent time (the time inside a turn
while the agent works, without pauses over 30 minutes), code reuse (of
the functions the new code calls or defines, the share that already
existed; shown from three on) and the result of the last test run; the
reviews with their coverage, their findings and what became of them; the
audits and the open findings. Sessions of other agents are not
recorded; their shortcuts still count.

## How an item counts as done

`scope` is `In`, `status` is `Done` and `review` is `-`. `Done` with a
reason in `review` shows as "Done, to review" and does not count.

## How the forecast is worked out

The work is measured in the estimated days of the phases. A phase that is
`done` counts whole; a phase `in-progress` counts by the share of its
inventory rows that are done; the others count nothing. The forecast is
the day the page is generated plus the share still to do of the least,
likely and most days of `forecast.tsv`. With no progress it moves one day
later each day. It is an estimate, not a commitment.

The script stops with a message when the sources disagree: a phase of the
roadmap without a row in `phases.tsv`, a phase in the inventory that the
roadmap does not have, an id used twice, an unknown status, or a scope
that changed without its row in `scope.tsv`. It warns when the row count
of a phase in the roadmap differs from the inventory. `--check` runs
those checks alone; `scripts/check-all.sh` runs it.

## Changing the page

The words are in `LABELS` at the top of the script (English and Brazilian
Portuguese); add a language by copying a block. The colours are CSS
variables in `CSS`, light by default, with a dark variant; the theme link
in the top bar switches light, dark and automatic, and the browser
remembers the choice. The type is Figtree and JetBrains Mono, loaded from
Google Fonts; `web_fonts = false` in `config.toml` uses the fonts of the
system and asks nothing of another server. Without JavaScript the three
views come one below the other and the table of every item is empty. The
footer credits the projects the measures come from.
