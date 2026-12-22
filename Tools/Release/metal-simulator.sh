#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
phone="$1"
work=$(mktemp -d)
sdk=$(xcrun --sdk iphonesimulator --show-sdk-path)
xcrun --sdk iphonesimulator metal -I App -c Tools/Release/MantleProbe.metal -o "$work/probe.air"
xcrun --sdk iphonesimulator metallib "$work/probe.air" -o "$work/probe.metallib"
xcrun --sdk iphonesimulator swiftc -sdk "$sdk" -target "$(uname -m)-apple-ios18.0-simulator" \
  Tools/Release/MantleProbe.swift -o "$work/probe"
xcrun simctl spawn "$phone" "$work/probe" "$work/probe.metallib"
