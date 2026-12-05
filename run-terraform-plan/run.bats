# @format

# Tests run-terraform-plan/run.sh against stub tf and reviewdog.

setup() {
  SCRIPT="${BATS_TEST_DIRNAME}/run.sh"
  BIN="${BATS_TEST_TMPDIR}/bin"
  mkdir -p "$BIN"
  printf '#!/bin/sh\necho "tf $*" >&2\n[ "$3" = validate ] && echo "{\\"diagnostics\\":[{\\"severity\\":\\"error\\",\\"summary\\":\\"bad\\",\\"range\\":{\\"filename\\":\\"main.tf\\",\\"start\\":{\\"line\\":2,\\"column\\":1}}}]}"\nexit 0\n' >"$BIN/tf"
  printf '#!/bin/sh\necho "reviewdog $*" >&2\ncat\n' >"$BIN/reviewdog"
  chmod +x "$BIN"/*
  export PATH="$BIN:$PATH" TF_ROOT=infra REVIEWDOG_NAME=tfv REVIEWDOG_FAIL_LEVEL=error
}

@test "init, validate through reviewdog, plan, all via tf" {
  run sh "$SCRIPT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"tf -p infra init -input=false"* ]]
  [[ "$output" == *"tf -p infra validate -json"* ]]
  [[ "$output" == *"reviewdog -f=rdjsonl -name=tfv -fail-level=error"* ]]
  [[ "$output" == *"tf -p infra plan -input=false"* ]]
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
