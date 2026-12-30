# REA (Reverse Engineer Anything) in this repo

Set up the same way as the `2017-decomp` repo: pinned in `package.json`, locked in
`package-lock.json`, installed into the git-ignored `node_modules/`.

- REA: `rea-agents` 7.1.0 (https://github.com/morluto/rea)
- Node.js: 24.24.0 (pinned in `package.json`; REA needs 22.23.4+, 24.22.1+ or 26.12.1+)

## Setup

```bash
bash rea-setup.sh     # npm ci, then a self-check that inspects /usr/bin/true
```

## Use

```bash
./rea.sh doctor                     # readiness check
./rea.sh inspect-artifact FILE --json
./rea.sh --help                     # all commands
```

Native decompilers (Ghidra, Hopper, IDA, Binary Ninja, JADX, Kuna) are not installed.
Configure one through the variables listed by `./rea.sh doctor`. The sandbox cannot
download them, so deep decompilation needs a machine with open internet.

## Older checkout

The `rea/` git submodule and `bin/rea` wrapper from the first install are still in the
repo. The npm setup above is the one to use. Remove the submodule only after you confirm.

## Updating

Change the version in `package.json`, then run `npm install --save-exact rea-agents@<version>`
and `bash rea-setup.sh`.
