# @format

# Tests setup-sops/run.sh: install sops and expose its directory to later steps.

setup() {
  SCRIPT="${BATS_TEST_DIRNAME}/run.sh"
  STUB_BIN="$(mktemp -d)"
  export PATH="${STUB_BIN}:${PATH}" GITHUB_PATH="${STUB_BIN}/github_path" STUB_BIN
  printf '#!/bin/sh\necho "dir=%s/bin"\n' "${STUB_BIN}" > "${STUB_BIN}/zz-bindir"
  printf '#!/bin/sh\nexit ${SETUP_SOPS_EXIT:-0}\n' > "${STUB_BIN}/setup-sops"
  chmod +x "${STUB_BIN}/zz-bindir" "${STUB_BIN}/setup-sops"
}

teardown() {
  rm -rf "${STUB_BIN}"
}

@test "adds the install directory to GITHUB_PATH" {
  run sh "$SCRIPT"
  [ "$status" -eq 0 ]
  grep -qxF "${STUB_BIN}/bin" "${GITHUB_PATH}"
}

@test "fails and leaves PATH alone when sops cannot be installed" {
  SETUP_SOPS_EXIT=1 run sh "$SCRIPT"
  [ "$status" -ne 0 ]
  [ ! -e "${GITHUB_PATH}" ]
}
