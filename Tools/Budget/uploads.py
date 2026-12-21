"""Audit reusable staging estimates against the reference one-second policy."""
import csv
from pathlib import Path
from statistics import median

docs = Path(__file__).resolve().parents[2] / "Docs"


def key(r):
    return r['build'], r['seed'], r['hz']


with (docs / 'retention-09.csv').open() as source:
    reference = {key(r): r for r in csv.DictReader(source) if r['seconds'] == '1.0'}
assert len(reference) == 136

sizes = {'60': [], '30': []}
with (docs / 'uploads-10.csv').open() as source:
    for row in csv.DictReader(source):
        prior = reference.pop(key(row))
        assert all(row[field] == prior[field] for field in ('arrival', 'frames', 'energy', 'hp'))
        skin = int(row['skinSourceBytes'])
        assert 0 < skin <= int(prior['peakResidentBytes']) and skin % 48 == 0
        assert int(row['plumeCapacityBytes']) == 80640
        single = int(row['oneSourceBytes'])
        assert single == skin + 80640 and single * 3 == int(row['threeSourceBytes'])
        sizes[row['hz']].append(single)
assert not reference
for hz, values in sizes.items():
    assert len(values) == 68
    print('Hz', hz, 'single median', median(values), 'single max', max(values),
          'three max', max(values) * 3)
