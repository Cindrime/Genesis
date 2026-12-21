"""Alternate the same CPU workloads across two pinned Genesis revisions."""
from pathlib import Path
import csv
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[2]
names = ["155202c", "c1a6aae"]
with tempfile.TemporaryDirectory() as work:
    loc = Path(work)
    for name in names:
        folder = loc / name
        folder.mkdir()
        archive = sp.check_output(["git", "archive", name, "Core", "Tools/Cost/main.swift",
                                   "Tools/Ascent/ascent-2033.json"], cwd=root)
        sp.run(["tar", "-xf", "-"], cwd=folder, input=archive, check=True)
        sp.run(["swiftc", "-O", "-whole-module-optimization", *sorted((folder / "Core").glob("*.swift")),
                "Tools/Cost/main.swift", "-o", "bench"], cwd=folder, check=True)
    print("revision,pair,operation,vertices,samples,medianNanoseconds,p95Nanoseconds,checksum")
    control = {}
    for pair in range(1, 7):
        for name in names if pair % 2 else names[::-1]:
            data = sp.check_output(["./bench", "--presentation"], cwd=loc/name, text=True)
            rows = list(csv.reader(data.splitlines()[1:]))
            if len(rows) != 11 or len({r[0] for r in rows}) != 11:
                raise ValueError(f"{name} incomplete workload")
            for r in rows:
                key = (r[1], r[2], r[-1])
                if control.setdefault(r[0], key) != key or int(r[4]) < int(r[3]):
                    raise ValueError(f"Different work or inconsistent samples for {r[0]}")
                print(name, pair, *r, sep=",", flush=True)
            if len(control) != 11:
                raise ValueError("Mismatched workload")
