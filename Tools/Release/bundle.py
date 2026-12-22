"""Audit the built product without installing or signing it."""
import plistlib
from pathlib import Path
import sys

app = Path(sys.argv[1])
info = plistlib.loads((app / 'Info.plist').read_bytes())
for key, expected in {
    'CFBundleIdentifier': 'it.cindrime.genesis',
    'CFBundleShortVersionString': '2.0.0',
    'CFBundleVersion': '20',
    'CFBundlePackageType': 'APPL',
    'UIDeviceFamily': [1],
    'MinimumOSVersion': '18.0',
}.items():
    assert info.get(key) == expected, (key, info.get(key), expected)
assert set(info['UISupportedInterfaceOrientations']) == {
    'UIInterfaceOrientationLandscapeLeft', 'UIInterfaceOrientationLandscapeRight'}
assert info['CFBundleIcons']['CFBundlePrimaryIcon']['CFBundleIconName'] == 'AppIcon'
assert not any(k.endswith('UsageDescription') for k in info), 'unexpected permission'
for item in ['Assets.car', 'default.metallib', 'PrivacyInfo.xcprivacy']:
    assert (app / item).stat().st_size, item
privacy = plistlib.loads((app / 'PrivacyInfo.xcprivacy').read_bytes())
assert privacy == plistlib.loads(Path('App/PrivacyInfo.xcprivacy').read_bytes())
assert not any(privacy[k] for k in ('NSPrivacyTracking', 'NSPrivacyTrackingDomains',
                                    'NSPrivacyCollectedDataTypes'))
assert not (app / 'PlugIns').exists(), 'unexpected embedded extension or test'
binary = (app / info['CFBundleExecutable']).read_bytes()
for marker in [b'--genesis-check', b'--native-control', b'--compact-scene', b'--after-restart', b'--performance', b'SimulatorCheck', b'--chapter-11', b'TissueCheck']:
    assert marker not in binary, marker
print('Verified', app, 'version', info['CFBundleShortVersionString'], 'build', info['CFBundleVersion'],
      'landscape, icon, shaders, privacy manifest, no simulator harness markers')
