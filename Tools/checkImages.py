"""Regression markers for the reviewed iPhone 14 Pro Max frames. Python 3 + FFmpeg."""
from pathlib import Path
import subprocess
import sys


def pixels(path):
    data = subprocess.check_output([
        'ffmpeg', '-loglevel', 'error', '-i', str(path), '-vf', 'scale=720:332',
        '-frames:v', '1', '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-'
    ])
    if len(data) != 720 * 332 * 3:
        raise ValueError(f'Bad frame length in {path}')
    return data


def matches(data, cx, cy, dx, dy, test):
    count = 0
    for y in range(cy - dy, cy + dy):
        for x in range(cx - dx, cx + dx):
            i = 3 * (720 * y + x)
            if test(*data[i:i + 3]):
                count += 1
    return count


def inspect_body(path, expected=True, x=360):
    # White highlights and warm organs in a crop excluding text and controls.
    # A bright cyan ring or smooth green fill alone must not pass.
    data = pixels(path)
    pale = matches(data, x, 166, 75, 62, lambda r, g, b: min(r, g, b) > 178)
    warm = matches(data, x, 166, 75, 62, lambda r, g, b: r > 160 and r > b + 15)
    present = pale + warm >= 100
    print(f'{path.name}: pale={pale}, warm={warm}, body={present}', flush=True)
    if present != expected:
        raise ValueError(f'Check organism visibility in {path}')
    return data


def inspect_lab(path, expected):
    data = inspect_body(path, x=175)
    # Mint selection against the dark two-column gene grid, including XXXL text.
    active = []
    for i in range(8):
        x, y = 430 + (i % 2) * 157, 53 + (i // 2) * 38
        count = matches(data, x, y, 56, 10, lambda r, g, b: r < 175 and g > 210 and b > 165)
        if count > 900:
            active.append(i)
    print(f'  Selected {active}, expected [{expected}]', flush=True)
    if active != [expected]:
        raise ValueError(f'Unexpected selection in {path}')


if __name__ == '__main__':
    base = Path(__file__).resolve().parent.parent / 'Media' / 'Depth'
    if len(sys.argv) > 1:
        for name in sys.argv[1:]:
            inspect_body(Path(name))
    else:
        for name in ['earlyMolt', 'hiddenMolt']:
            inspect_body(base / 'Checks' / (name + '.jpg'), expected=False)
        inspect_lab(base / 'Checks' / 'earlyVeil.jpg', 0)
        inspect_lab(base / 'Checks' / 'largeText.jpg', 1)
        for i, organ in enumerate(['fin', 'tendril', 'thorn', 'shell', 'volt', 'veil', 'antenna', 'repair']):
            inspect_lab(base / (organ + '.jpg'), i)
        for name in ['mother', 'leviathan', 'warning', 'devourer', 'ancient',
                     'bud', 'growing', 'lastMolt', 'mature']:
            inspect_body(base / (name + '.jpg'))
