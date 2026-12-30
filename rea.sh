#!/usr/bin/env bash
# Run REA from this repo with the pinned Node runtime (run rea-setup.sh first).
REPO=$(cd "$(dirname "$0")" && pwd)
export PATH="$REPO/node_modules/.bin:$PATH"
exec rea "$@"
