"""Summarize paired campaign simulations. All times are simulation ticks / 60."""
from pathlib import Path
import csv
import sys
from statistics import median

folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "Docs/Exodus"
results = {}
for mode in ['wild', 'nursery', 'cultures']:
    with (folder / (mode + '.csv')).open() as file:
        rows = list(csv.DictReader(file))
    index = {(int(r['build']), int(r['seed'])): r for r in rows}
    assert len(index) == len(rows) == 36
    assert set(index) == {(i, s) for i in range(3) for s in range(2026, 2038)}
    assert all(r['apexKills'] == '0' for (i, _), r in index.items() if i == 2)
    assert all((r['status'] == 'victory') == (r['chapter'] == '10' and r['colonies'] == '2') for r in rows)
    results[mode] = index
    for group in [0, 1, 2, None]:
        sample = [r for (i, _), r in index.items() if group is None or group == i]
        apex = [int(r['apexTick']) / 60 for r in sample if r['apexTick'] != '0']
        wins = [int(r['tick']) / 60 for r in sample if r['status'] == 'victory']
        print(mode, group, 'apex', len(apex), round(median(apex), 1),
              'return', sum(r['homeTick'] != '0' for r in sample),
              'victory', len(wins), round(median(wins), 1) if wins else '-')
    print('Incomplete', [(key, r['chapter'], r['status']) for key, r in index.items() if r['status'] != 'victory'])

free, paid = results['nursery'], results['cultures']
delta = [(int(r['apexTick']) - int(paid[k]['apexTick'])) / 60 for k, r in free.items()
         if min(int(r['apexTick']), int(paid[k]['apexTick'])) > 0]
print('Paired seconds saved to Apex, median', round(median(delta), 1),
      'faster with cultures', sum(t > 0 for t in delta), 'of', len(delta))
