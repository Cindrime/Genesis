"""Check the four native 0.5 Atlas bars against numeric snapshots (Python 3 + FFmpeg)."""
import csv
from pathlib import Path
import subprocess as sp
import sys


def check(path, counts):
    data = sp.check_output([
        'ffmpeg', '-v', 'error', '-i', str(path), '-vf', 'scale=920:424',
        '-pix_fmt', 'rgb24', '-frames:v', '1', '-f', 'rawvideo', '-'
    ])
    if len(data) != 920 * 424 * 3:
        raise ValueError(f'Bad image size in {path}')
    with counts.open() as stream:
        row = next(csv.DictReader(stream))
    for index, key in enumerate(['fin', 'veil', 'antenna', 'shell']):
        x0 = [296, 574][index % 2]
        y0 = [210, 243][index // 2]
        expected = 258 * int(row[key]) / int(row['alive'])
        lengths = []
        for y in range(y0-2, y0+3):
            length = 0
            for x in range(x0, x0+258):
                i = 3 * (920*y + x)
                r, g, b = data[i:i+3]
                if b > 142 and b > r + 55 and g > 147:
                    length += 1
            lengths.append(length)
        actual = max(lengths)
        print(path.name, key, actual, round(expected, 1))
        if abs(actual-expected) > 3:
            raise ValueError(f'Check {key} meter layout and value in {path}')


if __name__ == '__main__':
    base = Path(__file__).resolve().parents[2] / 'Media' / 'Population'
    frames = Path(sys.argv[1]) if len(sys.argv) > 1 else base
    for habitat, depth in [('forest', 48), ('deep', 132)]:
        check(frames / (habitat+'Census.jpg'), base / f'census-{depth}.csv')
