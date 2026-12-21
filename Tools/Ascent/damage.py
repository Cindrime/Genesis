"""Locate damage suffered in the one second-cohort route with lower HP at the surface."""
import csv
from pathlib import Path
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[2]
with tempfile.TemporaryDirectory() as work:
    folder = Path(work)
    code = root / "Tools/Survey"
    sources = []
    for path in sorted((root / "Core").glob("*.swift")):
        if path.name == "World.swift":
            source = path.read_text().replace("animals[i].hp = max(0, animals[i].hp - damage)", r"""
    if i == 0 && damage > 0 {
      print("wound,\(tick),\(cause?.label ?? "unknown"),\(damage)")
    }
    animals[i].hp = max(0, animals[i].hp - damage)""")
            path = folder / path.name
            path.write_text(source)
        sources.append(path)
    main = (code / "main.swift").read_text()
    main = main.replace("in builds.enumerated() {", "in builds.enumerated() where index == 0 {")
    main = main.replace("in 0..<runs {", "in [119] {")
    (folder / "main.swift").write_text(main)
    voyage = (code / "Return.swift").read_text().replace("var observed = 0", """if target == 0 {
      try compare(w, build: 0, seed: 2145, output: URL(fileURLWithPath: "."))
      return
    }
    var observed = 0""")
    (folder / "Return.swift").write_text(voyage)
    trial = (root / "Tools/Ascent/Trials.swift").read_text().replace(
        "var copy = Archive.restore(snapshot)!", r'''var copy = Archive.restore(snapshot)!
    print("start,\(lag)")''').replace("_ = try freeSwim(&copy)", 'print("stop")')
    (folder / "Trials.swift").write_text(trial)
    sp.run(["swiftc", "-O", "-whole-module-optimization", *sources, folder / "main.swift",
            code / "Endless.swift", folder / "Return.swift", folder / "Trials.swift",
            "-o", folder / "trials"], check=True)
    records = csv.reader(sp.check_output([folder / "trials", "1", "--return"], text=True).splitlines())
    expected = [r for r in csv.reader((root / "Docs/guide-independent-08.csv").open()) if r[:2] == ["0", "2145"]]
    lag, matches = None, 0
    print("delaySteps,tick,cause,hpLost")
    for record in records:
        if record[0] == "start":
            lag = record[1]
        elif record[0] == "stop":
            lag = None
        elif record[0] == "wound" and lag is not None:
            print(",".join([lag]+record[1:]))
        elif record[0] == "trial":
            if record[1:14] != expected[matches][:13]:
                raise ValueError(f"Different ascent: {record}")
            matches += 1
    if matches != 4:
        raise ValueError("Missing comparisons")
