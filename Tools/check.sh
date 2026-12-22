#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 Tools/Release/project.py
python3 Tools/Release/shaders.py
swift test
swift test -c release
swiftc -frontend -parse App/*.swift UITests/*.swift
plutil -lint -- Genesis.xcodeproj/project.pbxproj App/PrivacyInfo.xcprivacy
if ! command -v xcodebuild >/dev/null; then
  echo 'SKIP Apple SDK, Metal e build per iPhone richiedono Xcode.'
  exit 0
fi
xcodebuild -project Genesis.xcodeproj -scheme GenesisDevice -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath "$PWD/DerivedData" \
  CODE_SIGNING_ALLOWED=NO build
python3 Tools/Release/bundle.py DerivedData/Build/Products/Release-iphoneos/Genesis.app
python3 Tools/Release/platform.py DerivedData/Build/Products/Release-iphoneos/Genesis.app
