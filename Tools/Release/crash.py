"""Summarize only Genesis crash frames on the temporary runner, without full reports."""
from pathlib import Path
import json
import sys

files = sorted(Path(sys.argv[1]).glob('Genesis-*.ips'), key=lambda p:p.stat().st_mtime)
pid = sys.argv[2] if len(sys.argv) > 2 else ""
found = False
for report in reversed(files if pid else files[-2:]):
    try:
        log = json.loads(report.read_text().split('\n',1)[1])
    except (ValueError, IndexError, OSError):
        continue
    if log.get('procName') != 'Genesis': continue
    if pid and str(log.get("pid")) != pid: continue
    found = True
    print('Exception', log.get('exception',{}).get('type'),log.get('exception',{}).get('signal'))
    end = log.get('termination',{})
    print('Termination',end.get('namespace'),end.get('code'))
    stack = log.get('lastExceptionBacktrace') or next((t.get('frames') for t in log.get('threads',[]) if t.get('triggered')),[]) or []
    images = log.get('usedImages',[])
    for frame in stack[:22]:
        index=frame.get('imageIndex',-1)
        name=images[index].get('name') if 0<=index<len(images) else '?'
        print(name, str(frame.get('symbol',''))[:180], frame.get('imageOffset'))
    if pid: break
if not found:
    print('No host crash report for Genesis')
