"""Measure the 0.8 renderer policy in isolation, using both sets of reference ascents."""
import csv
from pathlib import Path
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[2]
tool = root / "Tools/Budget"
header = ("build,seed,hz,arrival,frames,cold,builds,lodChanges,repeated,peakVisible,"
          "peakResidentBytes,peakHiddenBytes,poses,vertices,heroVertices,p95Vertices,maxVertices,"
          "initBytes,duplicateBytes,energy,hp")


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
    (survey / "Return.swift").write_text(source)
    sp.run(["swiftc", "-O", "-whole-module-optimization", *sorted((folder / "Core").glob("*.swift")),
            *sorted(survey.glob("*.swift")), tool / "Budget.swift", "-o", folder / "budget"], check=True)
    print(header)
    for start, label in [(2026, "guide-08"), (2140, "guide-independent-08")]:
        with (root / f"Docs/{label}.csv").open() as f:
            controls = {(r["build"], r["seed"]): r for r in csv.DictReader(f) if r["delaySteps"] == "-1"}
        data = sp.check_output([folder / "budget", "12", "--return", str(start)], text=True)
        seen = set()
        for row in csv.reader(data.splitlines()):
            if row[0] != "budget":
                continue
            key = tuple(row[1:4])
            ref = controls[key[:2]]
            if key in seen or [row[4], *row[-2:]] != [ref[x] for x in ["arrival", "energy", "hp"]]:
                raise ValueError(f"World diverged on {key}")
            seen.add(key)
            print(",".join(row[1:]))
        if len(controls) != 34 or seen != {(*key, hz) for key in controls for hz in ["60", "30"]}:
            raise ValueError("Missing controls")
