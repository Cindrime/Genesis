#!/bin/bash
# Only called on the dedicated, disposable simulator created by simulator.sh.
set -euo pipefail
phone="$1"
bundle=it.cindrime.genesis
out=DerivedData/NativeControls
mkdir -p "$out"
xcrun simctl install "$phone" DerivedData/Build/Products/Debug-iphonesimulator/Genesis.app
data=$(xcrun simctl get_app_container "$phone" "$bundle" data)
modes=(empty basic unlit custom skin lean)
if [[ "${GENESIS_CONTROLS:-0}" == 2 ]]; then
  modes=(flat drift plume spring paired menu noBlit noDrift both sea)
fi
for mode in "${modes[@]}"; do
  echo "Control $mode"
  if launch=$(xcrun simctl launch "$phone" "$bundle" --native-control "$mode"); then
    for ((n=0;n<24;n++)); do
      if [[ -s "$data/Documents/$mode.jpg" ]]; then break; fi
      sleep 1
    done
    for suffix in log jpg; do
      if [[ -s "$data/Documents/$mode.$suffix" ]]; then
        cp "$data/Documents/$mode.$suffix" "$out/"
      fi
    done
    if [[ -s "$out/$mode.log" ]]; then cat "$out/$mode.log"; fi
    if [[ -s "$out/$mode.jpg" ]]; then
      echo "$mode produced snapshot"
    else
      echo "$mode produced no snapshot"
      python3 Tools/Release/crash.py "$HOME/Library/Logs/DiagnosticReports" "${launch##* }" > "$out/$mode-termination.txt"
    fi
    xcrun simctl terminate "$phone" "$bundle" || true
  fi
done
xcrun simctl uninstall "$phone" "$bundle"
