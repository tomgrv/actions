# @format

# Tests run-terraform-plan/run.sh against stub terraform, sops and reviewdog.

setup() {
  SCRIPT="${BATS_TEST_DIRNAME}/run.sh"
  BIN="${BATS_TEST_TMPDIR}/bin"
  mkdir -p "$BIN"
  printf '#!/bin/sh\necho "terraform $*" >&2\n[ "$2" = validate ] && echo "{\\"diagnostics\\":[{\\"severity\\":\\"error\\",\\"summary\\":\\"bad\\",\\"range\\":{\\"filename\\":\\"main.tf\\",\\"start\\":{\\"line\\":2,\\"column\\":1}}}]}"\nexit 0\n' >"$BIN/terraform"
  printf '#!/bin/sh\necho "sops $*" >&2\nshift 2; sh -c "$1"\n' >"$BIN/sops"
  printf '#!/bin/sh\necho "reviewdog $*" >&2\ncat\n' >"$BIN/reviewdog"
  chmod +x "$BIN"/*
  export PATH="$BIN:$PATH" TF_ROOT=infra REVIEWDOG_NAME=tfv REVIEWDOG_FAIL_LEVEL=error
  export SECRETS_FILE="${BATS_TEST_TMPDIR}/none.env"
}

@test "without a secrets file: init, validate through reviewdog, plan" {
  run sh "$SCRIPT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"terraform -chdir=infra init -input=false"* ]]
  [[ "$output" == *"reviewdog -f=rdjsonl -name=tfv -fail-level=error"* ]]
  [[ "$output" == *"terraform -chdir=infra plan -input=false"* ]]
  [[ "$output" != *"sops"* ]]
}

@test "with a secrets file: init and plan run under sops exec-env" {
  touch "$SECRETS_FILE"
  run sh "$SCRIPT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"sops exec-env $SECRETS_FILE terraform -chdir=\"\$TF_ROOT\" init -input=false"* ]]
  [[ "$output" == *"sops exec-env $SECRETS_FILE terraform -chdir=\"\$TF_ROOT\" plan -input=false"* ]]
}

@test "the reporter is passed when set" {
  REVIEWDOG_REPORTER=github-check run sh "$SCRIPT"
  [[ "$output" == *"-reporter=github-check"* ]]
}

@test "a reviewdog failure stops before plan" {
  printf '#!/bin/sh\ncat >/dev/null; exit 1\n' >"$BIN/reviewdog"
  run sh "$SCRIPT"
  [ "$status" -ne 0 ]
  [[ "$output" != *"plan -input=false"* ]]
}
