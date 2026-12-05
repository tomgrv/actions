#!/bin/sh
# run-terraform-plan: terraform init, validate (reported with reviewdog) and plan in $TF_ROOT,
# through the `tf` script (sops exec-env of $TF_ROOT/secrets.sops.env).
set -e

tf -p "$TF_ROOT" init -input=false

# Report each diagnostic with a file position as a reviewdog finding.
tf -p "$TF_ROOT" validate -json |
    jq -c --arg dir "$TF_ROOT" '.diagnostics[] | select(.range) | {
        message: (.summary + ": " + (.detail // "")),
        severity: (if .severity == "error" then "ERROR" else "WARNING" end),
        location: {path: ($dir + "/" + .range.filename), range: {start: {line: .range.start.line, column: .range.start.column}}}
    }' |
    reviewdog -f=rdjsonl -name="$REVIEWDOG_NAME" ${REVIEWDOG_REPORTER:+-reporter="$REVIEWDOG_REPORTER"} -fail-level="$REVIEWDOG_FAIL_LEVEL"

tf -p "$TF_ROOT" plan -input=false
