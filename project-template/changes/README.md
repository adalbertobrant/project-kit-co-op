# Changes not yet released

Each set of tasks adds its lines of [HISTORY.md](../HISTORY.md) here, in a
file of its own, so that two pull requests open at the same time never
change the same file. A release folds them into HISTORY.md.

- Name: `YYYY-MM-DD-BRANCH.md`, the date the set of tasks closed and
  its branch, with each `/` written `-` (`2026-12-08-feat-export.md`).
- Lines: one per change, starting with `* Added:`, `* Changed:`,
  `* Fixed:` or `* Removed:`, in plain words for a visitor, with the pull
  request number at the end. A line that goes on is indented two spaces.
- Release: `python3 scripts/fragments.py history VERSION` writes the
  section "Changes in VERSION (DATE)" of HISTORY.md, newest first, and
  deletes the files. A release is the owner's call.

`python3 scripts/fragments.py check`, in `scripts/check-all.sh`, refuses
a line of another form.
