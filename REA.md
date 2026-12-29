# REA (Reverse Engineer Anything) in this repo

REA is installed as a git submodule at `rea/` (source: https://github.com/morluto/rea)
and built from source. It needs Node.js 24.24.0 (see `rea/.nvmrc`).

## Setup (already done)

```bash
git submodule update --init --recursive rea
cd rea && npm ci --include=dev && npm run build:cached
```

## Use

```bash
# Use the Node 24 runtime if it is not the default `node`:
export REA_NODE=/path/to/node-v24.24.0/bin/node
./bin/rea doctor                 # readiness check
./bin/rea capabilities           # list providers and capabilities
./bin/rea --help                 # all commands
```

Optional analysis engines (Ghidra, Hopper, IDA, Binary Ninja, JADX, Kuna) are not
installed. Configure one via the environment variables listed by `./bin/rea doctor`.

To register REA with your coding agent (writes agent config files), run
`node rea/scripts/rea.mjs setup` from outside this project and follow the prompts.
See `rea/docs/getting-started/installation.md`.

## Updating

```bash
git submodule update --remote rea
cd rea && npm ci --include=dev && npm run build:cached
```
