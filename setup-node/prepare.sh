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
    python - "${INPUT_OPTIONS}" <<'PY'
import json
import os
import shlex
import subprocess
import sys

options = shlex.split(sys.argv[1]) if sys.argv[1] else []
# `npm ci --workspaces` fails with "No workspaces found" in a repository without workspaces.
has_workspaces = os.path.exists("package.json") and "workspaces" in json.load(open("package.json"))
workspaces = ["--workspaces"] if has_workspaces else []
subprocess.run(["npm", "ci", "--no-progress", *workspaces, *options], check=True)
PY
fi

echo "TOMGRV_NODE_SETUP=true" >> "$GITHUB_ENV"
