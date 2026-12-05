#!/bin/sh
# run-terraform-plan: terraform init, validate (reported with reviewdog) and plan in $TF_DIR.
# Under `sops exec-env $SECRETS_FILE` when that file exists.
set -e

export TF_DIR

tf() {
    if [ -f "$SECRETS_FILE" ]; then
        sops exec-env "$SECRETS_FILE" "terraform -chdir=\"\$TF_DIR\" $*"
    else
        terraform -chdir="$TF_DIR" "$@"
    fi
}

tf init -input=false

# Report each diagnostic with a file position as a reviewdog finding.
terraform -chdir="$TF_DIR" validate -json |
    jq -c --arg dir "$TF_DIR" '.diagnostics[] | select(.range) | {
        message: (.summary + ": " + (.detail // "")),
        severity: (if .severity == "error" then "ERROR" else "WARNING" end),
        location: {path: ($dir + "/" + .range.filename), range: {start: {line: .range.start.line, column: .range.start.column}}}
    }' |
    reviewdog -f=rdjsonl -name="$REVIEWDOG_NAME" ${REVIEWDOG_REPORTER:+-reporter="$REVIEWDOG_REPORTER"} -fail-level="$REVIEWDOG_FAIL_LEVEL"

tf plan -input=false
