"""Audit the recorded two cohorts without requiring an Apple SDK or running the game."""
import csv
from collections import defaultdict
from pathlib import Path
from statistics import mean

docs = Path(__file__).resolve().parents[2] / "Docs"


def require(condition, label):
    if not condition:
        raise ValueError(label)


def load(name):
    with (docs / name).open() as source:
        return list(csv.DictReader(source))


def compare(file, start):
    cases = defaultdict(dict)
    for row in load(file):
        key = (int(row["build"]), int(row["seed"]))
        require(key[0] in range(3) and key[1] in range(start, start + 12), key)
        lag = int(row["delaySteps"])
        require(lag not in cases[key], (key, lag, "duplicate"))
        cases[key][lag] = row
        require(0 < float(row["hp"]) <= 100 and 0 <= float(row["energy"]) <= 100, row)
        require(row["status"] == "returned", row)
        require((int(row["firstGuide"]) < 0) == (int(row["visibleSteps"]) == 0), row)
        require((int(row["firstEmpty"]) < 0) == (int(row["emptySteps"]) == 0), row)
        require(0 <= int(row["guidedSteps"]) <= int(row["visibleSteps"]) <= 771, row)
        require(int(row["endTick"]) >= int(row["arrival"]), row)
        if row["end"] == "alive":
            require(row["endTick"] == "36000", row)
        if lag == -1:
            require(row["guidedSteps"] == "0", row)
        elif lag == 0:
            require(row["guidedSteps"] == row["visibleSteps"], row)
    require(len(cases) == 34, file)
    for key, group in cases.items():
        require(set(group) == {-1, 0, 18, 36}, key)
        require(len({r["arrival"] for r in group.values()}) == 1, key)
        require(len({r["firstGuide"] for r in group.values()}) == 1, key)
        if group[-1]["firstGuide"] == "-1":
            require(len({tuple(v for k, v in r.items() if k != "delaySteps")
                         for r in group.values()}) == 1, key)
    for lag in [-1, 0, 18, 36]:
        rows = [r[lag] for r in cases.values()]
        print(start, lag, sum(int(r["emptySteps"]) > 0 for r in rows),
              sum(int(r["emptySteps"]) for r in rows), sum(int(r["feeds"]) for r in rows),
              *[round(mean(float(r[k]) for r in rows), 2) for k in ("energy", "hp")],
              sum(r["end"] == "alive" for r in rows))
    return cases


if __name__ == "__main__":
    first = compare("guide-08.csv", 2026)
    second = compare("guide-independent-08.csv", 2140)
    for row in load("ascents-07.csv"):
        key = int(row["build"]), int(row["seed"])
        r = first[key][-1]
        require(r["energy"] == row["finalEnergy"] and r["hp"] == row["finalHP"], key)
        require(r["emptySteps"] == row["empty"] and r["feeds"] == row["feeds"], key)
        require(int(r["arrival"]) == int(row["startTick"]) + int(row["steps"]), key)
    for group in (first, second):
        for lag in [0, 18, 36]:
            require(all(float(r[lag]["energy"]) >= 15 for r in group.values()), lag)
    for wound in load("guide-damage-2145.csv"):
        case = second[0, 2145][int(wound["delaySteps"])]
        require(0 <= int(case["arrival"]) - int(wound["tick"]) < 771, wound)
        require(float(wound["hpLost"]) > 0, wound)
