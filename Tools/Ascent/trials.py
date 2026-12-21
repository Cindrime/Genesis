"""Reproduce the canonical ascents, delayed guidance trials and simulator input."""
import csv
from pathlib import Path
import subprocess as sp
import sys
import tempfile

root = Path(__file__).resolve().parents[2]
output = Path(sys.argv[1]).resolve()
output.mkdir(exist_ok=True, parents=True)
start = int(sys.argv[2]) if len(sys.argv) > 2 else 2026
with tempfile.TemporaryDirectory() as work:
    folder = Path(work)
    code = root / "Tools/Survey"
    source = (code / "main.swift").read_text().replace("2026 + seed", f"{start} + seed")
    source = source.replace("try voyage(&w)", f"try voyage(&w, index, {start} + seed)")
    (folder / "main.swift").write_text(source)
    voyage = (code / "Return.swift").read_text().replace("inout World)", "inout World, _ build: Int, _ seed: Int)")
    voyage = voyage.replace("var observed = 0", """if target == 0 {
      let path = URL(fileURLWithPath: CommandLine.arguments.last!)
      try compare(w, build: build, seed: seed, output: path)
      return
    }
    var observed = 0""")
    (folder / "Return.swift").write_text(voyage)
    sp.run(["swiftc", "-O", "-whole-module-optimization", *sorted((root / "Core").glob("*.swift")),
            folder / "main.swift", code / "Endless.swift", folder / "Return.swift",
            root / "Tools/Ascent/Trials.swift", "-o", folder / "trials"], check=True)
    records = csv.reader(sp.check_output([folder / "trials", "12", "--return", output], text=True).splitlines())
    rows = [r[1:] for r in records if r[0] == "trial"]
    controls = [r for r in rows if r[2] == "-1"]
    if start == 2026:
        expected = list(csv.DictReader((root / "Docs/ascents-07.csv").open()))
        deaths = {(r["build"], r["seed"]): r for r in csv.DictReader((root / "Docs/voyages-07.csv").open())
                  if r["mode"] == "endless"}
        if len(controls) != 34:
            raise ValueError("Missing canonical voyage")
        for r, ref in zip(controls, expected):
            canon = deaths[ref["build"], ref["seed"]]
            keys = ["build", "seed", "firstEmpty", "empty", "feeds", "finalEnergy", "finalHP", "status"]
            if ([r[i] for i in [0, 1, 4, 7, 8, 10, 11, 12]] != [ref[k] for k in keys]
                    or r[13] != canon["ticks"] or r[14] != (canon["lastHit"] or "alive")):
                raise ValueError(f"Different reference outcome {r} {ref}")
    print("build,seed,delaySteps,firstGuide,firstEmpty,visibleSteps,guidedSteps,emptySteps,feeds,arrival,energy,hp,status,endTick,end")
    for row in rows:
        print(",".join(row))
