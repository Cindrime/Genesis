"""Verify every tap in the exported interaction graph independently."""
from pathlib import Path
import json
import sys

text = Path(sys.argv[1]).read_text()
graph = json.JSONDecoder().raw_decode(text.split("const deck=", 1)[1])[0]
assert [d['name'] for d in graph['doses']] == ['Ambra', 'Azzurra', 'Corallina']
assert [(d['basic'], d['improved']) for d in graph['doses']] == [(6, 9), (4, 6), (4, 6)]
nodes = graph['nodes']
seen = set()
taps = 0
for start, code in zip(graph['echoes'], graph['codes'], strict=True):
    assert len(code) == 5
    i = start
    for step, expected in enumerate(code):
        node = nodes[i]
        seen.add(i)
        assert node['step'] == step and node['result'] == 'play'
        assert len(node['next']) == 4
        for symbol, j in enumerate(node['next']):
            taps += 1
            if symbol != expected:
                assert nodes[j]['result'] == 'lost' and not nodes[j]['next']
                seen.add(j)
        i = node['next'][expected]
    seen.add(i)
    assert nodes[i]['result'] == 'won' and not nodes[i]['next']

boards = set()
for start in graph['starts']:
    assert nodes[start]['step'] == 0 and nodes[start]['board'] not in boards
    boards.add(nodes[start]['board'])
    queue = [start]
    visited = set()
    least = 9
    while queue:
        i = queue.pop()
        if i in visited:
            continue
        visited.add(i)
        node = nodes[i]
        cells, step = node['board'], node['step']
        assert 0 <= cells < 64 and 0 <= step <= 8
        if cells == 63:
            assert step > 0 and node['result'] == 'won' and not node['next']
            least = min(step, least)
        elif step == 8:
            assert node['result'] == 'lost' and not node['next']
        else:
            assert node['result'] == 'play' and len(node['next']) == 6
            for index, j in enumerate(node['next']):
                if i not in seen:
                    taps += 1
                mask = sum(1 << c for c in range(6)
                           if abs(index % 3 - c % 3) + abs(index // 3 - c // 3) <= 1)
                assert nodes[j]['board'] == cells ^ mask and nodes[j]['step'] == step + 1
                queue.append(j)
    assert least <= 6
    seen.update(visited)
assert len(seen) == len(nodes)
print(len(graph['echoes']), 'echoes,', len(boards), 'current puzzles,', len(nodes), 'nodes,', taps, 'tap checks')
