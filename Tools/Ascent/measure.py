"""Measure reserve warnings and opportunities in canonical survey runs, without changing inputs."""
import csv
from pathlib import Path
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[2]
with tempfile.TemporaryDirectory() as work:
    folder = Path(work)
    # Extract the measured revision independently of later work on the app.
    archive = sp.check_output(["git", "archive", "648c947", "Core", "Tools/Survey"], cwd=root)
    sp.run(["tar", "-xf", "-", "-C", folder], input=archive, check=True)
    code = folder / "Tools/Survey"
    source = (code / "Return.swift").read_text()
    source = source.replace("let origin = w.player.pos", """let origin = w.player.pos
    var critical = 0, visible = 0, safe = 0, exhausted = 0
    var firstLow = -1, firstEmpty = -1, steps = 0, collected = 0
    let startEnergy = w.player.energy
    let startHP = w.player.hp
    let startTick = w.tick
    defer {
      if target == 0 {
        print("reserve,\\(startTick),\\(startEnergy),\\(startHP),\\(steps),\\(critical),\\(visible),\\(safe),\\(exhausted),\\(firstLow),\\(firstEmpty),\\(collected),\\(w.player.energy),\\(w.player.hp)")
      }
    }""")
    source = source.replace("      _ = w.step(Input", """      if target == 0 {
        steps += 1
        if a.energy < 15 {
          critical += 1
          if firstLow < 0 { firstLow = step }
          if a.energy == 0 {
            exhausted += 1
            if firstEmpty < 0 { firstEmpty = step }
          }
          let near = w.food.filter { ($0 - a.pos).length < w.ocean.sight(for: a.dna) }
          if !near.isEmpty { visible += 1 }
          let margin = World.ventRadius + 0.25
          if near.contains(where: { point in
            !World.vents.contains(where: { Spine.gapSquared($0, a.pos, point) < margin * margin })
          }) { safe += 1 }
        }
      }
      let events = w.step(Input""")
    source = source.replace("if w.dead || w.homecoming", """if events.contains(.feed) { collected += 1 }
      if w.dead || w.homecoming""")
    if any(source.count(key) != 1 for key in ["var critical =", "steps += 1", "collected += 1"]):
        raise ValueError("Probe injection failed")
    (folder / "Return.swift").write_text(source)
    sp.run(["swiftc", "-O", "-whole-module-optimization", *sorted((folder / "Core").glob("*.swift")),
            code / "main.swift", code / "Endless.swift", folder / "Return.swift",
            "-o", folder / "survey"], check=True)
    records = list(csv.reader(sp.check_output([folder / "survey", "12", "--return"], text=True).splitlines()))
    expected = [r for r in csv.DictReader((root / "Docs/voyages-07.csv").open()) if r["mode"] == "return"]
    actual = [r for r in records[1:] if r[0] != "reserve"]
    if len(actual) != 36 or len(expected) != 36 or len(records) != 71 or any([ref[k] for k in records[0]] != row for row, ref in zip(actual, expected)):
        raise ValueError("Reference outcomes changed")
    print("build,seed,startTick,energyAtStart,hpAtStart,steps,low,visible,clearOfVents,empty,firstLow,firstEmpty,feeds,finalEnergy,finalHP,status")
    for row, outcome in zip(records, records[1:]):
        if row[0] == "reserve":
            print(",".join(outcome[:2] + row[1:] + [outcome[-1]]))
