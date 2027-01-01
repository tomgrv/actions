#!/usr/bin/sh

# Install sops with the setup-sops script (tomgrv/scripts, put on PATH by this
# action's setup-scripts step) and keep its directory on PATH for later steps.

set -eu

# zz-bindir may pick ~/.local/bin, which later steps do not have on PATH.
eval "$(zz-bindir)"
setup-sops
echo "${dir}" >> "${GITHUB_PATH}"
