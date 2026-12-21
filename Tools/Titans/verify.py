"""Cross-check counterfactual runs and the shader channel on the archived simulations."""
import csv
from itertools import product
from pathlib import Path
from statistics import mean
import sys

folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "Docs"
kinds = ["leviathan", "mother", "devourer", "ancient"]


def load(part, suffix):
    with (folder / f"titan-{part}-{suffix}.csv").open() as source:
        return list(csv.DictReader(source))


def check(ok, *info):
    if not ok:
        raise ValueError(info)


for suffix in ["06", "15", "22"]:
    results = load("response", suffix)
    replayed = sum(r["replayChecked"] == "true" for r in results)
    check(replayed == (320 if suffix == "06" else 384), suffix, replayed)
    print(suffix, len(results), "voyages", replayed, "replays")
    check(all(r['kind'] in kinds for r in results), "kind")
    for kind in kinds:
        group = [r for r in results if r["kind"] == kind]
        spawn = set(range(0, 361, 15))
        cue = -1
        if suffix != "06":
            if kind == "devourer":
                cue = 139
            elif kind == "ancient":
                cue = 76 if suffix == "15" else 53
        extra = set() if cue < 0 else {cue + i for i in [0, 9, 15, 18, 21, 30, 36, 45, 60]}
        expected = set(product(range(0, 360, 45), (0, 7), (-1, 1), spawn | extra))
        expected.update(product(range(0, 360, 45), (0, 7), (1,), (-1,)))
        for r in group:
            case = tuple(int(r[k]) for k in ["bearingDeg", "clockSeconds", "side", "delayTicks"])
            check(case in expected, case)
            expected.remove(case)
            delay = case[-1]
            check(int(r["firstCue"]) == cue, r)
            check(int(r["firstCommand"]) == (delay + 1 if delay >= 0 else -1), r)
            check(int(r["cueDelayTicks"]) == (delay - cue if delay in extra else -1), r)
            check((int(r["firstStrike"]) >= 0) == (int(r["exposedTicks"]) > 0), r)
            check(r["dead"] == "false" and 0 <= float(r["energy"]) <= 100, r)
            if kind == "mother":
                check(int(r["exposedTicks"]) == 0, r)
        check(not expected, kind, "missing scenarios")
        regular = [r for r in group if int(r["delayTicks"]) in spawn]
        exposures = [int(r["firstStrike"]) for r in group if r["delayTicks"] == "-1"]
        print(kind, "clean of 800", sum(r["firstStrike"] == "-1" for r in regular),
              "passive hits", sum(i >= 0 for i in exposures), min(exposures), max(exposures))
        if kind == "mother":
            print("mean gain", mean(float(r["passiveMotherGain"]) for r in group if r["delayTicks"] == "-1"))
        if extra:
            for offset in [18, 30, 36]:
                trials = [r for r in group if int(r["cueDelayTicks"]) == offset]
                clean = sum(r["firstStrike"] == "-1" for r in trials)
                print(kind, "cue +", offset, clean, "of", len(trials))
                if suffix == "22" and offset <= 30:
                    check(clean == 32, kind, offset)

for suffix in ["06", "07"]:
    rings = load("signals", suffix)
    check([r["kind"] for r in rings] == kinds, "ring sequence")
    for r in rings:
        if suffix == "07":
            check(r["redTicks"] == r["activeTicks"] and r["redWhileInactive"] == "0", r)
            if r["kind"] == "ancient":
                check(int(r["firstAtOrigin"]) > 132 and int(r["intervals"]) == 5, r)
        if r["kind"] == "ancient":
            print(suffix, "ancient", r)
