"""Measure the 0.8 renderer policy in isolation, using both sets of reference ascents."""
import csv
from pathlib import Path
import subprocess as sp
import tempfile
import sys

trim = '--retention' in sys.argv
uploads = '--uploads' in sys.argv
if uploads and trim:
    sys.exit('Choose a single policy')

root = Path(__file__).resolve().parents[2]
tool = root / "Tools/Budget"
header = ("build,seed,hz,arrival,frames,cold,builds,lodChanges,repeated,peakVisible,"
          "peakResidentBytes,peakHiddenBytes,poses,vertices,heroVertices,p95Vertices,maxVertices,"
          "initBytes,duplicateBytes,energy,hp")


if uploads:
    header = "build,seed,hz,arrival,frames,skinSourceBytes,plumeCapacityBytes,oneSourceBytes,threeSourceBytes,energy,hp"


def patch(source, old, new):
    if source.count(old) != 1:
        raise ValueError(f"Missing unique insertion point {old}")
    return source.replace(old, new)


with tempfile.TemporaryDirectory() as work:
    folder = Path(work)
    # This fixture stays fixed so the comparison survives changes to the game.
    archive = sp.check_output(["git", "archive", "176c447", "Core", "Tools/Survey"], cwd=root)
    sp.run(["tar", "-xf", "-"], cwd=folder, input=archive, check=True)
    survey = folder / "Tools/Survey"
    main = (survey / "main.swift").read_text()
    main = patch(main, "2026 + seed", "Int(CommandLine.arguments[3])! + seed")
    main = patch(main, "try voyage(&w)", "try voyage(&w, index, Int(CommandLine.arguments[3])! + seed)")
    (survey / "main.swift").write_text(main)
    source = (survey / "Return.swift").read_text()
    source = patch(source, "inout World)", "inout World, _ build: Int, _ seed: Int)")
    source = patch(source, "var observed = 0", "var observed = 0, hi = Budget(high: true), eco = Budget(high: false)")
    source = patch(source, "if w.dead || w.homecoming", """if target == 0 {
        hi.draw(w, step: step)
        eco.draw(w, step: step)
        if w.homecoming != nil {
          hi.report(w, build: build, seed: seed)
          eco.report(w, build: build, seed: seed)
        }
      }
      if w.dead || w.homecoming""")
    if uploads:
        source = patch(source, "hi = Budget(high: true), eco = Budget(high: false)",
                       "hi = Budget(high: true, lifetime: 1), eco = Budget(high: false, lifetime: 1)")
    if trim:
        source = patch(source, "var observed = 0, hi = Budget(high: true), eco = Budget(high: false)",
                       """var observed = 0
    let ages: [Float] = [0.25, 0.5, 1, 2, 4]
    var budgets: [Budget] = ages.flatMap { age -> [Budget] in
      [Budget(high: true, lifetime: age), Budget(high: false, lifetime: age)]
    }""")
        source = patch(source, """hi.draw(w, step: step)
        eco.draw(w, step: step)""", "for i in budgets.indices { budgets[i].draw(w, step: step) }")
        source = patch(source, """hi.report(w, build: build, seed: seed)
          eco.report(w, build: build, seed: seed)""",
                       "for b in budgets { b.report(w, build: build, seed: seed) }")
    (survey / "Return.swift").write_text(source)
    sp.run(["swiftc", "-O", "-whole-module-optimization", *(["-DUPLOADS"] if uploads else []), *sorted((folder / "Core").glob("*.swift")),
            *sorted(survey.glob("*.swift")), tool / "Budget.swift", root / "Core/SkinWindow.swift", "-o", folder / "budget"], check=True)
    print(("seconds," if trim else "") + header)
    for start, label in [(2026, "guide-08"), (2140, "guide-independent-08")]:
        with (root / f"Docs/{label}.csv").open() as f:
            controls = {(r["build"], r["seed"]): r for r in csv.DictReader(f) if r["delaySteps"] == "-1"}
        data = sp.check_output([folder / "budget", "12", "--return", str(start)], text=True)
        seen = set()
        for row in csv.reader(data.splitlines()):
            if row[0] != ("trim" if trim else "budget"):
                continue
            age = row.pop(1) if trim else ""
            key = tuple(row[1:4]) + (age,)
            ref = controls[key[:2]]
            if key in seen or [row[4], *row[-2:]] != [ref[x] for x in ["arrival", "energy", "hp"]]:
                raise ValueError(f"World diverged on {key}")
            seen.add(key)
            print((age + "," if trim else "") + ",".join(row[1:]))
        ages = ["0.25", "0.5", "1.0", "2.0", "4.0"] if trim else [""]
        if len(controls) != 34 or seen != {(*key, hz, age) for key in controls for hz in ["60", "30"] for age in ages}:
            raise ValueError("Missing controls")
