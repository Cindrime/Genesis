"""Reproduce the seed 2033 failure and fork legal inputs at the exact return state."""
import csv
import sys
from pathlib import Path
import subprocess as sp
from tempfile import TemporaryDirectory

root = Path(__file__).resolve().parents[2]
with TemporaryDirectory() as work:
    folder = Path(work)
    code = root / "Tools/Survey"
    main = (code / "main.swift").read_text()
    main = main.replace("in builds.enumerated() {", "in builds.enumerated() where index == 2 {")
    main = main.replace("in 0..<runs {", "in [7] {")
    extra = r'''
func observe(_ w: World) {
  let left = w.incoming.flatMap { w.animals[$0].discharge?.left } ?? -1
  print("trace,\(w.tick),\(w.player.hp),\(w.player.energy),\(w.player.rest),\(left),\(w.ocean.depth),\(w.player.silentDrift),\(w.homecoming != nil)")
}
func forage(_ w: World) throws {
  let data = try Archive.pack(w)
  for duration in [0, 60, 120, 240, 480, 900] {
    var copy = Archive.restore(data)!
    var energy: Float = -1
    var health: Float = -1
    let origin = copy.player.pos
    var sinceReturn = 0
    for step in 0..<1200 {
      let a = copy.player
      var aim = (origin - a.pos) * 0.18 - copy.current(a.pos) / a.dna.speed
      if step < duration, let food = copy.food.min(by: {
        ($0 - a.pos).length < ($1 - a.pos).length
      }) {
        aim = (food - a.pos).unit
      }
      for p in World.vents where (p - a.pos).length < 2 { aim += (a.pos - p).unit }
      let attack = copy.animals.dropFirst().contains { $0.hp > 0 && ($0.pos - a.pos).length < 1.8 }
      _ = copy.step(Input(move: aim, attack: attack, dive: -1))
      if copy.dead { break }
      if copy.homecoming != nil {
        if sinceReturn == 0 { energy = copy.player.energy; health = copy.player.hp }
        sinceReturn += 1
        if sinceReturn > 120 { break }
      }
    }
    print("route,\(duration),\(copy.homecoming?.tick ?? -1),\(health),\(energy),\(sinceReturn > 120)")
  }
}
func forks(_ w: World) throws {
  let data = try Archive.pack(w)
  for dash in [false, true] {
    for index in 0...24 {
      let angle = Float(index) * .pi / 12
      let move = index == 24 ? V.zero : V(sin(angle), cos(angle))
      var copy = Archive.restore(data)!
      var passed = false
      var used = false
      for tick in 0..<120 {
        let cues = copy.step(Input(move: move, dash: dash && tick == 0, dive: -1))
        if cues.contains(.dash) { used = true }
        if copy.dead { break }
        if tick == 8 { passed = true }
      }
      print("fork,\(index),\(dash),\(used),\(passed),\(!copy.dead),\(copy.player.hp)")
    }
  }
}
'''
    (folder / "main.swift").write_text(main + extra)
    voyage = (code / "Return.swift").read_text().replace(
        "if w.dead || w.homecoming", "if w.tick >= 7294 { observe(w) }\n      if w.dead || w.homecoming")
    voyage = voyage.replace("let origin = w.player.pos",
        "let origin = w.player.pos\n    if target == 0 { try forage(w) }")
    (folder / "Return.swift").write_text(voyage)
    endless = (code / "Endless.swift").read_text().replace("var reference = world",
        "try forks(world)\n  var reference = world").replace(
        "let applied = world.step(input)", "let applied = world.step(input)\n    observe(world)")
    (folder / "Endless.swift").write_text(endless)
    sp.run(["swiftc", "-O", "-whole-module-optimization", *sorted((root / "Core").glob("*.swift")),
            *sorted(folder.glob("*.swift")), "-o", folder / "survey"], check=True)
    records = list(csv.reader(sp.check_output([folder / "survey", "1", "--endless"], text=True).splitlines()))
    expected = next(r for r in csv.DictReader((root / "Docs/voyages-07.csv").open())
                    if r["mode"] == "endless" and r["seed"] == "2033" and r["build"] == "2")
    if any(expected[k] != v for k, v in zip(records[0], records[-1])):
        raise ValueError("Reference outcome not reproduced")
    if "--routes" in sys.argv:
        print("forageTicks,returnTick,healthAtReturn,energyAtReturn,survivedTwoSeconds")
        for record in records:
            if record[0] == "route":
                print(",".join(record[1:]))
        sys.exit(0)
    print("tick,health,energy,rest,incomingSeconds,depth,drifting,returned")
    for record in records:
        if record[0] == "trace":
            print(",".join(record[1:]))
    for dash in ["false", "true"]:
        trials = [r for r in records if r[0] == "fork" and r[2] == dash]
        print("Dash request", dash, "trial count", len(trials), "accepted, alive at +9, alive at +120",
              *[sum(r[i] == "true" for r in trials) for i in [3, 4, 5]], file=sys.stderr)
