---
name: change-contract
description: Use when a change touches what two parts share and change apart - a file of docs/contracts/, the interface, schema, event or public API one of them describes, or code that provides or uses it. Changes it in three steps that never break a consumer (expand, migrate, contract), raises its version, and names its consumers in each pull request.
---

# Change a contract

A contract ([docs/contracts](../../../docs/contracts/README.md)) is what
another front builds against. Changing it in one step breaks whoever
has not moved yet, so a change that is not a pure addition goes in
three steps, each its own pull request, each leaving everyone working.

## 1. Read it first

Open `docs/contracts/NAME/contract.toml`: its owner, its consumers and
its test. A contract you do not own changes through its owner: propose
it (`propose-change`), since `docs/contracts/` is of the `architecture`
class and waits for the agreement of the team.

## 2. Expand

Add the new form beside the old one: a new field, endpoint, message or
version of the schema, the old one still served. Update the schema,
the test and the code that provides it, and raise the minor version.
Nothing a consumer does changes yet.

A fix that changes no meaning is a patch, and a pure addition ends
here.

## 3. Migrate

Each consumer of `consumers` moves to the new form in its own pull
request, by its owner or with their agreement. The contract test keeps
both forms passing. Mark the old form as deprecated in the schema, with
the version that will remove it.

## 4. Contract

Once no consumer uses the old form (search the code, and ask the owners
named in `consumers`), remove it and raise the major version. Never
before: a consumer that still uses it breaks on merge.

## 5. In every pull request

- Name the contract, its old and new versions, the step (expand,
  migrate, contract) and its consumers, so each owner sees what it asks
  of them.
- Run `python3 scripts/check-contracts.py --run`: it fails while a
  changed contract kept its version or its test fails.
- Record the change in HISTORY, and a decision when the contract's
  meaning changes (`record-decision`).

## Report

The contract, the step reached, the version, and which consumers have
moved and which have not, with where each waits.
