"""Isolated CPU trials. Does not modify the Xcode project or the app's vertex format."""
from pathlib import Path
import csv
import subprocess as sp
import tempfile

tool = Path(__file__).resolve().parent
root = tool.parents[1]


def vertex(code, layout):
    if layout == "packed":
        return (code[:code.index("struct Vertex")] + (tool / "Packed.swift.in").read_text()
                + code[code.index("enum Organ"):])
    if layout == "split":
        return code.replace("struct Anatomy {", """struct PoseVertex {
  var p: V3
  var n: V3
}
struct Anatomy {""").replace("private(set) var vertices: [Vertex] = []", """private(set) var vertices: [PoseVertex] = []
  private(set) var texcoords: [SIMD2<Float>] = []""").replace(
            "vertices.append(Vertex(p: .zero, n: .zero, uv: [code, t]))", """vertices.append(PoseVertex(p: .zero, n: .zero))
          texcoords.append([code, t])""")
    return code


with tempfile.TemporaryDirectory() as work:
    loc = Path(work)
    archive = sp.check_output(["git", "archive", "176c447", "Core", "Tools/Cost/main.swift",
                               "Tools/Ascent/ascent-2033.json"], cwd=root)
    sp.run(["tar", "-xf", "-"], cwd=loc, input=archive, check=True)
    source = loc / "Core/Anatomy.swift"
    original = source.read_text()
    for name in ["standard", "packed", "split"]:
        source.write_text(vertex(original, name))
        sp.run(["swiftc", "-O", "-whole-module-optimization", *sorted((loc / "Core").glob("*.swift")),
                "Tools/Cost/main.swift", "-o", name], cwd=loc, check=True)
    print("trial,layout,iteration,operation,vertices,samples,medianNanoseconds,p95Nanoseconds,checksum")
    checksums = {}
    for trial in ["packed", "split"]:
        for i in range(4):
            for name in (["standard", trial] if i % 2 == 0 else [trial, "standard"]):
                data = sp.check_output([loc / name, "--presentation"], cwd=loc, text=True)
                for row in csv.reader(data.splitlines()[1:]):
                    if checksums.setdefault(row[0], row[-1]) != row[-1]:
                        raise ValueError(f"{name} changed checksum of {row[0]}")
                    print(trial, name, i, *row, sep=",")
