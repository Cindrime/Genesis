"""Cross-check the CSV transcript, trace and deterministic steering expectations."""
import csv
from pathlib import Path
from statistics import median
import sys

folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "Docs"
with (folder / "fin-trials.csv").open() as source:
    trials = list(csv.DictReader(source))
with (folder / "fin-paths.csv").open() as source:
    trace = list(csv.DictReader(source))
for path in ("Getto", "Vela"):
    group = [r for r in trials if r["path"] == path]
    track = [r for r in trace if r["path"] == path]
    assert len(group) == 48
    assert {(int(r["headingDegrees"]), int(r["side"])) for r in group} == {
        (a, s) for a in range(0, 360, 15) for s in (-1, 1)
    }
    assert [int(r["tick"]) for r in track] == list(range(85))
    ref = next(r for r in group if r["headingDegrees"] == "0" and r["side"] == "1")
    assert float(ref["advanceAt20"]) == -float(track[20]["dashY"])
    step = 36 + int(ref["turnSteps"])
    assert abs(float(ref["drift"]) - (float(track[36]["turnY"]) - float(track[step]["turnY"]))) < 1e-5
    for row in group:
        assert float(row["advanceAt20"]) > 0
        assert float(row["energyUsed20"]) >= 20
        assert 0 < int(row["turnSteps"]) <= 48
    print(path, {key: round(median(float(r[key]) for r in group), 4)
                 for key in ["advanceAt20", "peakSpeed20", "energyUsed20", "turnSteps", "drift"]})
assert len(trials) == 96 and len(trace) == 170
