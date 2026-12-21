"""Reproduce the 0.7 ascents with an observer only. Not a screenshot test."""
import csv
from pathlib import Path
import subprocess as sp
import tempfile

tool = Path(__file__).resolve().parent
repo = tool.parents[2]
columns = (
    "build,seed,startTick,steps,low,anyInFrame,anyUnmasked,clearOfVents,"
    "clearInFrame,clearUnmasked,nearestOutside,nearestHUD,nearestHero,"
    "nearestUnmasked,longestNearestHidden,energyText,energyTextBeforeFirstZero,"
    "meanNearestDistance"
)


def rows():
    with tempfile.TemporaryDirectory() as work:
        folder = Path(work)
        archive = sp.check_output(
            ["git", "archive", "648c947", "Core", "Tools/Survey"], cwd=repo)
        sp.run(["tar", "-xf", "-", "-C", folder], input=archive, check=True)
        survey = folder / "Tools/Survey"
        script = survey / "Return.swift"
        source = script.read_text()
        start = "  for target: Float"
        call = "      _ = w.step(Input"
        if source.count(start) != 1 or source.count(call) != 1:
            raise ValueError("Unexpected voyage loop")
        source = source.replace(
            start, "  var view = Visibility(w)\n  defer { view.report() }\n" + start)
        source = source.replace(call, "      view.sample(w, target: target)\n" + call)
        script.write_text(source)
        program = folder / "survey"
        sp.run(["swiftc", "-O", "-whole-module-optimization",
                *sorted((folder / "Core").glob("*.swift")),
                *sorted(survey.glob("*.swift")), tool / "Visibility.swift",
                "-o", program], check=True)
        result = sp.check_output([program, "12", "--return"], text=True)
    records = list(csv.reader(result.splitlines()))
    with (repo / "Docs/voyages-07.csv").open() as f:
        expected = [r for r in csv.DictReader(f) if r["mode"] == "return"]
    actual = [r for r in records[1:] if r[0] != "view"]
    if len(actual) != 36 or actual != [[r[k] for k in records[0]] for r in expected]:
        raise ValueError("Unexpected outcome of one or more simulated expeditions")
    with (repo / "Docs/ascents-07.csv").open() as f:
        ascents = list(csv.DictReader(f))
    measured = [nextrow[:2] + row[1:] for row, nextrow in zip(records, records[1:])
                if row[0] == "view"]
    if len(measured) != 34 or len(ascents) != 34:
        raise ValueError("Unexpected ascent count")
    for row, ref in zip(measured, ascents):
        view = dict(zip(columns.split(","), row, strict=True))
        if any(view[k] != ref[k] for k in view.keys() & ref.keys()):
            raise ValueError(f"Different ascent: {ref}")
        if sum(map(int, row[10:14])) != int(view["low"]):
            raise ValueError(f"Nonexclusive nearest categories: {view}")
    if sum(int(r[4]) for r in measured) != 10222:
        raise ValueError("Different energy profile")
    return measured


if __name__ == "__main__":
    data = rows()
    print(columns)
    for row in data:
        print(",".join(row))
