#!/usr/bin/env bash
# REA (https://github.com/morluto/rea) ready to use in this repo.
#
#   bash rea-setup.sh        installs REA 7.1.0 and Node 24.24.0 into ./node_modules, then self-checks
#
# package.json and package-lock.json pin both versions. node_modules/ is git-ignored.
# Use REA with:  ./rea.sh <command>   (for example: ./rea.sh doctor)
set -euo pipefail

REPO=$(cd "$(dirname "$0")" && pwd)
cd "$REPO"

echo "== 1/2 install REA 7.1.0 + Node 24.24.0"
npm ci --no-audit --no-fund 2>&1 | grep -v EBADENGINE | tail -2

# the rea shim runs `node` from PATH; put the pinned runtime first
export PATH="$REPO/node_modules/.bin:$PATH"
node -v | grep -q '^v24\.24\.0$' || { echo "self-check failed: pinned Node is not active"; exit 1; }

echo "== 2/2 self-check"
rea --version | grep -q '^7\.1\.0$' || { echo "self-check failed: REA version"; exit 1; }
# REA analyses a real binary through its own pipeline
rea inspect-artifact /usr/bin/true --json | grep -q '"evidence_id"' \
  || { echo "self-check failed: inspect-artifact returned no evidence"; exit 1; }
echo "self-check passed: REA 7.1.0 on Node $(node -v) inspected a real binary"
