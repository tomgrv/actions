# @format

# Tests split-package/run.sh: Split a monorepo package to a separate repository.

setup() {
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/.." && pwd)"
  SCRIPT="${REPO_ROOT}/split-package/run.sh"
  TEMP_DIRS=""
}

teardown() {
  for temp_dir in ${TEMP_DIRS}; do
    rm -rf "${temp_dir}"
  done
}

run_split() {
  (
    export PACKAGE_DIR="${1:?}"
    repository="${2:?}"
    export REPO_ORG="${repository%%/*}"
    export REPO_NAME="${repository#*/}"
    export GIT_USER_NAME="${3:-Test Bot}"
    export GIT_USER_EMAIL="${4:-bot@example.com}"
    sh "$SCRIPT" 2>/dev/null
  )
}

@test "requires package-path parameter" {
  run run_split "" "org/repo"
  [ "$status" -ne 0 ]
}

@test "requires repository parameter" {
  run run_split "packages/my-package" ""
  [ "$status" -ne 0 ]
}

@test "validates package-path exists" {
  run run_split "nonexistent/path" "org/repo"
  [ "$status" -ne 0 ]
}

@test "validates package-path contains package.json or composer.json" {
  # A fresh mktemp dir, not the shared /tmp itself: /tmp can accumulate a
  # stray package.json from earlier steps on a CI runner, which made this
  # "no manifest" fixture non-hermetic.
  empty_dir="$(mktemp -d "${REPO_ROOT}/split-package-test.XXXXXX")"
  TEMP_DIRS="${TEMP_DIRS} ${empty_dir}"
  run run_split "${empty_dir#${REPO_ROOT}/}" "org/repo"
  [ "$status" -ne 0 ]
}

@test "outputs split_commit_hash when successful" {
  skip "requires full git setup and external repository"
  run run_split "packages/core" "org/repo-core"
  [ "$status" -eq 0 ]
  echo "$output" | grep -q "^split_commit_hash="
}

@test "splits with git subtree when splitsh-lite is absent" {
  work="$(mktemp -d)"
  TEMP_DIRS="${TEMP_DIRS} ${work}"
  export GIT_CONFIG_GLOBAL="${work}/gitconfig"
  git config --global user.name t
  git config --global user.email t@example.com
  git config --global url."${work}/origin.git".insteadOf https://github.com/org/repo
  git init -q --bare "${work}/origin.git"
  git init -q "${work}/mono"
  cd "${work}/mono"
  git remote add origin https://github.com/org/mono.git
  mkdir -p packages/core
  echo '{}' >packages/core/package.json
  git add -A
  git commit -qm init
  SPLIT_BIN=/nonexistent run run_split packages/core org/repo
  [ "$status" -eq 0 ]
  sha="$(git subtree split --prefix=packages/core 2>/dev/null)"
  echo "$output" | grep -qx "split-sha=${sha}"
}
