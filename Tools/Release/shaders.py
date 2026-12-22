"""Small static preflight for identifiers reserved by Metal. Xcode is authoritative."""
from pathlib import Path
import re
types=r"\b(?:auto|bool|(?:half|float|u?int|u?short|u?char)(?:[234](?:x[234])?)?)\s+"
reserved=r"(?:thread|threadgroup|threadgroup_imageblock|device|constant|kernel|vertex|fragment|sampler|metal|half|float|bool|int|template|operator|class|static|namespace)"
def conflicts(text):
    source=re.sub(r'//[^\n]*|/\*.*?\*/','',text,flags=re.S)
    return re.findall(types+'('+reserved+r')\b',source)
assert conflicts('float thread = 0; float2 half = 1;') == ['thread','half']
assert not conflicts('// float thread\nfloat filament; half4 edge;')
for path in sorted(Path('App').glob('*.metal')) + [Path('App/Chromatophore.h')]:
    bad=conflicts(path.read_text())
    if bad: raise SystemExit(f'{path} reserved local names: {bad}')
print("Metal local identifier preflight passed.")
