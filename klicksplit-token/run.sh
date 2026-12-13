#!/usr/bin/sh

# Trade the job's GitHub OIDC token for a Klicksplit GitHub App installation
# token. Needs `permissions: id-token: write` on the calling job.

set -eu

if [ -z "${KLICKSPLIT_URL:-}" ]; then
  zz-log w "Klicksplit url is not set, no token requested"
  printf 'token=\napp_slug=\n'
  exit 0
fi

if [ -z "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ]; then
  zz-log e "No OIDC token available: add 'permissions: id-token: write' to the job"
  exit 1
fi

OIDC="$(curl -fsS -H "Authorization: Bearer ${ACTIONS_ID_TOKEN_REQUEST_TOKEN}" \
  "${ACTIONS_ID_TOKEN_REQUEST_URL}&audience=${KLICKSPLIT_AUDIENCE}" | jq -er .value)"
echo "::add-mask::${OIDC}"

BODY="$(jq -nc --arg o "${KLICKSPLIT_OWNER}" --arg r "${KLICKSPLIT_REPOSITORIES:-}" \
  '{owner: $o, repositories: ($r | split(",") | map(select(. != "")))}')"

RESPONSE="$(curl -fsS -X POST -H "Authorization: Bearer ${OIDC}" -H 'Content-Type: application/json' \
  -d "${BODY}" "${KLICKSPLIT_URL%/}/api/klicksplit/token")" || {
  zz-log e "Klicksplit service refused the request"
  exit 1
}

TOKEN="$(printf '%s' "${RESPONSE}" | jq -er .token)"
echo "::add-mask::${TOKEN}"

printf 'token=%s\n' "${TOKEN}"
printf 'app_slug=%s\n' "$(printf '%s' "${RESPONSE}" | jq -r '.slug // empty')"
