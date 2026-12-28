<!-- @format -->

# GitHub Action: Validate Names

Checks names found in repo files (machines, resources, ...) against the naming rules declared in a config file owned by the consuming repo. Runs the [`validate-names`](https://github.com/tomgrv/scripts/tree/main/validate-names) script, which documents the config format. Names listed in the legacy file only warn; any other violation, or an unused legacy entry, fails the job.

## Inputs

### config

**Optional.** Path of the `sh` config file. Defaults to `.github/names.conf`. The file is sourced as shell, so it must be trusted: do not run this action on configs from untrusted pull requests (e.g. `pull_request_target` from forks).

## Outputs

This action has no outputs.

## Local Usage

```sh
zz-use -x ./validate-names
```

## Example

```yaml
name: Validate Names

on:
    pull_request:

jobs:
    names:
        runs-on: ubuntu-latest
        steps:
            - uses: actions/checkout@v7
            - uses: tomgrv/actions/validate-names@v5
              with:
                  config: .github/names.conf
```

## Limits

- The config is trusted shell.
- A source regex in the config cannot contain `|`.
