#!/usr/bin/sh

# Run validate-names (tomgrv/scripts) against the consumer's config.

set -eu

exec validate-names "${NAMES_CONFIG:-.github/names.conf}"
