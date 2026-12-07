#!/bin/bash
# Run the tools in a throwaway podman container, for machines without Node or xmllint.
#   bash tools/podman.sh build cv.json > cv.xml
#   bash tools/podman.sh validate cv.xml
#   bash tools/podman.sh check cv.xml [--json] [--lang=en]    (sends the file to a European Commission server)
#   bash tools/podman.sh extract europass-cv.pdf > cv.xml
# The repository and the current directory are mounted read-only: give input files as relative paths
# below the current directory. Results go to stdout.
# EUROPASS_IMAGE overrides the image (an Alpine-based Node 20 or later).
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
image=${EUROPASS_IMAGE:-docker.io/library/node:20-alpine}

usage() {
  echo "usage: bash tools/podman.sh build|validate|check|extract <args>" >&2
  exit 2
}

# run <network> <command...>
run() {
  network=$1
  shift
  exec podman run --rm --network="$network" --security-opt label=disable \
    -v "$repo:/repo:ro" -v "$PWD:/work:ro" -w /work "$image" "$@"
}

[ $# -ge 1 ] || usage
command=$1
shift
case $command in
  build) run none node /repo/tools/build-cv.mjs "$@" ;;
  extract) run none node /repo/tools/extract-xml.mjs "$@" ;;
  check) run private node /repo/tools/check-import.mjs "$@" ;;
  # The image has no xmllint: install it first, which needs the network.
  validate) run private sh -c 'apk add --no-cache -q libxml2-utils >&2 && exec sh /repo/tools/validate.sh "$@"' validate "$@" ;;
  *) usage ;;
esac
