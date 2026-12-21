"""Fail before macOS if a shared scheme is missing or links to the wrong product."""
from pathlib import Path
import re
import xml.etree.ElementTree as xml

project = Path('Genesis.xcodeproj')
objects = (project / 'project.pbxproj').read_text()
schemes = project / 'xcshareddata/xcschemes'
for scheme, targets in [('Genesis', ['Genesis']), ('GenesisDevice', ['Genesis']),
                        ('GenesisJourney', ['Genesis', 'GenesisUITests'])]:
    root = xml.parse(schemes / (scheme + '.xcscheme'))
    refs = root.findall('BuildAction/BuildActionEntries/BuildActionEntry/BuildableReference')
    assert [ref.get('BlueprintName') for ref in refs] == targets
    for ref in root.iter('BuildableReference'):
        name = ref.get('BlueprintName')
        assert name in targets and ref.get('ReferencedContainer') == 'container:Genesis.xcodeproj'
        target = ref.get('BlueprintIdentifier')
        match = re.search(rf'{target} = \{{\s*isa = PBXNativeTarget;([^}}]+)\}};', objects)
        assert match and f'name = {name};' in match[1], name
        product = re.search(r'productReference = ([0-9A-F]+);', match[1])[1]
        assert re.search(rf'{product} = \{{isa = PBXFileReference;[^}}]*path = {re.escape(ref.get("BuildableName"))};', objects)
    if scheme == 'GenesisDevice':
        entry = root.find('BuildAction/BuildActionEntries/BuildActionEntry')
        assert entry.get('buildForRunning') == entry.get('buildForProfiling') == 'YES'
        assert entry.get('buildForTesting') == entry.get('buildForArchiving') == 'NO'
        for key in ['LaunchAction', 'ProfileAction']:
            action = root.find(key)
            assert action.get('buildConfiguration') == 'Release', key
            assert action.find('BuildableProductRunnable/BuildableReference').get('BuildableName') == 'Genesis.app'
            assert not list(action.iter('CommandLineArgument')) and not list(action.iter('EnvironmentVariable'))
        launch = root.find('LaunchAction')
        assert launch.get('selectedDebuggerIdentifier') == ''
        assert launch.get('selectedLauncherIdentifier') == 'Xcode.IDEFoundation.Launcher.PosixSpawn'
        assert root.find('ProfileAction').get('shouldUseLaunchSchemeArgsEnv') == 'NO'
        assert not list(root.iter('ExecutionAction'))
    if scheme == 'GenesisJourney':
        assert root.find('TestAction').get('buildConfiguration') == 'Release'
        assert root.find('.//TestableReference/BuildableReference').get('BlueprintName') == 'GenesisUITests'
    print('Shared scheme verified:', scheme)
