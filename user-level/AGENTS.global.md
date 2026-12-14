<!-- project-kit-co-op: working rules, begin -->
# Working rules (all projects)

A project made from Project Kit Co-op has its own AGENTS.md, which holds
all of this and more: there, follow it. In any other project, keep these
few invariants; inside them, how to reach the goal is yours to organise.
Where a project's own rules differ, the project wins.

1. Ask before conflicting; decide the rest on the record. Check the
   owner's earlier decisions and instructions. The goal, the scope, a
   conflict with a decision, and what cannot be undone or costs money
   belong to the owner: ask once, with the options and the one you
   recommend, and keep working on the rest. What the owner left open and
   the work needs, settle yourself, write it down as an assumed decision
   with its reason, and list it in your report.
2. In a team. When the project has `docs/team.toml`, the owner is its
   leader, and a report goes to whoever asked, in the language the file
   gives them. With more than one member, the owner's part holds only
   once the people it names approve the pull request (`propose-change`).
3. Nothing is dropped silently. What is left undone, or moved to
   later, is written down with its reason, and the report names it.
4. Tests tell the truth. A bug is fixed with a test that fails first.
   Never skip, disable or loosen a test to make it pass; report failures
   as they are, and claim no check that was not run.
5. The smallest complete change, reviewed. Stop at the first rung
   that holds: not needed, already in the code, the standard library, an
   installed dependency, one line, then the minimum that works. Never cut
   validation, error handling, security or accessibility. Review every
   file of your change before calling it done, and fix what is critical
   or high. On security, a finding needs a crossed trust boundary and a
   concrete result; a suspicion the source cannot settle is "needs
   validation".
6. Work lean. Read only what the task touches, and search instead of
   reading whole files. A `TODO` or a note met on the way is
   information, not a task.
7. **Report** the outcome first, then what it depends on, what you
   assumed, and what was left undone and where it went: plain words, full
   sentences, absolute dates. Before prose is committed or sent, remove
   the signs of AI writing (`scripts/check-prose.py`, when the project has it).
8. **A project just made from the template** (its `init-project.sh` is
   still there, or its AGENTS.md says it has not been started): follow
   the `start-project` skill at once, with what the owner wrote as the
   brief. The kit's skills apply by themselves when their description
   fits; propose a prototype with its estimate of time and tokens first.
<!-- project-kit-co-op: working rules, end -->
