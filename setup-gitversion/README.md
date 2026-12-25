<!-- @format -->

# GitHub Action: Setup GitVersion

Idempotently installs the toolchain behind the
[`gitversion`](https://github.com/tomgrv/devcontainer-features/tree/main/src/gitversion)
devcontainer feature (a no-op if it's already on `PATH`): a docker-wrapped
[GitVersion](https://gitversion.net/) CLI, plus the
`gv`/`bump-tag`/`bump-changelog`/`bump-version` scripts, fetched directly from
that feature's source rather than run through its own installer — that
installer is built for onboarding a dev environment and deploys stub files
(`.gitattributes`, `package.json` merges, VS Code tasks, skills) into the
checked-out repo, unwanted noise for a CI release job that only needs the CLI
tools on `PATH`.
`git-release-beta`/`git-release-prod` (from
[`tomgrv/scripts`](https://github.com/tomgrv/scripts)) call these directly to
compute the release version and bump the changelog/tag — they're a separate
dependency from the scripts themselves, so `release-promote` installs this
alongside [`setup-scripts`](../setup-scripts/README.md), not instead of it.

The target repo must have a `.gitversion` config file at its root (see
`tomgrv/actions/.gitversion` for the family's shared bump-message rules) —
`gv` hardcodes `-config ".gitversion"`.

## Inputs

### gitversion-version

**Optional.** Tag of the `gittools/gitversion` Docker image the `gitversion`
wrapper runs. Defaults to `6.5.1`.

The image is archived with `docker save` under `~/.cache/gitversion` and kept
by `actions/cache`, keyed on the runner OS and this version. A cache miss, or a
cached archive that fails to load, falls back to pulling the image from Docker
Hub, so the cache only ever saves a pull and never changes the result.

## Without Docker (ubuntu-slim)

When no Docker daemon is reachable (for example on `ubuntu-slim`, an
unprivileged container), the action sets up .NET 8 and installs GitVersion as a
global dotnet tool; the `gitversion` wrapper then runs `dotnet-gitversion`
instead of the Docker image. The image cache is unused in that case.

## Works well with

- [**release-promote**](../release-promote/README.md) — installs this
  alongside `setup-scripts` before running `git-release-beta`/`git-release-prod`.

## Local Usage

```yaml
steps:
    - uses: tomgrv/actions/setup-gitversion@v5

    - run: gv -showvariable MajorMinorPatch
```

## Example

```yaml
- uses: tomgrv/actions/setup-gitversion@v5
```
