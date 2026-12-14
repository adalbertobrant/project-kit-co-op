---
name: release
description: Use when the owner asks for a release or a new version, and when a phase or a roadmap milestone ends in one. Brings HISTORY.md up to date for the version, has it agreed in a pull request, then tags the merged commit with who released it; a release cannot be undone, so it starts only on the owner's yes.
---

# Release a version

A release is the owner's call (rule 3): a tag that others install from
cannot be taken back. Start only on the owner's explicit yes, given for
this version.

1. Choose the version from what changed since the last tag. On GitHub,
   read the pull requests merged since then. On GitLab and Gitea, read
   the fragments in `changes/` and any section of `HISTORY.md` headed
   "(unreleased)". A removal or a change that breaks a user makes the
   next major. A new feature makes the next minor, and fixes alone the
   next patch. Before 1.0.0
   the project's decision on versions wins. Say the version and why in
   the question to the owner; the yes names it.
2. Bring the history up to date on a branch `release/X.Y.Z` from an
   up-to-date `main`. On GitHub run `python3 scripts/history.py`; its
   next run after the tag of step 4 names the section. On GitLab and
   Gitea run `python3 scripts/fragments.py history X.Y.Z --date YYYY-MM-DD`.
   It refuses a version already in `HISTORY.md` or a release with nothing
   in it; never edit around a refusal. Raise the version where the
   project also keeps it (a package manifest, `docs/kit.md` of a
   template), in the same change, and run `scripts/check-all.sh`.
3. One pull request, alone, named `Release X.Y.Z`, whose description
   lists the changes of the section and who asked. In a team the release
   is of the rules class: the people `docs/team.toml` names agree to it
   (`propose-change`), and nothing else rides with it.
4. Tag the merged commit, once the pull request is merged and its
   checks passed on `main`: `git fetch origin main`, then
   `git tag -a vX.Y.Z -m "Release X.Y.Z by HANDLE, asked by HANDLE"
   <merge commit>` and `git push origin vX.Y.Z`. HANDLE is the login of
   the person who released it and of the one who asked, so the tag says
   who is responsible. A release page on the service, with the section
   as its notes, is made only when the owner asked for one.
5. Report the version, the tag and its commit, and what the release
   holds; a step that failed after the merge (a tag refused, a push
   denied) is reported as it is, with the command to finish it.

If something must be fixed after the tag, it is a new version: a tag is
never moved or deleted.
