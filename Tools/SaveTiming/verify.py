"""Verify archived measurements and print the nearest-rank percentiles."""
import csv
from math import ceil
from pathlib import Path
import sys

folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('Docs')
def load(name):
    with (folder / name).open() as source:
        rows = list(csv.DictReader(source))
    keys = [(int(r['seed']), int(r['tick'])) for r in rows]
    assert keys == sorted(set(keys))
    assert all(0 < int(r['bytes']) < 2_000_000 for r in rows)
    return rows

def show(rows, key, scale):
    values = sorted(int(r[key]) / scale for r in rows)
    assert values[0] >= 0
    p50, p95 = (values[ceil(p * len(rows)) - 1] for p in (0.50, 0.95))
    print(f'{key}: {len(values)}, p50 {p50:.4f} ms, p95 {p95:.4f} ms, max {max(values):.4f} ms')

saves = load('saves-10.csv')
assert {int(r['seed']) for r in saves} == set(range(2026, 2042))
for seed in range(2026, 2042):
    run = [r for r in saves if int(r['seed']) == seed]
    assert run[-1]['dead'] == 'true' and all(r['dead'] == 'false' for r in run[:-1])
    ranks = [int(r['mutations']) for r in run]
    assert ranks == sorted(ranks) and ranks[-1] <= 16
show(saves, 'save_us', 1000)
pairs = load('save-pairs-10.csv')
assert [(int(r['seed']), int(r['tick'])) for r in pairs] == [
    (s, t) for s in range(2026, 2034) for t in range(60, 2401, 60)]
assert all(int(r['completion_ns']) >= int(r['schedule_ns']) for r in pairs)
for key in ('foreground_ns', 'schedule_ns', 'completion_ns'):
    show(pairs, key, 1_000_000)
