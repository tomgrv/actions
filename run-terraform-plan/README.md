<!-- @format -->

# GitHub Action: Run Terraform plan

Composite action that runs `terraform init`, `terraform validate` and `terraform plan` in a directory. Validate diagnostics that carry a file position are reported as inline findings with [reviewdog](../setup-reviewdog/README.md); a failing validation stops the run before the plan. Includes [**setup-terraform**](../setup-terraform/README.md).

When `<path>/<secrets-file>` exists, `init` and `plan` run under `sops exec-env`, so its variables (provider tokens, `TF_VAR_*`, backend credentials) reach Terraform. Provide the age private key as the `SOPS_AGE_KEY` environment variable.

## Inputs

### path

**Optional.** Terraform directory. Defaults to `terraform`.

### secrets-file

**Optional.** sops-encrypted env file, relative to `path`. Defaults to `secrets.sops.env`.

### github-token

**Optional.** Token for reviewdog reporting. Defaults to `github.token`.

### name

**Optional.** Name of the reviewdog check. Defaults to `terraform-validate`.

### reporter

**Optional.** reviewdog reporter. Defaults to the one resolved by `setup-reviewdog`.

### fail-level

**Optional.** reviewdog fail level. Defaults to `error`.

## Outputs

This action has no outputs.

## Example

```yaml
on:
    push:
        branches: [develop]

jobs:
    plan:
        runs-on: ubuntu-latest
        permissions:
            contents: read
            checks: write
        env:
            SOPS_AGE_KEY: ${{ secrets.SOPS_AGE_KEY }}
        steps:
            - uses: actions/checkout@v4
            - uses: tomgrv/actions/run-terraform-plan@v5
```
