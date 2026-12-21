"""Generate temporary synthetic reports with Swift and test the offline reader."""
from pathlib import Path
import subprocess as sp
import sys
import tempfile

tool = Path(__file__).resolve().parent
with tempfile.TemporaryDirectory() as work:
    loc = Path(work)
    sp.run(['swiftc', tool.parents[1] / 'Core/Cadence.swift', tool / 'main.swift',
            '-o', loc / 'synthetic'], check=True)
    sp.run([loc / 'synthetic', loc], check=True)

    def verify(expected, *names):
        proc = sp.run([sys.executable, tool / 'cadence.py', *(loc / n for n in names)],
                      capture_output=True, text=True)
        assert proc.returncode == expected, (names, proc.stdout, proc.stderr)
        assert 'FPS' not in proc.stdout

    verify(0, 'fast', 'eco')
    verify(0, 'mixed', 'eco', 'fast')
    verify(1, 'empty')
    verify(1, 'fast')
    verify(1, 'eco')
    verify(1, 'mixed')
    verify(1, 'short', 'short', 'eco')
    valid = (loc / 'fast').read_text()
    for before, after in [('60 Hz', '30 Hz'), ('p95 17', 'p95 12'), ('p99 17', 'p99 70'),
                          ('0,00%', '0,01%'), ('0 ritardi', '36001 ritardi'),
                          ('10 min', '9 min'), ('0 s\n', '60 s\n'), ('Oltre 25', 'Oltre 50'),
                          ('Instruments', 'x')]:
        assert before in valid
        (loc / 'bad').write_text(valid.replace(before, after, 1))
        verify(2, 'fast', 'eco', 'bad')
    print('16 synthetic scenarios passed, including nine corrupted exports')
