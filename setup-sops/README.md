<!-- @format -->

# GitHub Action: Setup sops

Composite action that installs [`sops`](https://github.com/getsops/sops) on Linux and macOS runners, `amd64` or `arm64`, through the [`setup-sops`](https://github.com/tomgrv/scripts/tree/main/setup-sops) script. The download is verified against the release's checksums file. Windows runners are not supported.

## Inputs

### version

**Optional.** sops version, such as `3.13.3`. Defaults to the version pinned by the script.

## Outputs

This action has no outputs.

## Example

```yaml
steps:
    - uses: actions/checkout@v4
    - uses: tomgrv/actions/setup-sops@v5
```
