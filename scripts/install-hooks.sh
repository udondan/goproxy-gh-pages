#!/usr/bin/env bash
# Links the hooks into the repository's hooks directory, which all worktrees
# share. The links point to the main checkout's copies of the scripts.
set -euo pipefail

hooks="$(git rev-parse --path-format=absolute --git-common-dir)/hooks"
mkdir -p "$hooks"
# pre-commit is the only hook today; the loop makes adding more a one-word change.
# The sources carry a .sh suffix so qlty lints them as shell; git needs the link
# itself named after the hook, without a suffix.
# shellcheck disable=SC2043
for hook in pre-commit; do
	ln -sf "../../.githooks/$hook.sh" "$hooks/$hook"
	echo "installed $hooks/$hook"
done
