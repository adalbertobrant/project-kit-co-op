#!/usr/bin/env bash
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}

# The checks of this project's language: format, lint, tests, and the
# documentation with warnings as errors, one step each. scripts/check-all.sh
# runs them first, and the workflow project.yml of the service runs them in
# the CI. This file is the project's: an update of the kit never replaces it.

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
type step >/dev/null 2>&1 || step() { printf '\n==> %s\n' "$1"; }
type skip >/dev/null 2>&1 || skip() { printf '\n(skipped: %s)\n' "$1"; }

# A step left out on purpose, such as the tests when a change touches no
# code, says `skip 'the tests (NO_TESTS=1)'`: check-all.sh then records a
# partial run, which the review gate accepts only for a change of no code.

# For example:
# step 'Formatting';    cargo fmt --all --check
# step 'Lint';          cargo clippy --all-targets -- --deny warnings
# step 'Tests';         cargo test
# step 'Documentation'; RUSTDOCFLAGS='--deny warnings' cargo doc --no-deps
