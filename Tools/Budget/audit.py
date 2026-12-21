"""Recompute the evidence in TEST_RESULTS.md without Xcode or Swift."""
import csv
from pathlib import Path
from statistics import median

docs = Path(__file__).resolve().parents[2] / "Docs"


def read(name, keys):
    records = {}
    with (docs / name).open() as source:
        for r in csv.DictReader(source):
            key = tuple(r[k] for k in keys)
            if key in records:
                raise ValueError(f"{name} duplicate {key}")
            records[key] = r
    return records


def require(ok, label):
    if not ok:
        raise ValueError(label)


times = read("pose-09.csv", ["revision", "pair", "operation"])
operations = {"encode", "decode", "worldStep", "buildFull", "hatchling", "frenzyNear",
              "frenzyFar", "apex", "seedGuide", "ancestor", "galleryMesh"}
require(len(times) == 2 * 6 * len(operations), "timings")
for name in sorted(operations):
    pairs = [[times[sha, str(i), name] for i in range(1, 7)] for sha in ["155202c", "c1a6aae"]]
    signatures = set()
    for series in pairs:
        for r in series:
            require(0 < int(r["medianNanoseconds"]) <= int(r["p95Nanoseconds"]), name)
            signatures.add((r["samples"], r["vertices"], r["checksum"]))
    require(len(signatures) == 1, name)
    medians = [[int(r["medianNanoseconds"]) for r in series] for series in pairs]
    before, after = map(median, medians)
    p95 = [median(int(r["p95Nanoseconds"]) for r in series) for series in pairs]
    wins = sum(a > b for a, b in zip(*medians))
    print(name, "median ns", before, after, "p95 ns", *p95, "faster pairs", wins)

keys = ["build", "seed", "hz"]
original = read("geometry-08.csv", keys)
trials = read("retention-09.csv", keys + ["seconds"])
ages = ["0.25", "0.5", "1.0", "2.0", "4.0"]
require(len(original) == 136 and len(trials) == 680, "cohort size")
for rate in ("60", "30"):
    rows = {k: v for k, v in original.items() if k[-1] == rate}
    require(len(rows) == 68, rate)
    for age in ages:
        for k, base in rows.items():
            r = trials[(*k, age)]
            for field in ("arrival", "frames", "cold", "peakVisible", "heroVertices", "energy", "hp"):
                require(r[field] == base[field], (k, age, field))
            require(int(r["builds"]) >= int(base["builds"]), (k, age, "builds"))
            require(int(r["peakHiddenBytes"]) <= int(base["peakHiddenBytes"]), (k, age, "hidden"))
            require(int(r["peakResidentBytes"]) <= int(base["peakResidentBytes"]), (k, age, "retained"))
        current = [trials[(*k, age)] for k in rows]
        print(rate, age, "hidden", max(int(r["peakHiddenBytes"]) for r in current),
              "retained", max(int(r["peakResidentBytes"]) for r in current),
              "builds", sum(int(r["builds"]) for r in current))
print("All CPU samples and retention trials accounted for.")
