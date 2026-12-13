<!-- @format -->

# GitHub Action: Klicksplit Token

Replaces `actions/create-github-app-token` with the Klicksplit GitHub App key. The job proves its identity with its OIDC token; the Klicksplit module in [flekskit](https://github.com/perspikapps/flekskit/tree/develop/modules/Klicksplit) returns a short-lived installation token. No repository holds the app's private key.

The calling job needs `permissions: id-token: write`.

## Inputs

- `url`: Base URL of the service. Empty makes the action succeed with empty outputs, so callers can skip (typically `${{ vars.KLICKSPLIT_URL }}`).
- `owner`: Defaults to the repository owner.
- `repositories`: Comma-separated repository names under `owner`.
- `audience`: OIDC audience, default `klicksplit`.

## Outputs

- `token`: Masked installation token.
- `app-slug`: Slug of the app, to pass to [**config-bot**](../config-bot/README.md).
