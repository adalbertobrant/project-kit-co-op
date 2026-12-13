# Entries of the project log not yet folded

On GitHub the description of each pull request is its entry of the
[project log](../project-log.md), and `python3 scripts/history.py`
copies it from main: nothing is written here. On GitLab and Gitea, each
set of tasks writes its entry here, in a file of its own. Then two pull
requests open at the same time never change the same file.

- Name: `YYYY-MM-DD-BRANCH.md`, as in [changes/](../../changes/README.md).
- Content: the entry as it reads in the timeline, from its heading
  `### YYYY-MM-DD: title`: what was done with its pull requests, each
  decision with its reason and consequences, and what was left undone.
- Fold: when a phase closes, `python3 scripts/fragments.py log` puts
  the entries at the top of the timeline, newest first, and deletes the
  files (`close-phase`).

Read the files here with the log: until the fold, the newest entries
are here. `python3 scripts/fragments.py check` refuses a file that does
not start with its heading.
