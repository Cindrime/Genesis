"""Check colour, location and separation of signals in the archived simulator captures."""
from pathlib import Path
import subprocess as sp
import wave

folder = Path(__file__).resolve().parents[2] / "Media/Titans"
samples = {}


def count(name, rect, predicate):
    if name not in samples:
        samples[name] = sp.check_output([
            "ffmpeg", "-v", "error", "-i", str(folder / (name + ".jpg")),
            "-vf", "scale=920:424", "-frames:v", "1", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"
        ])
        if len(samples[name]) != 920 * 424 * 3:
            raise ValueError(name)
    data = samples[name]
    left, top, right, bottom = rect
    return sum(predicate(*data[p:p+3]) for y in range(top, bottom)
               for x in range(left, right) for p in [3 * (y * 920 + x)])


def amber(r, g, b):
    return r > 165 and g > 125 and b < 80


def red(r, g, b):
    return r > 170 and g < 95 and b < 96


def blue(r, g, b):
    return r < 100 and g > 105 and b > 140


def pink(r, g, b):
    return r > 135 and b > 135 and g < min(r, b) - 25


def green(r, g, b):
    return r < 130 and g > 150 and b > 115 and g > b


hud = (344, 64, 580, 86)
for rect, color, names in [
    (hud, amber, "waveAim waveRetry lungeAim twinWarnings"),
    (hud, red, "waveHit waveClear lungeHit vortex"),
    (hud, blue, "stillWater"),
    (hud, green, "spores"),
    ((390, 95, 530, 114), pink, "twinWarnings waveAim"),
    ((312, 120, 520, 308), red, "waveHit waveClear waveAim"),
    ((140, 120, 310, 308), red, "waveClear waveHit"),
    ((186, 120, 350, 260), red, "lungeHit lungeAim"),
]:
    values = [count(name, rect, color) for name in names.split()]
    print(rect, color.__name__, names, values)
    if rect == hud:
        if min(values) < 30:
            raise ValueError(f"{names} missing {color.__name__} label")
    elif values[0] < 200 or values[0] < 1.5 * max(values[1:]):
        raise ValueError(f"Check contrast between {names}")
for name, frames in [("Ancient", 49392), ("Lunge", 30429)]:
    with wave.open(str(folder / (name + ".wav"))) as sound:
        print(name, sound.getparams())
        if sound.getparams()[:4] != (1, 2, 44100, frames) or not any(sound.readframes(frames)):
            raise ValueError(name)
