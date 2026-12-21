#!/bin/bash
# Replay identical, previously unused voyages from immutable snapshots.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
echo "Holdout  $work"
for rev in 95cadd3 2e2f7fd 37f7859; do
  tree="$work/$rev"
  mkdir "$tree"
  git archive "$rev" Core Tools/Survey | tar -xf - -C "$tree"
  python3 - "$tree/Tools/Survey/main.swift" <<'PY'
from pathlib import Path
import sys
source = Path(sys.argv[1])
text = source.read_text()
if text.count("2026") != 3:
    raise ValueError("Check seed expressions before replaying")
source.write_text(text.replace("2026", "6026"))
PY
  swiftc -O -whole-module-optimization "$tree"/Core/*.swift "$tree"/Tools/Survey/*.swift -o "$tree/survey"
  "$tree/survey" 12 --endless > "$work/$rev.csv" &
  jobs_list="${jobs_list:-} $!"
done
for pid in $jobs_list; do wait "$pid"; done
python3 - "$work" <<'PY'
from pathlib import Path
import csv, sys
root = Path(sys.argv[1])
with (root / 'expeditions-6026.csv').open('w') as result:
    with (root / '37f7859.csv').open() as f:
        writer = csv.DictWriter(result, ["commit"] + next(csv.reader(f)), lineterminator="\n")
    writer.writeheader()
    for rev in ['95cadd3', '2e2f7fd', '37f7859']:
        with (root / (rev + '.csv')).open() as source:
            rows = list(csv.DictReader(source))
        keys = {(int(r['build']), int(r['seed'])) for r in rows}
        if len(rows) != 36 or keys != {(b, s) for b in range(3) for s in range(6026, 6038)}:
            raise ValueError("Incomplete holdout " + rev)
        writer.writerows(dict(r, commit=rev) for r in rows)
        print(rev, sum(r["status"] == "survived" for r in rows), "of 36 survived")
PY
