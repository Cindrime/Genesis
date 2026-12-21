"""Validate the archived mantle, strike and expedition samples without fixing the winners."""
import csv
from collections import Counter
import math
from pathlib import Path
import sys

folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "Docs"


def read(stem):
    with (folder / (stem + ".csv")).open() as source:
        return list(csv.DictReader(source))


def check(condition, name):
    if not condition:
        raise ValueError(f"Unexpected observations in {name}")


for name in ["contact-05", "contact-first", "contact-06", "holdout-05", "holdout-06"]:
    rows = read(name)
    start = 4026 if "holdout" in name else 2026
    expect = {(d, start + i) for d in [0, 48, 90, 132, 174] for i in range(12)}
    check(len(rows) == 60 and {(int(r["depth"]), int(r["seed"])) for r in rows} == expect, name)
    for r in rows:
        any_hit, deep, multiple, streak = (int(r[k]) for k in
            ["contactTicks", "deepTicks", "multipleTicks", "longestDeep"])
        check(0 <= streak <= deep <= any_hit <= 1800 and 0 <= multiple <= any_hit, name)
        minimum, end = float(r["minRatio"]), float(r["endRatio"])
        check(0 <= minimum <= end and math.isfinite(end), name)
        check((minimum < 0.75) == bool(deep) == bool(streak), name)
        check((minimum < 1) == bool(any_hit), name)
    print(name, *(sum(int(r[k]) for r in rows) for k in ["contactTicks", "deepTicks", "multipleTicks"]))
    if name.endswith("-06"):
        check(all(int(r["deepTicks"]) == 0 for r in rows), name)

for name in ["dodge-wide", "dodge-06"]:
    rows = read(name)
    keys = {(r["mode"], int(r["delayTicks"])) for r in rows}
    check(len(rows) == 68 and keys == {(m, i) for m in ["dash", "swim"] for i in range(34)}, name)
    for r in rows:
        tick = int(r["delayTicks"])
        saved = int(r["unhurt"])
        dash = r["mode"] == "dash" and tick < 33
        check(int(r["trials"]) == 48 and int(r["dashed"]) == 48 * int(dash), name)
        check(0 <= saved <= 48 and (tick < 33 or not saved), name)
        if name == "dodge-06" and dash:
            check(saved == 48, name)
    print(name, sum(int(r["unhurt"]) for r in rows), "unhurt of", len(rows) * 48)

for name in ["voyages-04-05", "contact-first-voyages", "voyages-first", "voyages-wide", "voyages-06"]:
    rows = [r for r in read(name) if r.get("version", "0.5") == "0.5"]
    for mode in (["endless"] if name.startswith("contact") else ["apex", "return", "endless"]):
        group = [r for r in rows if r.get("mode", "endless") == mode]
        check(len(group) == 36 and {(int(r["build"]), int(r["seed"])) for r in group} ==
              {(b, i) for b in range(3) for i in range(2026, 2038)}, name)
        if mode == "endless":
            for r in group:
                check(r["status"] in ["survived", "lost"], name)
                if r["status"] == "survived":
                    check(int(r["ticks"]) == 36000, name)
                check("lastHit" not in r or bool(r["lastHit"]) == (r["status"] == "lost"), name)
        print(name, mode, dict(Counter(r["status"] for r in group)))

independent = read("expeditions-6026")
check(len(independent) == 108, "expeditions-6026")
for rev in ["95cadd3", "2e2f7fd", "37f7859"]:
    group = [r for r in independent if r["commit"] == rev]
    check({(int(r["build"]), int(r["seed"])) for r in group} ==
          {(b, i) for b in range(3) for i in range(6026, 6038)}, rev)
    for r in group:
        check(r["status"] in ["survived", "lost"], rev)
        if r["status"] == "survived":
            check(int(r["ticks"]) == 36000 and int(r["restores"]) > 0, rev)
        if rev != "95cadd3":
            check(bool(r["lastHit"]) == (r["status"] == "lost"), rev)
    print(rev, "survivors by strategy",
          [sum(r["status"] == "survived" and int(r["build"]) == b for r in group) for b in range(3)])

inertia = read("inertia-06")
cases = {(float(r["distance"]), float(r["initialSpeed"]), r["mode"]) for r in inertia}
check(len(inertia) == 45 and cases == {
    (d, v, m) for d in [1.6, 2.6, 3.4] for v in [-3, -1.5, 0, 1.5, 3]
    for m in ["drift", "swim", "dash"]}, "inertia")
for r in inertia:
    check(int(r["trials"]) == 48 and 0 <= int(r["unhurt"]) <= 48, "inertia")
    if float(r["distance"]) == 2.6 and float(r["initialSpeed"]) == 0:
        ref = next(x for x in read("dodge-06") if x["delayTicks"] ==
                   ("33" if r["mode"] == "drift" else "18") and
                   x["mode"] == ("dash" if r["mode"] == "dash" else "swim"))
        check(ref["unhurt"] == r["unhurt"], "baseline response")
print("Checked 2160 additional inertia trials")
