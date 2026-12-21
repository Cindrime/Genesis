"""Check the destination compiled into the product and its executable, offline."""
from pathlib import Path
import plistlib
import subprocess as sp
import sys

app = Path(sys.argv[1])
info = plistlib.loads((app / 'Info.plist').read_bytes())
if info.get('CFBundleSupportedPlatforms') != ['iPhoneOS'] or info.get('DTPlatformName') != 'iphoneos':
    sys.exit('GenesisDevice expects a physical iOS target')
binary = app / info['CFBundleExecutable']
archs = sp.check_output(['xcrun', 'lipo', '-archs', binary], text=True).split()
if archs != ['arm64']:
    sys.exit(f'Unexpected iPhone architecture {archs}')
build = sp.check_output(['xcrun', 'vtool', '-show-build', binary], text=True)
rows = [line.split() for line in build.splitlines()]
if ['platform', 'IOS'] not in rows or ['minos', info['MinimumOSVersion']] not in rows:
    sys.exit('Inconsistent iOS load command\n' + build)
print('GenesisDevice verified for iPhoneOS arm64, minimum iOS', info['MinimumOSVersion'])
