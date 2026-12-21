"""Recompute cohort means and the inverse Simpson index for each run."""
import csv
from itertools import product
from pathlib import Path
from statistics import mean
import sys

depths = [0, 48, 90, 132, 174]
traits = ['fin', 'veil', 'antenna', 'shell']
fields = ['alive', 'lines', 'effective', 'births', 'immigrants', 'generation'] + traits

for path in sys.argv[1:] or sorted(Path('Docs').glob('population-*.csv')):
    expected = None
    rows = {}
    with open(path) as source:
        for record in csv.DictReader(source):
            r = {k: int(v) for k, v in record.items()}
            key = d, seed, t = r['depth'], r['seed'], r['seconds']
            if expected is None:
                assert seed in (2026, 4026)
                expected = set(product(depths, range(seed, seed+12), range(0, 121, 30)))
            assert key not in rows and key in expected, key
            assert 0 < r['lines'] <= r['alive'] <= 32
            assert 0 <= r['immigrants'] <= r['births']
            assert 0 <= r['generation'] <= r['births']
            assert min(r[k] for k in traits) >= 0 and sum(r[k] for k in traits) <= 2*r['alive']
            r['effective'] = r['alive']**2 / r['sumSquares']
            assert 1 <= r['effective'] <= r['lines']
            if t == 0:
                assert r['effective'] == 32 and r['births'] == 0
            else:
                for k in ['births', 'immigrants']:
                    assert r[k] >= rows[d, seed, t-30][k]
            rows[key] = r
    assert set(rows) == expected
    print(path, 'at 120s')
    print('depth', *fields)
    for d in depths:
        sample = [r for (h, _, t), r in rows.items() if h == d and t == 120]
        print(d, *(round(mean(r[k] for r in sample), 2) for k in fields))
