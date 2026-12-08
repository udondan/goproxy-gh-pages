#!/usr/bin/env bash
# The code smells that are new against origin/main, like the pre-commit hook
# and the pull request. qlty smells exits 0 even when it reports smells, so the
# count gates instead. A failure of qlty aborts, and so does output that is not
# a JSON array, so neither passes as zero smells.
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
if ! [[ $count =~ ^[0-9]+$ ]]; then
	echo "qlty smells did not return a JSON array" >&2
	exit 1
fi
if [ "$count" -gt 0 ]; then
	qlty smells --upstream origin/main --no-snippets
	echo "qlty found $count new code smell(s) compared to origin/main" >&2
	exit 1
fi
