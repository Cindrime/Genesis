"""Inspect native simulator evidence after rotation. Requires FFmpeg and Python 3."""
import subprocess
from itertools import groupby
from pathlib import Path
from checkImages import inspect_lab, inspect_body, pixels, matches


def cyan(r, g, b):
    return g > 131 and b > 146 and b > r + 55


def preview(path):
    inspect_lab(path, 0)
    return matches(pixels(path), 175, 180, 120, 90, cyan)


def menu_has_shell(path):
    # The menu dims highlights. Look for the upper and left edges of the shell,
    # away from the adult fins in the older reference image.
    data = pixels(path)
    def edge(r, g, b):
        return g > 85 and b > 85 and g > r + 15
    upper = matches(data, 518, 97, 70, 20, edge)
    left = matches(data, 413, 145, 29, 59, edge)
    body = matches(data, 510, 170, 100, 60, cyan)
    print(path.parent.name, 'menu', upper, left, body)
    return upper > 400 and left > 400 and body > 2000


def measure_movie(path):
    # Examine the whole recording, including the handoff between SwiftUI and RealityKit.
    # The control regions are calibrated for this phone in landscape at 360 x 166.
    frames = subprocess.check_output([
        'ffmpeg', '-v', 'error', '-xerror', '-i', str(path), '-vf', 'fps=20,scale=360:166',
        '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-'
    ])
    size = 360 * 166 * 3
    if len(frames) % size:
        raise ValueError(f'Incomplete frame in {path}')
    states = []
    for offset in range(0, len(frames), size):
        frame = frames[offset:offset+size]

        def count(x0, x1, y0, y1, test):
            return sum(test(frame[i], frame[i+1], frame[i+2])
                       for y in range(y0, y1)
                       for i in range((y*360+x0)*3, (y*360+x1)*3, 3))

        button = count(174, 339, 110, 155, lambda r, g, b: g > 192 and r < 180 and b > 154)
        life = count(26, 79, 6, 13, lambda r, g, b: r > 135 and r > g + 50)
        phase = 'lab' if button > 580 else 'hud' if life > 16 else 'molt'
        states.append(phase)
        # Allow the creature to move from the left pane into the middle of the scene.
        if phase == 'molt' and count(35, 255, 40, 124, cyan) < 300:
            raise ValueError(f'Inspect silhouette in {path} at {offset / size / 20:.2f} s')
    runs = [(state, len(list(samples))) for state, samples in groupby(states)]
    if [name for name, _ in runs] != ['lab', 'molt', 'hud'] or min(n for _, n in runs) < 5:
        raise ValueError(f'Unexpected sequence in {path}: {runs}')
    print(path.name, runs)


if __name__ == '__main__':
    base = Path(__file__).resolve().parent.parent / 'Media' / 'Metamorphosis'
    for name in ['bud', 'growing', 'lastMolt', 'mature']:
        inspect_body(base / (name + '.jpg'))
    if not menu_has_shell(base / 'restored.jpg') or menu_has_shell(base.parent / 'Depth' / 'restored.jpg'):
        raise ValueError('Check interrupted growth in the menu against the adult reference')
    for name in ['before', 'half']:
        preview(base / (name + '.jpg'))
    areas = {}
    for branch in ['jet', 'sail']:
        area = preview(base / (branch + '.jpg'))
        swim = matches(pixels(base / (branch + 'Swim.jpg')), 360, 166, 64, 50, cyan)
        areas[branch] = (area, swim)
        measure_movie(base / (branch.capitalize() + '.mp4'))
    print('Cyan coverage in lab and lagoon', areas)
    for jet, sail in zip(areas['jet'], areas['sail']):
        if jet < 500 or sail < 1.25 * jet:
            raise ValueError('Check the relative fin spans in both fixtures')
