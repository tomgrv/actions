<!-- @format -->

# GitHub Action: Setup Terraform

Composite action that installs Terraform ([`hashicorp/setup-terraform`](https://github.com/hashicorp/setup-terraform), wrapper off) and [`sops`](../setup-sops/README.md), on `amd64` and `arm64` Linux and macOS runners, so jobs can run Terraform with secrets from an age-encrypted `secrets.sops.env` (see the `terraform` devcontainer feature and the [`tf`](https://github.com/tomgrv/scripts/tree/main/tf) script).

[**run-terraform-plan**](../run-terraform-plan/README.md) includes this action.

## Inputs

### terraform-version

**Optional.** Terraform version or constraint. Defaults to `latest`.

### wrapper

**Optional.** Install the setup-terraform output wrapper. Defaults to `false`.

## Outputs

This action has no outputs.

## Example

```yaml
steps:
    - uses: actions/checkout@v4
    - uses: tomgrv/actions/setup-terraform@v5
    - run: sops exec-env terraform/secrets.sops.env 'terraform -chdir=terraform apply -input=false -auto-approve'
      env:
          SOPS_AGE_KEY: ${{ secrets.SOPS_AGE_KEY }}
```
