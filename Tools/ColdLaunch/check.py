"""Measure illumination on XCUIScreen PNGs, independently of ARView.snapshot."""
from pathlib import Path
import json
import subprocess as sp
import sys

folder = Path(sys.argv[1]) / 'attachments'
shots = {}
for group in json.loads((folder / 'manifest.json').read_text()):
    for item in group['attachments']:
        name = item['suggestedHumanReadableName'].split('_')[0]
        if not name.startswith('0'):
            continue
        assert name not in shots and not item['isAssociatedWithFailure']
        shots[name] = folder / item['exportedFileName']
assert sorted(shots) == ['01-Menu', '02-Swim', '03-Journal', '04-Photo', '05-Lab', '06-Resumed']

# The top bar and touch overlays sit outside this region. A bright cyan cluster is
# expected near the player. A seed, plankton or a lone specular highlight won't do.
def measure(name, x, y, w, h):
    src = shots[name]
    dim = sp.check_output(['ffprobe', '-v', 'error', '-show_entries', 'stream=width,height',
                           '-of', 'csv=p=0', src], text=True).strip()
    assert dim in ('1290,2796', '2796,1290'), dim
    orient = '' if dim.startswith('2796') else ('transpose=cclock,' if name[:2] < '03' else 'transpose=clock,')
    crop = f'crop={w}:{h}:{x}:{y}'
    rgb = sp.check_output(['ffmpeg', '-v', 'error', '-i', src, '-vf', orient + crop,
                           '-pix_fmt', 'rgb24', '-frames:v', '1', '-f', 'rawvideo', '-'])
    assert len(rgb) == w * h * 3
    count = sum(g >= 154 and b >= 139 and g - r > 46 and b - r > 32
                for r, g, b in zip(rgb[0::3], rgb[1::3], rgb[2::3]))
    print(name, count)
    return count

regions = {'01-Menu': (1570, 300, 815, 700), '02-Swim': (1170, 402, 456, 524),
           '04-Photo': (1100, 356, 596, 578), '05-Lab': (230, 215, 845, 785)}
missing = [s for s, box in regions.items() if measure(s, *box) < 750]
if missing:
    sys.exit('Missing player light in ' + ', '.join(missing))
