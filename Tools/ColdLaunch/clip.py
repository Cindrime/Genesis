"""Trim idle gaps in simctl's portrait H.264 recording of the recovery test."""
from pathlib import Path
import math
import subprocess as sp
import sys

source, output = map(Path, sys.argv[1:])
assert source.is_file() and not output.exists()
duration = float(sp.check_output(['ffprobe', '-v', 'error', '-show_entries', 'format=duration',
                                  '-of', 'csv=p=0', source]))
assert math.isfinite(duration) and 1 < duration < 600
# Score the middle of the scene at 100 ms intervals. Keep original wall-clock
# time in each interval, and always leave handles around camera movement.
raw = sp.check_output(['ffmpeg', '-v', 'error', '-i', source, '-vf',
                       'fps=10,transpose=cclock,scale=160:74,crop=84:60:38:7,format=gray',
                       '-f', 'rawvideo', '-'])
size = 84 * 60
assert len(raw) % size == 0
frames = [raw[i:i+size] for i in range(0, len(raw), size)]
windows = [[0, 1.6]]
for i, (a, b) in enumerate(zip(frames, frames[1:])):
    delta = sum(abs(x - y) for x, y in zip(a, b)) / size
    if delta < 5.0:
        continue
    start, stop = max(0, i / 10 - 0.6), min(duration, i / 10 + 1.1)
    if start <= windows[-1][1] + 0.5:
        windows[-1][1] = max(stop, windows[-1][1])
    else:
        windows.append([start, stop])
assert windows[-1][1] > 1.6, "No movement detected"
windows[-1][1] = min(duration, windows[-1][1] + 0.7)
# Use timestamp intervals, not a time-lapse or optical flow. Keep the jumps
# between holds visible for review.
print('Original', duration, 's. Retained intervals (s):', windows, flush=True)
keep = '+'.join(f'between(t,{start:.2f},{stop:.2f})' for start, stop in windows)
offsets = ''.join(f'-{start-end:.2f}/TB*gte(T,{start:.2f})'
                  for (_, end), (start, _) in zip(windows, windows[1:]))
vf = f"select='{keep}',setpts='PTS{offsets}',fps=30,transpose=cclock,scale=1560:720"
sp.run(['ffmpeg', '-v', 'error', '-n', '-i', source, '-vf', vf, '-c:v', 'libx264', '-crf', '16',
        '-t', f'{sum(b - a for a, b in windows):.3f}', '-pix_fmt', 'yuv420p',
        '-movflags', '+faststart', '-an', output], check=True)
