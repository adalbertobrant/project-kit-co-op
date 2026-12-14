---
name: update-from-template
description: Use when the owner asks to update the kit, says the template changed or asks to finish a migration from the original Project Kit, or when a lesson of this project is worth taking to the template. Brings the template's newer rules, skills and scripts into the project without losing what was fitted to it, and takes the project's proposed lessons the other way.
---

# Keep the project and the template in step

`docs/kit.md` names the template this project was made from, the version
of the kit it has, and the files that come from the kit.

## Bringing the template's changes in

The kit was this project's starting point, and the project grows from
there. Taking a newer version is the team's choice: the project needs
none to keep working, so bring one in only when the owner asks.

1. Get the template: `git clone --filter=blob:none` of the address
   in `docs/kit.md` into a temporary folder, or the local copy the owner
   points to (`~/.coop-kit`). The update needs its history, not a
   shallow clone. If it cannot be reached, say so in one line and stop.
2. **Read its `HISTORY.md`** from this project's kit version onwards. If
   there is nothing newer, say so in one line and stop. A project with
   no `docs/kit.toml` (made before 1.1.0) gets it first:
   `python3 scripts/update-kit.py TEMPLATE_FOLDER --values` reads each
   value from the project's files; write by hand any it names as not
   found.
3. Merge it in: `python3 scripts/update-kit.py TEMPLATE_FOLDER`. It
   fills the template of this project's kit version and the new one with
   the values of `docs/kit.toml`, and merges the kit's change into each
   file of the kit, keeping what the project fitted
   ([kit.md](../../../docs/kit.md#the-files-that-come-from-the-kit)).
   Resolve each conflict it lists: keep what is right of both sides and
   remove the markers. Read `git diff`, and judge each file it lists as
   left out, or as no longer in the template, by the template's
   `HISTORY.md`. A new rule that conflicts with a decision of the
   project is a question for the owner.
4. **Convert the records** with `python3 scripts/records.py migrate`
   when the new scripts read a new format; it does only what is still
   to do, and says what. Push the branch `kit-data` if it made one.
5. Check and record: run `scripts/check-all.sh` (the kit version in
   `docs/kit.md` came with the merge), and add a HISTORY line
   (`Changed: Updated the agent kit to version X`). Report what came in,
   and what you left out and why.
6. **One pull request, alone**, on a branch `kit/X`: the update is of the
   rules class, so in a team the people `docs/team.toml` names agree to
   it (`propose-change`), and `check-records.py` refuses it beside other
   work. Each member's next session takes it with `sync-with-main`.

## Finishing a migration from the original kit

`coop-kit migrate` leaves the branch `kit/migrate` with the kit's files
replaced and lists them. For each one, read `git diff main -- FILE`:
bring back what the original kit had fitted to the project (rules of
its technology, checks of `check-all.sh`, a skill's lines), never the
original's own text. Then run `scripts/check-all.sh` and open one pull
request with the migration alone, as in step 6.

## Taking lessons to the template

1. **List the rows** of `docs/lessons.md` with the status `proposed`.
2. Write each one as it would read in the template: the change to
   the rule, the skill or the check, in general words, without this
   project's names or subject.
3. Send it. With write access to the template's repository, open one
   pull request there with the changes, a line in its `HISTORY.md`, and
   its tests run. Without it, give the owner the text to apply. A pull
   request to another repository is opened only when the owner asked for
   it or agreed to it.
4. **Mark the rows** `in template` with the pull request once it is
   merged.
