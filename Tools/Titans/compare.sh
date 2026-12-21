#!/bin/bash
# Keep the intermediate parameter study out of the game itself.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
echo "Titan QA $work"
for id in 06 15 22; do
  dir="$work/$id"
  mkdir "$dir"
  rev=648c947
  if [[ "$id" == 06 ]]; then rev=6e29c17; fi
  git archive "$rev" Core | tar -xf - -C "$dir"
  if [[ "$id" == 15 ]]; then
    python3 - "$dir/Core" <<'PY'
from pathlib import Path
import sys
core = Path(sys.argv[1])
p = core / "TitanSignals.swift"
p.write_text(p.read_text().replace("advanceNotice: Float = 2.2", "advanceNotice: Float = 1.5")
             .replace("waveHalfWidth: Float = 0.6", "waveHalfWidth: Float = ancientPeriod * 0.25"))
p = core / "Abyss.swift"
p.write_text(p.read_text().replace("cos((Float.pi * 0.5) * offset / Self.waveHalfWidth)",
                                     "cos(1.7 * offset)"))
PY
  fi
  swiftc -O -whole-module-optimization "$dir"/Core/*.swift Tools/Titans/Response/main.swift -o "$dir/trials"
  "$dir/trials" > "$work/titan-response-$id.csv"
  if [[ "$id" != 15 ]]; then
    if [[ "$id" == 06 ]]; then
      swiftc -O -whole-module-optimization -D LEGACY_RING "$dir"/Core/*.swift Tools/Titans/main.swift -o "$dir/ring"
      ring=06
    else
      swiftc -O -whole-module-optimization "$dir"/Core/*.swift Tools/Titans/main.swift -o "$dir/ring"
      ring=07
    fi
    "$dir/ring" > "$work/titan-signals-$ring.csv"
  fi
done
python3 Tools/Titans/verify.py "$work"
