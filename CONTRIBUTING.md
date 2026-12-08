# Contributing

## Setup

[mise](https://mise.jdx.dev/) installs [uv](https://docs.astral.sh/uv/), actionlint, shellcheck, zizmor and [qlty](https://docs.qlty.sh/cli/quickstart) in the versions of `mise.toml` and runs the tasks below. uv runs the dev tools (pytest, ruff, mypy, coverage) from the `dev` group of `pyproject.toml`. `mise run lint` also needs Node for `npx prettier`, `mise run compat` needs Go, and `mise run qlty` needs `jq`. `mise tasks` lists all tasks.

```sh
mise install
mise run hooks     # install the git hooks (see below)
mise run lint      # prettier, ruff check, ruff format --check, mypy
mise run format    # ruff fix and format, prettier --write
mise run test      # unit tests
mise run coverage  # unit tests with line and branch coverage, fails below 100%
mise run compat    # checks against the go command and golang.org/x/mod (needs Go)
mise run actions   # actionlint, shellcheck and zizmor
mise run qlty      # qlty plugins over every file and new code smells (needs jq)
mise run bench     # build benchmark with many large versions
```

`mise run hooks` links every script in `.githooks/` into the repository's shared
hooks directory, so every worktree uses them and findings show up locally
instead of on the pull request. Run it again in the main checkout after a hook
was added. Run `uv sync` first: the hook needs the `.venv` and does not sync it itself, so it works offline.
It also needs `mise`, `uv`, Node (`npx`), [qlty](https://docs.qlty.sh/cli/quickstart)
and [jq](https://jqlang.org/download/) on the `PATH` and aborts with a hint if
one is missing. Never bypass the hooks with `--no-verify`.

`pre-commit` runs the fast checks of CI:

- `ruff check`, `ruff format --check` and `mypy`
- `prettier --check` over the docs and config files
- `shellcheck` over `run.sh` and `tests/compat/*.sh`
- `qlty check --all`
- the code smells that are new against `origin/main` (`scripts/qlty-smells.sh`)
- `actionlint` and `zizmor --offline`, only when the commit changes `.github/` or `mise.toml`

The tests (unit tests with coverage, the Go compatibility tests) are not part of
the hook; run `mise run all` before you push.

## Tests

The unit tests in `tests/unit/` run against a fake HTTP server (`tests/unit/conftest.py`) and never reach GitHub or the Go services. `tests/compat/` checks the zip rules and hashes against `golang.org/x/mod`, and `tests/compat/e2e.sh` resolves modules from a built site with the go command, served on loopback, with `GOSUMDB=off`.

Coverage must stay at 100% of lines and branches; `mise run coverage` checks it.

## The public Go services

Anything that proxy.golang.org or sum.golang.org is asked for once is recorded for good: the proxy caches the version, and the checksum database adds it to its public, append-only log. Never request test modules or test versions from them, also not by hand with `go get` and default settings. Test with `GOPROXY` pointing to a local or test site and `GOSUMDB=off` or `GONOSUMDB`, like `tests/compat/e2e.sh` and `.github/workflows/e2e-pages.yml` do.

## Project rules

- Standard library only. The actions run on the runner's Python with nothing installed. Don't add runtime dependencies.
- Python 3.10 is the oldest supported version. Don't use newer syntax or modules.
- `mypy --strict` must pass.
- Inputs reach the code as `INPUT_<NAME>` environment variables, set in the `env` of each action step. Never put `${{ }}` expressions into `run` scripts.
- Compatibility with the go command comes first. Zip rules and hashes follow `golang.org/x/mod`. When changing them, extend `tests/compat`.
- `action.yml` at the root repeats `build/action.yml` for the Marketplace, which lists only the root action. Only the path of `run.sh` differs. Change both.
- Docs describe the problem and the action in general terms, without references to specific projects.

## CI

`.github/workflows/test.yml` runs every job after the `boarding-gate` queue and fails it if the queue failed, as a run waiting for its turn likely needs a rebase anyway. On pull requests, the `changes` job (`dorny/paths-filter`) decides whether the unit tests run. The Go compatibility, action and benchmark jobs only run after the unit tests passed. When the code or the tests start depending on another file, add it to that filter, or the tests silently skip.

The `qlty` job runs on every change, like `lint` and `workflows`: it lints every file with the qlty plugins and, on pull requests, fails on code smells that are new against `main`. The pre-commit hook runs the same checks locally. It is part of the `required` job.

CodeQL (`.github/workflows/codeql.yml`) runs from `test.yml`, one analysis per language, each only when its `codeql-<language>` filter matches. The `required` job covers it: a skipped analysis passes, and an analysis fails on an open alert of severity `error` or of security severity high or above. Fix such an alert, or dismiss a false positive on GitHub with its reason (for example "used in tests"): a dismissed alert no longer blocks.

## Commits

Commit messages and pull request titles follow [Conventional Commits](https://www.conventionalcommits.org/):

- `feat:` for new behavior of the actions or the tool.
- `fix:` for bugs in the actions or the tool.
- `chore:` for tooling, CI and dev dependencies.
- `docs:` for documentation.

Pull requests are merged by squash, with the pull request title as the commit message, so the title must be a conventional commit. `.github/workflows/pr-conventional-title.yml` checks the title. release-please creates the releases, and the publish workflow moves the major version tag (`v1`) to each release.
