# @format

# Tests validate-names/run.sh: delegates to the validate-names script with the configured path.

setup() {
  SCRIPT="${BATS_TEST_DIRNAME}/run.sh"
  BIN=$(mktemp -d)
  printf '#!/bin/sh\necho "args:$*"\nexit "${STUB_RC:-0}"\n' >"$BIN/validate-names"
  chmod +x "$BIN/validate-names"
  export PATH="$BIN:$PATH"
}

@test "defaults to .github/names.conf" {
  run sh "$SCRIPT"
  [ "$status" -eq 0 ]
  [ "$output" = "args:.github/names.conf" ]
}

@test "passes the configured path" {
  NAMES_CONFIG=ci/n.conf run sh "$SCRIPT"
  [ "$output" = "args:ci/n.conf" ]
}

@test "propagates a failure" {
  STUB_RC=1 run sh "$SCRIPT"
  [ "$status" -eq 1 ]
}
