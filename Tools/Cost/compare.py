"""Summarize repeated samples. One input per host/load condition."""
import csv
from collections import defaultdict
from pathlib import Path
import statistics
import sys


def analyze(filename):
    groups = defaultdict(list)
    with Path(filename).open() as source:
        for row in csv.DictReader(source):
            groups[row["operation"]].append({k: int(v) for k, v in row.items() if k != "operation"})
    required = {"encode", "decode", "worldStep", "buildFull", "hatchling", "frenzyFar", "frenzyNear", "apex"}
    if "seedGuide" in groups:
        required.update(["seedGuide", "ancestor", "galleryMesh"])
    if set(groups) != required:
        raise ValueError(f"{filename} incomplete data")
    print(filename, "median range / median of medians / largest p95 in microseconds")
    for name, results in groups.items():
        if sorted(r["run"] for r in results) != [1, 2, 3]:
            raise ValueError(f"{name} incomplete runs")
        for field in ("checksum", "vertices", "samples"):
            if len({r[field] for r in results}) != 1:
                raise ValueError(f"{name} changed {field}")
        values = [r["medianNanoseconds"] / 1000 for r in results]
        tails = [r["p95Nanoseconds"] / 1000 for r in results]
        if any(m <= 0 or m > p for m, p in zip(values, tails)):
            raise ValueError(f"{name} invalid timing")
        print(f"{name:12} {min(values):8.1f}–{max(values):8.1f}  {statistics.median(values):8.1f}  {max(tails):8.1f}")
    return {name: rows[0]["checksum"] for name, rows in groups.items()}


if __name__ == "__main__":
    signatures = [analyze(path) for path in sys.argv[1:]]
    if not signatures or any(s != signatures[0] for s in signatures):
        raise SystemExit("Supply comparable captures of the same operations on the same host.")
