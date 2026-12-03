# bash so the qlty recipe can use `set -o pipefail`.
SHELL := bash

PRETTIER := npx --yes prettier@3.9.10

.PHONY: lint format prettier test coverage compat bench actions qlty hooks all

all: lint test compat actions qlty

lint: prettier
	uv run ruff check .
	uv run ruff format --check .
	uv run mypy

format:
	uv run ruff check --fix .
	uv run ruff format .
	$(PRETTIER) --write --log-level warn '**/*.{md,yml,yaml,json}'

prettier:
	$(PRETTIER) --check --log-level warn '**/*.{md,yml,yaml,json}'

test:
	uv run pytest

coverage:
	uv run coverage run -m pytest
	uv run coverage report

compat:
	cd tests/compat && go test ./...
	bash tests/compat/e2e.sh

bench:
	uv run python tests/bench/bench.py --versions 30 --size-mb 10

actions:
	mise exec -- actionlint
	mise exec -- shellcheck run.sh tests/compat/*.sh
	mise exec -- zizmor .

# The qlty checks of CI: the plugins over every file and the code smells that
# are new against origin/main, like the pre-commit hook and the pull request.
# qlty smells exits 0 even when it reports smells, so the count gates instead.
# bash with pipefail, so a failure of qlty or jq aborts instead of passing.
qlty:
	qlty check --all
	@set -euo pipefail; \
		count=$$(qlty smells --upstream origin/main --json --quiet 2>/dev/null | jq length); \
		if [ "$$count" -gt 0 ]; then \
			qlty smells --upstream origin/main --no-snippets; \
			echo "qlty found $$count new code smell(s) compared to origin/main" >&2; \
			exit 1; \
		fi

# Links the hooks into the repository's hooks directory, which all worktrees
# share. The links point to the main checkout's copies of the scripts.
hooks:
	@hooks="$$(git rev-parse --path-format=absolute --git-common-dir)/hooks" && \
		mkdir -p "$$hooks" && \
		for hook in pre-commit; do \
			ln -sf "../../.githooks/$$hook" "$$hooks/$$hook" && \
			echo "installed $$hooks/$$hook"; \
		done
