#!/bin/sh
# run-terraform-plan: terraform init, validate (reported with reviewdog) and plan in $TF_ROOT.
# Under `sops exec-env $SECRETS_FILE` when that file exists.
set -e

export TF_ROOT

tf() {
    if [ -f "$SECRETS_FILE" ]; then
        sops exec-env "$SECRETS_FILE" "terraform -chdir=\"\$TF_ROOT\" $*"
    else
        terraform -chdir="$TF_ROOT" "$@"
    fi
}

tf init -input=false

# Report each diagnostic with a file position as a reviewdog finding.
terraform -chdir="$TF_ROOT" validate -json |
    jq -c --arg dir "$TF_ROOT" '.diagnostics[] | select(.range) | {
        message: (.summary + ": " + (.detail // "")),
        severity: (if .severity == "error" then "ERROR" else "WARNING" end),
        location: {path: ($dir + "/" + .range.filename), range: {start: {line: .range.start.line, column: .range.start.column}}}
    }' |
    reviewdog -f=rdjsonl -name="$REVIEWDOG_NAME" ${REVIEWDOG_REPORTER:+-reporter="$REVIEWDOG_REPORTER"} -fail-level="$REVIEWDOG_FAIL_LEVEL"

tf plan -input=false
