"""Check the invariants of an offline regression run. Do not prescribe who wins."""
import csv
import pathlib
import sys

folder = pathlib.Path(sys.argv[1])


def read(name, count):
    with (folder / (name + ".csv")).open() as source:
        rows = list(csv.DictReader(source))
    if len(rows) != count:
        raise ValueError(f"{name} produced {len(rows)} rows, expected {count}")
    return rows


def voyages(name):
    rows = read(name, 36)
    keyed = {(int(row["build"]), int(row["seed"])): row for row in rows}
    expected = {(build, seed) for build in range(3) for seed in range(2026, 2038)}
    if set(keyed) != expected:
        raise ValueError(f"Incomplete or duplicated {name} journey")
    return keyed


hatch = read("hatch", 128)
if {int(r["seed"]) for r in hatch} != set(range(2026, 2154)):
    raise ValueError("Missing or repeated hatch seed")
for row in hatch:
    if int(row["health"]) != 100 or int(row["biomass"]) < 4:
        raise ValueError(f"Unprotected hatch at six seconds {row}")

apex, voyage, free = map(voyages, ("apex", "return", "endless"))
for key, outcome in voyage.items():
    first, last = apex[key], free[key]
    if first["status"] != "apex" and first != outcome:
        raise ValueError(f"Journey changed before Apex {key}")
    if outcome["status"] == "returned":
        # Historical CSVs have no mastery column and require five kills.
        for stage in (first, outcome):
            if (int(stage["upgrades"]) < 9 or
                (int(stage["kills"]) < 5 and int(stage.get("masteries", 0)) < 4)):
                raise ValueError(f"Unqualified Apex {key}")
        if first["status"] != "apex":
            raise ValueError(f"Premature return {key}")
        if outcome["ticks"] != last["finish"] or int(last["restores"]) < 1:
            raise ValueError(f"Lost completion after reloading {key}")
    elif last["finish"] != "0":
        raise ValueError(f"Unexpected completion {key}")
    if last["status"] == "survived" and int(last["ticks"]) != 36000:
        raise ValueError(f"Truncated ten-minute run {key}")
if not any(r["status"] == "survived" for r in free.values()):
    raise ValueError("No ten-minute session to compare")

mesh = read("morphology", 2)
if {r["detail"] for r in mesh} != {"true", "false"}:
    raise ValueError("Expected two levels of detail")
for row in mesh:
    if int(row["genomes"]) != 8748 or int(row["poses"]) != 78732:
        raise ValueError(f"Incomplete anatomy coverage {row}")
molts = read("molts", 16)
if [int(r["rank"]) for r in molts] != list(range(1, 17)):
    raise ValueError("Missing or repeated rank")
if sum(int(r["transitions"]) for r in molts) != 47385:
    raise ValueError("Incomplete mutation graph")
if any(int(r["addedTissues"]) < int(r["transitions"]) for r in molts):
    raise ValueError("Missing tissues")
print("Opening, expeditions, ten-minute continuity, mesh matrix and molts passed.")
