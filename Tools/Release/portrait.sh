#!/bin/bash
# Static camera. One real LowLevelMesh at a time. No game save or transactions.
set -euo pipefail
phone="$1"
bundle=it.cindrime.genesis
out=DerivedData/Checks
xcrun simctl install "$phone" DerivedData/Build/Products/Debug-iphonesimulator/Genesis.app
data=$(xcrun simctl get_app_container "$phone" "$bundle" data)
launch=$(xcrun simctl launch "$phone" "$bundle" --native-control portrait)
docs="$data/Documents"
for ((n=0;n<800;n++)); do
  if [[ -s "$docs/portrait.log" ]] && grep -Eq 'finished|error' "$docs/portrait.log"; then break; fi
  if (( n % 15 == 0 )); then
    if [[ -s "$docs/Portrait/poses.csv" ]]; then tail -1 "$docs/Portrait/poses.csv"; fi
    python3 Tools/Release/crash.py "$HOME/Library/Logs/DiagnosticReports" "${launch##* }" > "$out/termination.txt"
    if grep -q '^Exception' "$out/termination.txt"; then break; fi
  fi
  sleep 1
done
if [[ -d "$docs/Portrait" ]]; then cp -R "$docs/Portrait" "$out/"; fi
cp "$docs/portrait.log" "$out/"
cat "$out/portrait.log"
grep -q finished "$out/portrait.log"
python3 - <<'PY'
import csv
from pathlib import Path
folder = Path('DerivedData/Checks/Portrait')
rows = list(csv.DictReader((folder / 'poses.csv').open()))
assert len(rows) == 352
assert {int(row['stage']) for row in rows} == set(range(4))
assert {int(row['rank']) for row in rows} == set(range(10))
for i, row in enumerate(rows):
    assert i == int(row['frame']) and int(row['vertices']) > 0
    assert (folder / f'{i:04d}.jpg').stat().st_size > 0
print('352 RealityKit exposures, 9 mutations and 4 stages')
PY
