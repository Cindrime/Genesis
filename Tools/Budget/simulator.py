"""Audit the archive and live entity counts from Tools/simulator.sh --performance."""
from pathlib import Path
import json
import subprocess as sp
import sys

capture = Path(sys.argv[1])
stages = ("perfHigh perfLow perfGallery perfPhoto perfBack perfRise perfReport").split()
values = {}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def subject_pixels(path, left):
    data = sp.check_output([
        "ffmpeg", "-v", "error", "-i", path, "-vf", "transpose=cclock,scale=932:430",
        "-frames:v", "1", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"
    ])
    require(len(data) == 932*430*3, "missing screen pixels")
    x0 = 70 if left else 307
    count = 0
    for y in range(117, 342):
        for x in range(x0, x0 + 328):
            p = 3*(y*932+x)
            r, g, b = data[p:p+3]
            if g > 155 and b > 110 and g > r+50 and b > r+50:
                count += 1
    return count


for stage in stages:
    data = tuple(map(int, (capture / (stage+".csv")).read_text().split(",")))
    tick, rate, total, active, detail, vertices = data
    values[stage] = data
    require(0 < detail <= active <= total and vertices > 0, stage + " invalid counts")
    require(rate == (30 if stage in ("perfLow", "perfGallery", "perfPhoto") else 60),
            stage + " wrong profile")
    if stage not in ("perfRise", "perfReport"):
        require(tick == 6574, stage + " time advanced while inspecting")
    png = capture / (stage+".png")
    with png.open("rb") as stream:
        head = stream.read(24)
    require((int.from_bytes(head[16:20], "big"), int.from_bytes(head[20:], "big")) ==
            (1290, 2796), stage + " unexpected image dimensions")
    pixels = 0
    if stage != "perfReport":
        pixels = subject_pixels(png, stage == "perfGallery")
        require(pixels > 500, stage + " missing cyan swimmer")
    print(stage, data, "cyan", pixels)
high, low, gallery, photo, back, rise, report = values.values()
require(high == back and low == photo, "changed geometry after gallery")
require(high[3] == low[3] and high[4] > low[4] == 1 and high[5] > low[5], "LOD not applied")
require(gallery[2:5] == (1, 1, 1), "hidden meshes not released")
require(rise == report, "report changed live scene")
archive = json.loads((capture / "rise.json").read_text())["world"]
require(6754 <= rise[0] == archive["tick"] <= 6758 and archive["mass"] == 23 and
        archive["animals"][0]["energy"] > 22, "ascent did not finish")
text = (capture / "intervals.txt").read_text()
sections = text.split("\n\n")
require(len(sections) >= 4, "incomplete cadence report")
for rate, paragraph in zip((60, 30), sections[1:3]):
    require(paragraph.startswith(f"{rate} Hz · "), "missing profile header")
    for token in ["p50", "p95", "p99", "sessione breve", f"Oltre {1500//rate} ms"]:
        require(paragraph.count(token) == 1, f"invalid {token} in {rate} Hz profile")
require("nessun campione" not in text, "missing samples")
require((capture / "perfBack.mp4").stat().st_size > 0, "missing film")
print("Both profiles, frozen presentation, report and return verified")
