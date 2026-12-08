# Notes for coding agents

Instructions for coding agents. `CLAUDE.md` is a symlink to this file.

Read [CONTRIBUTING.md](CONTRIBUTING.md) before you change anything: its rules for setup, tests and commits apply to agents too. Run `mise run hooks` before the first commit, and never bypass the hooks with `--no-verify`.

## Layout

| Path                    | Content                                                                         |
| ----------------------- | ------------------------------------------------------------------------------- |
| `build/action.yml`      | build action                                                                    |
| `action.yml`            | copy of the build action for the Marketplace, which lists only the root action  |
| `pack/action.yml`       | pack action                                                                     |
| `seed/action.yml`       | seed action                                                                     |
| `run.sh`                | finds Python 3.10+ on the runner and runs the package with `-I`                 |
| `goproxy_gh_pages/`     | the tool, run as `python3 goproxy_gh_pages <command>`                           |
| `├ module.py`           | module paths, versions, escaping, `go.mod` parsing (port of `golang.org/x/mod`) |
| `├ modzip.py`           | module zip rules, creation, reading and `h1` hashes                             |
| `├ net.py`, `github.py` | HTTP client with retries, GitHub API and Actions helpers                        |
| `├ sources.py`          | local zips, live site, release assets, fallback proxy                           |
| `├ site.py`             | writes the proxy files, `go-import` pages and the manifest                      |
| `├ build.py`            | the build: collect, select, fetch, verify, write                                |
| `├ seed.py`             | seeding and waiting for the public proxy, checksum database, index, pkg.go.dev  |
| `├ pack.py`, `cli.py`   | pack command and command line                                                   |
| `tests/unit/`           | pytest tests, with a fake HTTP server in `conftest.py`                          |
| `tests/compat/`         | checks against the go command and `golang.org/x/mod`                            |
| `tests/e2e/module/`     | test module that `e2e-pages.yml` publishes to the Pages site of this repository |
| `tests/bench/`          | build benchmark                                                                 |
| `docs/`                 | documentation                                                                   |
