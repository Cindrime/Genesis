#!/bin/bash
# Run only against a fresh, disposable iPhone simulator. Upload no app or test bundle.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
out="$PWD/DerivedData/Checks/Journey"
mkdir -p "$out"
runtime=$(xcrun simctl list runtimes -j | python3 Tools/Release/runtime.py)
echo "Using $runtime"
phone=$(xcrun simctl create GenesisQA com.apple.CoreSimulator.SimDeviceType.iPhone-14-Pro-Max "$runtime")
trap 'xcrun simctl shutdown "$phone" || true; xcrun simctl delete "$phone"' EXIT
xcrun simctl boot "$phone"
xcrun simctl bootstatus "$phone" -b
status=0
extra=(COMPILER_INDEX_STORE_ENABLE=NO)
if [[ "${GENESIS_REFERENCE:-0}" == 1 ]]; then
  extra+=("SWIFT_ACTIVE_COMPILATION_CONDITIONS=GENESIS_REFERENCE")
elif [[ "${GENESIS_COMPACT:-0}" == 1 ]]; then
  extra+=("SWIFT_ACTIVE_COMPILATION_CONDITIONS=GENESIS_COMPACT")
fi
xcodebuild -project Genesis.xcodeproj -scheme GenesisJourney -configuration Release -only-testing:GenesisUITests/GenesisJourney \
  -destination "id=$phone" -derivedDataPath "$work/build" -parallel-testing-enabled NO \
  -resultBundlePath "$work/run.xcresult" "${extra[@]}" test || status=$?
if [[ "$status" != 0 ]]; then
  xcrun simctl io "$phone" screenshot "$out/failure.png" || true
fi
if [[ -d "$work/run.xcresult" ]]; then
  xcrun xcresulttool export attachments --path "$work/run.xcresult" --output-path "$out/attachments"
fi
if [[ "$status" != 0 ]]; then exit "$status"; fi
python3 Tools/Release/bundle.py "$work/build/Build/Products/Release-iphonesimulator/Genesis.app"
data=$(xcrun simctl get_app_container "$phone" it.cindrime.genesis data)
cmp "$data/Documents/ocean-v1.json" "$data/Documents/ocean-v1.backup.json"
python3 - "$data/Documents/ocean-v1.json" <<'PY'
import json, sys
save = json.load(open(sys.argv[1]))
w = save['world']
assert save['version'] == 2 and w['tick'] > 0 and w['animals'][0]['hp'] > 0
print('Mirrored living archive after relaunch at tick', w['tick'])
PY
# An accessible button cannot prove that the animated creature was rendered.
xcrun swiftc -O Tools/ColdLaunch/Region.swift -o "$work/region"
python3 Tools/ColdLaunch/check.py "$out" "$work/region" | tee "$out/light.txt"
# Check the impact colours even if no attacker reached the player in this dive.
bash Tools/Release/metal-simulator.sh "$phone" | tee "$out/mantle.txt"
grep -q '^Verified 32 Metal samples$' "$out/mantle.txt"
