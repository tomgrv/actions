#!/bin/sh

set -eu

INPUT_BARE="${1:-false}"
INPUT_OPTIONS="${2:-}"

if [ "${TOMGRV_NODE_SETUP:-}" = 'true' ]; then
    exit 0
fi

if [ "${INPUT_BARE}" = 'true' ]; then
    echo "TOMGRV_NODE_SETUP=true" >> "$GITHUB_ENV"
    exit 0
fi

BARE_REPO="$(git rev-parse --is-bare-repository 2> /dev/null || echo false)"

if [ "${BARE_REPO}" != 'true' ] && [ -f package-lock.json ]; then
    # Split the options string like a shell would (quotes honoured) without evaluating it.
    set --
    while IFS= read -r opt; do
        [ -z "${opt}" ] || set -- "$@" "${opt}"
    done << EOF
$(printf '%s' "${INPUT_OPTIONS}" | xargs -r -n1 printf '%s\n')
EOF

    # `npm ci --workspaces` fails with "No workspaces found" in a repository without workspaces.
    if [ "$(npm pkg get workspaces 2> /dev/null)" = '{}' ]; then
        npm ci --no-progress "$@"
    else
        npm ci --no-progress --workspaces "$@"
    fi
fi

echo "TOMGRV_NODE_SETUP=true" >> "$GITHUB_ENV"
