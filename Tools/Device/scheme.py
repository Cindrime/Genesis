"""Mutation tests for the Xcode scheme verifier, isolated from the real project."""
from pathlib import Path
import shutil
import subprocess as sp
import sys
import tempfile
import xml.etree.ElementTree as xml

root = Path(__file__).resolve().parents[2]


def verify(folder):
    return sp.run([sys.executable, root / 'Tools/Release/project.py'], cwd=folder,
                  stdout=sp.PIPE, stderr=sp.PIPE, text=True)


with tempfile.TemporaryDirectory() as work:
    loc = Path(work)
    src = root / 'Genesis.xcodeproj'
    project = loc / src.name
    schemes = 'xcshareddata/xcschemes'
    shutil.copytree(src / schemes, project / schemes)
    shutil.copyfile(src / 'project.pbxproj', project / 'project.pbxproj')
    device = project / schemes / 'GenesisDevice.xcscheme'
    original = device.read_bytes()
    baseline = verify(loc)
    assert baseline.returncode == 0, baseline.stderr

    for action, key, value in [
        ('LaunchAction', 'buildConfiguration', 'Debug'),
        ('ProfileAction', 'buildConfiguration', 'Debug'),
        ('LaunchAction', 'selectedDebuggerIdentifier', 'Xcode.DebuggerFoundation.Debugger.LLDB'),
        ('LaunchAction', 'selectedLauncherIdentifier', 'Xcode.DebuggerFoundation.Launcher.LLDB'),
        ('ProfileAction', 'shouldUseLaunchSchemeArgsEnv', 'YES'),
        ('BuildAction/BuildActionEntries/BuildActionEntry', 'buildForRunning', 'NO'),
        ('BuildAction/BuildActionEntries/BuildActionEntry', 'buildForProfiling', 'NO'),
        ('LaunchAction', 'CommandLineArgument', '--genesis-check'),
        ('ProfileAction', 'EnvironmentVariable', 'DYLD_INSERT_LIBRARIES'),
        ('BuildAction', 'ExecutionAction', 'Script'),
    ]:
        tree = xml.fromstring(original)
        element = tree.find(action)
        if key in ['CommandLineArgument', 'EnvironmentVariable', 'ExecutionAction']:
            xml.SubElement(element, key, {'value': value})
        else:
            assert element.get(key) != value
            element.set(key, value)
        device.write_bytes(xml.tostring(tree))
        result = verify(loc)
        assert result.returncode != 0 and 'AssertionError' in result.stderr, (action, key, result)
    print('Release scheme accepted, ten altered schemes rejected')
