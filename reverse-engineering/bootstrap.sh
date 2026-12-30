#!/usr/bin/env bash
# Reproducible extraction of the Elixir 1.0.112 split APKs from the zip parts in the repo.
# Verifies the hashes recorded in reverse-engineering/elixir-1.0.112/REPORT.md, then extracts.
# Output goes to .tools/ (git-ignored). The blutter step is documented, not run here.
set -euo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
OUT="$REPO/.tools/splits"
mkdir -p "$OUT"
cd "$REPO"

cat "Elixir-1.0.112-split-apks (2).zip.001" "Elixir-1.0.112-split-apks (2).zip.002" > "$OUT/joined.zip"
python3 - "$OUT" <<'PY'
import sys, zipfile, hashlib
out = sys.argv[1]
z = zipfile.ZipFile(f"{out}/joined.zip")
assert z.testzip() is None, "zip CRC failed"
z.extract("Elixir-1.0.112-split-apks.zip", out)
zipfile.ZipFile(f"{out}/Elixir-1.0.112-split-apks.zip").extractall(f"{out}/apks")
EXPECT = {
    "base.apk": "d7335404fb0232ae47567863d9bcdc43169cf01e0fc336c55785fbef1cd34b1e",
    "split_config.arm64_v8a.apk": "1a2dc0e14cd727e390901535f1d6047705d21c6bdc0b0c76d7a07e7d48ec42d2",
}
for name, want in EXPECT.items():
    got = hashlib.sha256(open(f"{out}/apks/{name}", "rb").read()).hexdigest()
    assert got == want, f"{name}: sha256 {got} != {want}"
    print(f"ok {name}")
PY

python3 - "$OUT" <<'PY'
import sys, zipfile, hashlib
out = sys.argv[1]
z = zipfile.ZipFile(f"{out}/apks/split_config.arm64_v8a.apk")
z.extract("lib/arm64-v8a/libapp.so", f"{out}/native")
got = hashlib.sha256(open(f"{out}/native/lib/arm64-v8a/libapp.so", "rb").read()).hexdigest()
want = "03f14739912b14811a9d021b3fc015e413ddec4712fe1f3b81807908a79299b9"
assert got == want, f"libapp.so sha256 {got} != {want}"
print("ok libapp.so")
PY

echo "next (manual): blutter needs the Dart 3.9.2 VM built from github.com/dart-lang/sdk"
echo "  python3 blutter.py $OUT/native/lib/arm64-v8a <out_dir>   (see REPORT.md, round 2)"
