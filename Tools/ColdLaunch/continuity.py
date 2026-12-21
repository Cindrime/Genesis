"""Look for dark gaps through the entire Ali di marea simulator recovery."""
from pathlib import Path
import json
import subprocess as sp
import sys

source = Path(sys.argv[1])
info = json.loads(sp.check_output([
    'ffprobe', '-v', 'error', '-select_streams', 'v:0',
    '-show_entries', 'stream=width,height,nb_frames', '-of', 'json', source
]))['streams'][0]
size = (info['width'], info['height'])
assert size in [(1290, 2796), (1560, 720)], size
rotation = 'transpose=cclock,' if size[0] == 1290 else ''
# Reindex decoded frames to keep every sample of the variable-rate capture.
# This analysis discards timestamps. It cannot measure presentation rate.
vf = rotation + 'scale=312:144,format=rgb24,crop=162:86:89:32,settb=1/30,setpts=N'
stride = 162 * 86 * 3
counts = []
with sp.Popen(['ffmpeg', '-v', 'error', '-i', source, '-vf', vf, '-enc_time_base', '1:30',
               '-fps_mode', 'passthrough', '-f', 'rawvideo', '-'], stdout=sp.PIPE) as stream:
    while data := stream.stdout.read(stride):
        assert len(data) == stride
        count = sum(g >= 154 and b >= 139 and g - r > 46 and b - r > 32
                    for r, g, b in zip(data[::3], data[1::3], data[2::3]))
        counts.append(count)
    assert stream.wait() == 0
assert len(counts) == int(info['nb_frames']) and counts
dark = [i for i, count in enumerate(counts) if count < 50]
print(source, len(counts), "frames, minimum", min(counts), "bright pixels, dark frames", len(dark))
if dark:
    sys.exit(f"Review zero-based frames {dark[:20]}")
