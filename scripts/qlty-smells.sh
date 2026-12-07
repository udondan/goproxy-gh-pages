#!/usr/bin/env bash
# The code smells that are new against origin/main, like the pre-commit hook
# and the pull request. qlty smells exits 0 even when it reports smells, so the
# count gates instead. pipefail so a failure of qlty or jq aborts instead of
# passing.
set -euo pipefail

if ! git rev-parse --verify --quiet origin/main >/dev/null; then
	echo "origin/main is missing; run git fetch origin" >&2
	exit 1
fi
if ! smells_json=$(qlty smells --upstream origin/main --json --quiet); then
	echo "qlty smells --upstream origin/main failed" >&2
	exit 1
fi
count=$(jq length <<<"$smells_json")
if [ "$count" -gt 0 ]; then
	qlty smells --upstream origin/main --no-snippets
	echo "qlty found $count new code smell(s) compared to origin/main" >&2
	exit 1
fi
