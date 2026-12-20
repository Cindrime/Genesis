#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
swift test
swift test -c release
swiftc -frontend -parse App/*.swift
plutil -lint -- Genesis.xcodeproj/project.pbxproj
if ! command -v xcodebuild >/dev/null; then
  echo 'SKIP Apple SDK, Metal e build per iPhone richiedono Xcode.'
  exit 0
fi
xcodebuild -project Genesis.xcodeproj -scheme Genesis -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath "$PWD/DerivedData" \
  CODE_SIGNING_ALLOWED=NO build
