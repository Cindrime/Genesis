"""Combine the three Survey runs after a successful Tools/regression.sh."""
import csv
from pathlib import Path
import sys

source = Path(sys.argv[1])
with (source / "endless.csv").open() as f:
    fields = next(csv.reader(f))
writer = csv.DictWriter(sys.stdout, ["mode"] + fields, lineterminator="\n")
writer.writeheader()
for mode in ("apex", "return", "endless"):
    with (source / (mode + ".csv")).open() as f:
        writer.writerows(dict(r, mode=mode) for r in csv.DictReader(f))
