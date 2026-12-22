#!/bin/bash
# Run only against a fresh, disposable iPhone simulator. Upload no app or test bundle.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
out="$PWD/DerivedData/Checks/Vivaio"
mkdir -p "$out"
runtime=$(xcrun simctl list runtimes -j | python3 -c 'import json,sys
allR=[r for r in json.load(sys.stdin)["runtimes"] if r["isAvailable"] and "iOS-" in r["identifier"] and int(r["version"].split(".")[0])>=18]
print(max(allR,key=lambda r:tuple(map(int,r["version"].split("."))))["identifier"])')
phone=$(xcrun simctl create GenesisQA com.apple.CoreSimulator.SimDeviceType.iPhone-14-Pro-Max "$runtime")
trap 'xcrun simctl shutdown "$phone" || true; xcrun simctl delete "$phone"' EXIT
xcrun simctl boot "$phone"
xcrun simctl bootstatus "$phone" -b
status=0
testClass=NurseryJourney
settings=(COMPILER_INDEX_STORE_ENABLE=NO)
if [[ "${1:-}" == --free-journey ]]; then
  testClass=FreeJourney
  settings+=("SWIFT_ACTIVE_COMPILATION_CONDITIONS=GENESIS_REFERENCE")
elif [[ "${1:-}" == --recovery ]]; then
  testClass=RecoveryJourney
fi
xcodebuild -project Genesis.xcodeproj -scheme GenesisJourney -configuration Release "-only-testing:GenesisUITests/$testClass" \
  -destination "id=$phone" -derivedDataPath "$work/build" -parallel-testing-enabled NO \
  -resultBundlePath "$work/run.xcresult" "${settings[@]}" test || status=$?
if [[ "$status" != 0 ]]; then
  xcrun simctl io "$phone" screenshot "$out/failure.png" || true
fi
if [[ -d "$work/run.xcresult" ]]; then
  xcrun xcresulttool export attachments --path "$work/run.xcresult" --output-path "$out/attachments"
fi
if [[ "$status" != 0 ]]; then exit "$status"; fi
python3 Tools/Release/bundle.py "$work/build/Build/Products/Release-iphonesimulator/Genesis.app"
