"""Measure actual colour regions of the archived simulator captures using FFmpeg."""
from pathlib import Path
import subprocess as sp
import sys

media = Path(__file__).resolve().parents[2] / "Media"
folder = Path(sys.argv[1]) if len(sys.argv) > 1 else media / "Predation"


def frame(name, root=folder):
    raw = sp.check_output([
        "ffmpeg", "-v", "error", "-i", str(root / (name + ".jpg")),
        "-vf", "scale=920:424", "-frames:v", "1", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"
    ])
    if len(raw) != 920 * 424 * 3:
        raise ValueError(name)
    return raw


def count(data, rect, predicate):
    left, top, right, bottom = rect
    return sum(predicate(*data[p:p+3]) for y in range(top, bottom)
               for x in range(left, right) for p in [3 * (y * 920 + x)])


def turquoise(r, g, b):
    return g > 110 and b > 110 and min(g, b) - r > 58 and abs(g - b) < 38


def amber(r, g, b):
    return r > 158 and 66 < g < 230 and b < 90 and r > g


def violet(r, g, b):
    return r > 84 and b > 110 and b - g > 35 and r - g > 25


def crimson(r, g, b):
    return r > 155 and g < 105 and b < 135


for site in ["forest", "deep"]:
    center = (380, 132, 540, 292)
    before = count(frame(site+"Scene", media / "Population"), center, turquoise)
    after = count(frame(site+"Contact"), center, turquoise)
    print(site, "central turquoise pixels", before, after)

for names, rect, color in [
        (["headOn", "flank"], (754, 294, 870, 408), amber),
        (["struck", "evaded"], (91, 18, 194, 31), crimson),
        (["sector", "wide"], (322, 184, 598, 263), violet)]:
    first, second = [count(frame(name), rect, color) for name in names]
    print(*names, first, second)
    if second <= first or (color == violet and not first):
        raise ValueError("Check region and controls for " + str(names))
