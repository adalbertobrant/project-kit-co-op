---
name: start-project
description: Use at once, without being asked, when a repository was just made from the template (init-project.sh is still at its root, or AGENTS.md still has its "not started" section), or when the owner gives a brief for a new project. Fills the placeholders, turns the brief into goals, decisions, inventory, roadmap and verification, fits the rules, skills and checks to the project's technology, and reports every assumption.
---

# Start a project from the brief

The owner only says what they want to build. The rest is yours, in one go,
unprompted. Read the pages you fill; scripts and skills need no reading now.

1. **Read the brief and the owner's defaults** (the section "Defaults for
   new projects" of your user instructions, when there is one). Work out
   the name, a one-line summary, the owner, the languages, the time zone,
   the licence, the technology, the target and what is out of scope.
2. **Ask once, only what blocks planning**, each question with the answer
   you would assume: what "done" means and against which reference, the
   scope, the technology, the licence; a brief too vague to plan from gets
   `interview-owner` instead. Everything else you settle in step 6. If the
   owner told you to decide, or cannot answer now, go on with your assumptions.
3. **Fill the placeholders.** If `init-project.sh` is at the root, run it with
   every value as an option so that it asks nothing (`--help` lists them).
   *In a project under way* (`install.sh existing`) the code is the brief,
   what works is `Done`, `ponytail-audit` and a standard `security-audit`
   set the first priorities, and you merge the kit into what was kept: one
   `AGENTS.md` without the kit's markers, the template's pages, `kit-` workflows.
4. **`docs/goals.md`**: the target and its rules, each rule pointing to a
   decision. **`docs/decisions/`**: a page per decision of the brief, in
   place of the examples, then `python3 scripts/decisions.py index`.
5. **The plan.** `docs/inventory/<track>.tsv`: every item of the target,
   from the reference (manuals, specification, the existing product) or
   from the brief, one row each, with scope (`In`, `Out: reason`, `N/A`),
   status `Missing` and a phase; out-of-scope rows stay. Name the tracks
   in `docs/dashboard/config.toml`. `docs/roadmap.md`: phases in the table
   form the dashboard reads, a common base first, each with its row count
   and an estimate in days, and the total as a low, likely and high
   range; copy the range to `docs/dashboard/forecast.tsv` and list the
   phases in `docs/dashboard/phases.tsv`; before each milestone critical
   for security (real users, money, personal data, an exposed service), a
   phase `Security audit` (`docs/security`), recorded as a decision.
   `docs/verification.md`: the references, where each runs, how parity
   documents are made. `docs/architecture.md`: the parts and their
   checkable boundaries. In a team: `split-work`, `distribute-work`.
6. **Settle what the brief left out.** Go through `docs/engineering.md`
   and the list "What is usually left out" of `docs/specs/README.md` for
   the project as a whole. Delete the sections that do not apply, and
   fill "The technology of this project". Each choice the owner did not
   make is a decision `Current (assumed, not contested)` with its reason.
7. **Fit the checks.** The technology's format, lint, test and docs commands go in
   `scripts/project-checks.sh`, their setup in `project.yml` (GitLab: job `Project checks`),
   build and test commands in `CONTRIBUTING.md`, entries in `.gitignore`, review rules in
   `.opencodereview/rule.json`, a rule of this project alone in the `project` block of `AGENTS.md`.
   The checks must pass on the empty project. Keep `.github/workflows/review.yml`; with
   no token yet, the report says to run `scripts/setup-github.sh`.
8. **Fit the skills** (`docs/kit.md`). They suit any technology: do not
   read them all looking for changes. Add a skill for a procedure this
   project will repeat (running it, a reference case, a release), and an
   outside skill only when the technology clearly needs it.
9. **Remove the template's marks**: the example rows (inventory, backlog,
   `docs/lessons.md`) and the `kit:not-started` section of `AGENTS.md`.
10. **First records**: the first entry of the project log, the reasons
    of the first decisions in their pages, the first lines of
    `HISTORY.md`, where the scope starts (`python3 scripts/dashboard.py
    --scope "The scope of the plan" --decision D-001`). Seed the Second
    Brain (`update-brain`): the words of the domain in
    `docs/brain/glossary.md`, a note for each subject needed again. Run
    `scripts/check-all.sh`; commit (by pull request if `main` is protected).
11. **Report** with `report-to-owner`: the plan in a few lines, every
    assumption with its decision id, and the questions still open. Propose
    a prototype of screens or rules the owner has not seen (`build-prototype`);
    steps only the owner can take go by `write-setup-wizard`.
