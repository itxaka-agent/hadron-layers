#!/usr/bin/env bash
#
# Picks the layers a pull request has to build.
#
#   changed-layers.sh <layer>...   < list of changed files, one per line
#
# Prints a JSON array of layer names. A layer is picked when a file under its
# own directory changed. A change to docker-bake.hcl, publishing.yaml or the
# build workflow itself picks every layer, because each layer is built from
# those. Anything else (site/, updatecli.d/, the README) builds no layer.
#
# Only pull requests use this. Pushes to main and tags always build every layer.

set -euo pipefail

changed=$(cat)

picked=()
if grep -qE '^(docker-bake\.hcl|publishing\.yaml|\.github/workflows/(build\.yml|changed-layers\.sh))$' <<<"$changed"; then
  picked=("$@")
else
  for layer in "$@"; do
    if grep -qE "^${layer}/" <<<"$changed"; then
      picked+=("$layer")
    fi
  done
fi

if [ "${#picked[@]}" -eq 0 ]; then
  echo '[]'
else
  printf '%s\n' "${picked[@]}" | jq -R -s -c 'split("\n") | map(select(length > 0))'
fi
