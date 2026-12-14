# {{PROJECT_NAME}} history

A short record of what is being done in {{PROJECT_NAME}}, newest first, for
anyone visiting the repository. Each line is one change; the reasons and the
details are in the [project log](docs/project-log.md), the
[decisions](docs/decisions.md) and the pull requests, and the current state
is on the [progress dashboard](docs/dashboard/README.md).

On GitHub each line is the title of a pull request merged into main,
with its number. `python3 scripts/history.py` writes them between the
markers below, from the commits of main. It groups them by the tags of
the releases. To change a line, change the title of the pull request before
it is merged. On GitLab and Gitea the changes not yet released are in
[changes/](changes/README.md), one file per set of tasks, and
`python3 scripts/fragments.py history VERSION` folds them here.

<!-- records: begin -->
<!-- records: end -->

## Changes since 0.0.0 (unreleased)

* Added: The project rules, the documentation skeleton, the backlog
  register and the progress dashboard.
