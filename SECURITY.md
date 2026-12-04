# Security

## Reporting a vulnerability

Please report vulnerabilities privately through [GitHub security advisories](https://github.com/udondan/goproxy-gh-pages/security/advisories/new), not in a public issue.

## Scope

The actions build a static Go module proxy for GitHub Pages, pack module zips and ask the public Go services to fetch new versions. [docs/security.md](docs/security.md) explains for users how module versions stay immutable, what consumers trust, the permissions of the token and the risks of custom domains.

- The token is sent only to the GitHub API (`api.github.com`, `uploads.github.com`, or the host of `GITHUB_API_URL`). Release asset downloads that redirect to storage hosts don't get it.
- The build reads the live Pages site, release assets, a fallback proxy (by default the cache of proxy.golang.org, `https://proxy.golang.org/cached-only`), and with `verify-sumdb` sum.golang.org. The seed action sends requests to proxy.golang.org, sum.golang.org, index.golang.org and pkg.go.dev. Every request carries a User-Agent that names this project.
- The actions run the runner's Python with `-I` (isolated mode), so files in the checked out repository can't replace its modules and `PYTHON*` variables don't affect it. They use only the standard library and download no dependencies.
- Inputs reach the code as environment variables and are never placed into scripts.
