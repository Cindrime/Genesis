"""Validate the exported app states, matching screenshot sizes and recovery from zero energy."""
from pathlib import Path
import json
import subprocess as sp
import sys
import tempfile

if len(sys.argv) not in (2, 3):
    sys.exit("Usage: check.py presentation-directory [guide-retest-directory]")
capture = Path(sys.argv[1])
retest = Path(sys.argv[2]) if len(sys.argv) == 3 else None
arrival = json.loads((Path(__file__).parent / "ascent-2033.json").read_text())["world"]
stages = ("setup bud restored growing mature journal08 origin08 first08 middle08 apex08 "
          "crest08 viewfinder exported lab08 compass replenish").split()


def read(path):
    return json.loads(path.read_text())["world"]


def require(condition, label):
    if not condition:
        raise ValueError(f"{folder.name}: {label}")


def compare_worlds(first, second):
    # A display callback can observe a different number of accumulated simulation steps.
    paths = sorted([first, second], key=lambda path: read(path)["tick"])
    earlier, later = map(read, paths)
    require(6754 <= earlier["tick"] <= later["tick"] <= 6758, "capture timing")
    if earlier["tick"] != later["tick"]:
        root = Path(__file__).resolve().parents[2]
        with tempfile.TemporaryDirectory() as work:
            exe = Path(work) / "align"
            sp.run(["swiftc", *sorted((root / "Core").glob("*.swift")),
                    root / "Tools/Ascent/Align/main.swift", "-o", exe], check=True)
            data = sp.check_output([exe, paths[0], str(later["tick"])])
            earlier = json.loads(data)["world"]
    require(earlier == later, "different worlds at equal tick")


def image(path):
    rotate = "transpose=cclock," if path.suffix == ".png" else ""
    return sp.check_output([
        "ffmpeg", "-v", "error", "-i", path, "-vf", rotate + "scale=932:430", "-frames:v", "1",
        "-f", "rawvideo", "-pix_fmt", "rgb24", "-"
    ])


def region(frame, x0, y0, x1, y1, test):
    return sum(test(*frame[p:p+3]) for y in range(y0, y1)
               for x in range(x0, x1) for p in [3*(y*932+x)])


def lime(r, g, b):
    return g > 165 and r > 115 and g > r + 12 and b < 145 and r > b + 24


def verify_files(directory, suffix, checkpoints):
    require((directory / "category.txt").read_text().endswith(suffix), "content size")
    for stage in checkpoints:
        with (directory / (stage+".png")).open("rb") as f:
            data = f.read(24)
        size = [int.from_bytes(data[i:i+4], "big") for i in [16, 20]]
        require(size == [1290, 2796], f"{stage} dimensions {size}")


def rows(frame, test):
    return [y for y in range(10, 145) if region(frame, 67, y, 204, y+1, test) >= 2]


for text, suffix in [("large", "L"), ("extra-extra-extra-large", "XXXL"),
                     ("accessibility-medium", "AccessibilityM")]:
    folder = capture / text
    verify_files(folder, suffix, stages)
    guide = folder
    if retest:
        guide = retest / text
        verify_files(guide, suffix, ["guideSetup", "compass", "replenish"])
        compare_worlds(folder / "harvest.json", guide / "harvest.json")
    bud = read(folder / "pre-restart.json")
    adult = read(folder / "adult.json")
    harvested = read(guide / "harvest.json")
    human = adult["animals"][0]
    start = bud["animals"][0]
    hero = harvested["animals"][0]
    require(bud["mutations"] == adult["mutations"] and len(bud["mutations"]) == 16,
            "history changed across restart")
    require(bud["mass"] == adult["mass"] and start["dna"] == human["dna"], "molt cost")
    require(start["action"] == 7 and human["action"] == 0 and bud["tick"] == adult["tick"],
            "molt did not finish in place")
    require(0.24 <= 1 - start["remaining"]/start["duration"] <= 0.30, "progress")
    require(180 <= harvested["tick"] - arrival["tick"] <= 184, "elapsed steps")
    require(0 < hero["energy"] and hero["hp"] > 0 and harvested["mass"] > arrival["mass"],
            "no food consumed")
    require(harvested["mutations"] == arrival["mutations"], "history during ascent")
    photo = folder / "photograph.jpg"
    dimensions = sp.check_output([
        "ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height",
        "-of", "csv=p=0", photo
    ], text=True).strip()
    require(dimensions == "2796,1290", f"JPEG dimensions {dimensions}")
    photograph = image(photo)
    require(len(photograph) == 932*430*3, "photograph size")
    cyan = region(photograph, 275, 60, 657, 370,
                  lambda r,g,b: g > 120 and b > 110 and g > r+50 and b > r+50)
    require(cyan > 500, "empty or obscured photograph")
    require(arrival["animals"][0]["energy"] == 0 and
            harvested["abyss"]["depth"] < arrival["abyss"]["depth"], "ascent")
    # The cyan silhouette belongs to this fixture. Do not compare images pixel-for-pixel
    # because the idle pose and suspended particles vary with the simulator clock.
    silhouettes = []
    for stage in ["origin08", "first08", "middle08", "apex08", "crest08"]:
        frame = image(folder / (stage+".png"))
        area = region(frame, 55, 65, 445, 345,
                      lambda r,g,b: g > 155 and b > 110 and g > r+50 and b > r+50)
        require(area > 1000, f"{stage}: subject missing from left panel")
        silhouettes.append(area)
    require(min(silhouettes[-2:]) > 1.5 * silhouettes[0], "no visible growth")
    signals = []
    for stage in ["compass", "replenish"]:
        frame = image(guide / (stage+".png"))
        badge = rows(frame, lime)
        signals.append(len(badge))
        if stage == "compass":
            health = rows(frame, lambda r,g,b: r > 185 and g < 95 and 45 < b < 150)
            energy = rows(frame, lambda r,g,b: r > 180 and 85 < g < 195 and b < 60)
            require(health and energy and badge, "missing health, lightning or direction")
            require(max(health) < min(energy) and max(energy) + 6 <= min(badge),
                    f"overlap: health {health}, energy {energy}, badge {badge}")
        else:
            require(len(badge) < 3, "direction persists after replenishment")
    print(text, "tick", harvested["tick"], "mass", harvested["mass"], "energy", hero["energy"],
          "hp", hero["hp"], "lime rows", signals, "photo", cyan, "gallery", silhouettes)
