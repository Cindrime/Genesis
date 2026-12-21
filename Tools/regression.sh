#!/bin/bash
# Keep the relatively long cross-product and ecology replays separate from XCTest.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Genesis QA  $work"
for test in Hatch Survey Morphology Molts; do
  swiftc -O -whole-module-optimization Core/*.swift Tools/"$test"/*.swift -o "$work/$test"
done
"$work/Hatch" > "$work/hatch.csv"
"$work/Survey" 12 > "$work/apex.csv"
"$work/Survey" 12 --return > "$work/return.csv"
"$work/Survey" 12 --endless > "$work/endless.csv"
"$work/Morphology" > "$work/morphology.csv"
"$work/Molts" > "$work/molts.csv"
python3 Tools/validate.py "$work"
