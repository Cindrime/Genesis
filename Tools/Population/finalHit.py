"""Instrument a disposable copy of World.swift and compare terminal hits to archived runs."""
import csv
import io
from pathlib import Path
import subprocess as sp
import sys
import tempfile

root = Path(__file__).resolve().parents[2]
core = Path(sys.argv[1]) if len(sys.argv) > 1 else root / 'Core'
version = sys.argv[2] if len(sys.argv) > 2 else '0.5'
with (root / 'Docs/voyages-04-05.csv').open() as source:
    reference = [r for r in csv.DictReader(source)
                 if r['version'] == version and r['mode'] == 'endless']
assert len(reference) == 36
source = (core / 'World.swift').read_text()
signature = '_ impulse: V) {'
death = 'animals[i].play(.death, 1)'
assert source.count(signature) == source.count(death) == 1
source = source.replace(signature, '_ impulse: V, source: String = #fileID, line: Int = #line) {')
# Keep the original line numbers for later calls inside World.swift.
source = source.replace(death, r'''if i == 0 {
        let path = source.split(separator: "/").last!;
        let row = "\(tick),\(path),\(line),\(ocean.depth),\(player.energy)\n";
        FileHandle.standardError.write(Data(row.utf8))
      }
      '''.strip().replace('\n', ' ') + '; ' + death)
assert source.count('\n') == (core / 'World.swift').read_text().count('\n')
with tempfile.TemporaryDirectory() as work:
    world = Path(work) / 'World.swift'
    world.write_text(source)
    binary = Path(work) / 'survey'
    inputs = [p for p in sorted(core.glob('*.swift')) if p.name != world.name]
    sp.run(['swiftc', '-O', '-whole-module-optimization', *inputs, world,
            *sorted((root / 'Tools/Survey').glob('*.swift')), '-o', binary], check=True)
    run = sp.run([binary, '12', '--endless'], check=True, text=True, capture_output=True)
rows = list(csv.DictReader(io.StringIO(run.stdout)))
hits = list(csv.reader(io.StringIO(run.stderr)))
assert len(rows) == len(reference)
result = []
for r, ref in zip(rows, reference):
    assert all(ref[k] == v for k,v in r.items()), (ref, r)
    if r['status'] != 'lost':
        continue
    tick, file, line, depth, energy = hits.pop(0)
    assert tick == r['ticks']
    source_line = (core / file).read_text().splitlines()[int(line)-1]
    assert 'hurt(' in source_line, (file, line, source_line)
    result.append([version, r['build'], r['seed'], tick, file, line, depth, energy])
    # freeSwim compares an uninterrupted and a reloaded copy, both hit on the same step.
    if r['finish'] != '0':
        assert hits.pop(0) == [tick, file, line, depth, energy]
assert not hits
writer = csv.writer(sys.stdout, lineterminator='\n')
writer.writerow(['version','build','seed','tick','file','line','depth','energy'])
writer.writerows(result)
