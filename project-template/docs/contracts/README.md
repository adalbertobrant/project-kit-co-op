# Contracts

What two parts of {{PROJECT_NAME}} share and change apart: an interface
between fronts, a schema of stored or exchanged data, an event, the
public API. Each one has an owner, a version and a test. A change that
would break a consumer is then caught before it merges
([engineering.md](../engineering.md#working-in-parallel)).

## One folder per contract

`docs/contracts/NAME/` holds the schema, in the standard format of the
platform (OpenAPI, JSON Schema, Protocol Buffers, GraphQL, SQL, a typed
interface), and a `contract.toml`:

```toml
version = "1.2.0"            # MAJOR.MINOR.PATCH
owner = "ana"                # a member of docs/team.toml
consumers = ["web", "bia"]   # the areas or members that use it
test = "npm test -- contracts/orders"   # the contract test, run from the root
```

- Any change to a file of the folder changes `version`. A fix that
  changes no meaning is a patch, and an addition that breaks nobody is a
  minor. A removal or a change of meaning is a major, and it comes only
  as the last of the three steps of the skill `change-contract`.
- The test checks that the code that provides the contract and the
  code that uses it both follow the schema.
- A change of this folder is of the `architecture` class: the agreement
  of the team holds it ([team.toml](../team.toml)).

`scripts/check-contracts.py` checks the folders and, with `--run`, runs
each test. `scripts/check-all.sh` runs both. The CI's rules job checks
the folders only. The project's test job, which installs its
dependencies, adds `python3 scripts/check-contracts.py --run`.
