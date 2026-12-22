#!/bin/bash
# Run the complete SwiftPM suite in the iOS simulator process, without loading
# RealityKit. A separate directory keeps the app project and its schemes out.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
mkdir "$work/Genesis"
cp -R Package.swift Core Tests "$work/Genesis/"
cd "$work/Genesis"
runtime=$(xcrun simctl list runtimes -j | python3 -c 'import json,sys
allR=[r for r in json.load(sys.stdin)["runtimes"] if r["isAvailable"] and "iOS-" in r["identifier"] and int(r["version"].split(".")[0])>=18]
print(max(allR,key=lambda r:tuple(map(int,r["version"].split("."))))["identifier"])')
phone=$(xcrun simctl create GenesisCoreQA com.apple.CoreSimulator.SimDeviceType.iPhone-14-Pro-Max "$runtime")
trap 'xcrun simctl shutdown "$phone" || true; xcrun simctl delete "$phone"' EXIT
xcrun simctl boot "$phone"
xcodebuild -list -json > "$work/schemes.json"
cat "$work/schemes.json"
scheme=$(python3 - "$work/schemes.json" <<'PY'
import json,sys
listing = json.load(open(sys.argv[1]))
schemes = listing.get("workspace",listing.get("project",{})).get("schemes",[])
print(next(name for name in ["Genesis-Package","GenesisCore","Genesis","GenesisTests"] if name in schemes))
PY
)
xcrun simctl bootstatus "$phone" -b
xcodebuild -scheme "$scheme" -configuration Debug -destination "id=$phone" \
  -derivedDataPath "$work/build" -parallel-testing-enabled NO IPHONEOS_DEPLOYMENT_TARGET=18.0 \
  COMPILER_INDEX_STORE_ENABLE=NO test | tee "$work/output.log"
python3 - "$work/output.log" <<'PY'
from pathlib import Path
import re,sys
log=Path(sys.argv[1]).read_text()
cases=re.findall(r"Test Case '-\[[^\]]+ (test\w+)\]' passed",log)
expected=sum(len(re.findall(r"\bfunc test\w+\(",s.read_text())) for s in Path('Tests').rglob('*.swift'))
assert expected>=288 and len(cases)>=expected,(len(cases),expected)
print('Verified iOS Simulator XCTest count', len(cases))
PY
