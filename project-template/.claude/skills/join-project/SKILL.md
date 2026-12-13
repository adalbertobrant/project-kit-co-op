---
name: join-project
description: Use in a team project when a person or a machine is new to it - a collaborator says they are joining, a session starts in a clone where `team.py who` names nobody or the records merge driver is missing, or the leader asks to add, remove or replace a member. Prepares the collaborator and the machine without touching a versioned file, and changes the team itself only through a pull request.
---

# Join a team project

Everyone works on their own account: nobody shares a login, a key or a
token, and the kit keeps no credential of a collaborator (D-028). The
one shared credential is the automatic review's, on the account that
`[review] paid_by` of `docs/team.toml` names (D-031).

## A collaborator joins

1. They are in the team first. `python3 scripts/team.py who` must
   name them. If it does not, the leader runs `coop-kit member add
   LOGIN` (or `python3 scripts/team.py add LOGIN`) on a branch and opens
   a pull request with `docs/team.toml` and `.github/CODEOWNERS`; the
   collaborator waits for its merge, then runs `git pull`. Never add
   yourself to the file on their behalf in the same change as other work.
   The forge gives write access apart: the leader invites them as a
   collaborator who can write, and they accept the invitation signed in
   as themselves. Until then a push of theirs is refused with 403.
2. The machine. In their clone, `coop-kit join` checks the tools,
   who they are, installs the merge driver of the records
   (`python3 scripts/records.py install`) and offers the rules for their
   user. Where the installer is not at hand, run those same steps. Join
   changes no file of the project: if `git status` shows one, stop.
3. Their own steps. A wizard of the project (`write-setup-wizard`)
   has steps for each member: run that part only. When their account
   pays the review, they save its secret with `coop-kit github`; the
   token never passes through the conversation.
4. Capacity. Ask how many days a week they have and which agent they
   use, and propose `days_per_week` and `agent` in their `[[member]]`,
   in a pull request of their own.

## The team changes

- `coop-kit member add|remove|leader|payer LOGIN` writes `docs/team.toml`
  and `.github/CODEOWNERS`. Each change goes in a pull request, with the
  agreement of the `rules` class; who pays the review is the
  `review_account` class, which asks for all.
- When the team grows to two or shrinks to one, run `coop-kit github`
  after the merge: GitHub reads the code owners from `main`.
- The leader cannot be removed before another member leads, nor the
  account that pays the review before another is named.

## Report

Say who joined or left, what the pull request changes, who still has a
step to take (the secret, the merge), and what you did not check.
