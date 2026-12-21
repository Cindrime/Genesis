#!/bin/bash
# Smoke test on a new disposable simulator. Never install on a user's existing device.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p DerivedData/Checks
runtime=$(xcrun simctl list runtimes -j | python3 -c 'import json,sys
allR=[r for r in json.load(sys.stdin)["runtimes"] if r["isAvailable"] and "iOS-" in r["identifier"] and int(r["version"].split(".")[0])>=18]
print(max(allR,key=lambda r:tuple(map(int,r["version"].split("."))))["identifier"])')
phone=$(xcrun simctl create GenesisQA com.apple.CoreSimulator.SimDeviceType.iPhone-14-Pro-Max "$runtime")
trap 'xcrun simctl shutdown "$phone" || true; xcrun simctl delete "$phone"' EXIT
xcrun simctl boot "$phone"
xcodebuild -project Genesis.xcodeproj -scheme Genesis -configuration Debug \
  COMPILER_INDEX_STORE_ENABLE=NO -destination "id=$phone" -derivedDataPath "$PWD/DerivedData" CODE_SIGNING_ALLOWED=NO build
xcrun simctl bootstatus "$phone" -b
app=it.cindrime.genesis
xcrun simctl install "$phone" DerivedData/Build/Products/Debug-iphonesimulator/Genesis.app
container=$(xcrun simctl get_app_container "$phone" "$app" data)
if [[ "${1:-}" == "--presentation" || "${1:-}" == "--guide" ]]; then
  docs="$container/Documents"
  mkdir -p "$docs"
  cp Tools/Ascent/ascent-2033.json "$docs/"
  for size in large extra-extra-extra-large accessibility-medium; do
    out="DerivedData/Checks/$size"
    mkdir -p "$out"
    xcrun simctl ui "$phone" content_size "$size"
    if [[ "$1" == "--guide" ]]; then
      xcrun simctl launch "$phone" "$app" --genesis-check --guide-only
      stages=(guideSetup compass replenish)
    else
      xcrun simctl launch "$phone" "$app" --genesis-check --presentation-check
      stages=(setup bud restored growing mature journal08 origin08 first08 middle08 apex08 crest08 viewfinder exported lab08 compass replenish)
    fi
    for stage in "${stages[@]}"; do
      echo "Waiting for $size / $stage"
      for ((n=0;n<65;n++)); do
        if [[ -s "$docs/failure.txt" ]]; then
          cat "$docs/failure.txt"
          xcrun simctl io "$phone" screenshot "$out/failure.png"
          exit 1
        fi
        if [[ -s "$docs/$stage.ready" ]]; then break; fi
        sleep 1
      done
      xcrun simctl io "$phone" screenshot "$out/$stage.png"
      test -s "$docs/$stage.ready"
      if [[ "$stage" == bud ]]; then
        xcrun simctl terminate "$phone" "$app"
        cp "$docs/ocean-v1.json" "$out/pre-restart.json"
        xcrun simctl launch "$phone" "$app" --genesis-check --presentation-check --after-restart
        continue
      fi
      if [[ "$size" == large ]]; then
        if [[ "$stage" == compass || "$stage" == origin08 ]]; then
          xcrun simctl io "$phone" recordVideo --codec=h264 "$out/$stage.mp4" &
          recording=$!
          sleep 2
        elif [[ "$stage" == replenish || "$stage" == crest08 ]]; then
          kill -INT "$recording" || true
          wait "$recording" || true
        fi
      fi
      if [[ "$stage" == replenish ]]; then
        xcrun simctl terminate "$phone" "$app"
        break
      fi
      touch "$docs/$stage.continue"
    done
    mkdir -p "$out/markers"
    mv "$docs/"*.ready "$docs/"*.continue "$out/markers/"
    if [[ "$1" == "--presentation" ]]; then
      cp "$docs/"{photograph.jpg,adult.json} "$out/"
    fi
    cp "$docs/"{harvest.json,category.txt} "$out/"
    cat "$out/category.txt"
  done
  test -s DerivedData/Checks/large/compass.mp4
  if [[ "$1" == "--presentation" ]]; then test -s DerivedData/Checks/large/origin08.mp4; fi
  python3 - <<'PY'
from pathlib import Path
texts = set()
for size, suffix in [("large", "L"), ("extra-extra-extra-large", "XXXL"), ("accessibility-medium", "AccessibilityM")]:
    path = Path("DerivedData/Checks", size)
    value = (path/"category.txt").read_text()
    assert value.endswith(suffix), (size, value)
    texts.add(value)
assert len(texts) == 3
PY
  exit 0
fi
if [[ "${1:-}" == "--titans" ]]; then
  xcrun simctl launch "$phone" "$app" --genesis-check --titan-check
  stages=(titanSetup spores vortex lungeAim lungeHit twinWarnings stillWater waveAim waveHit waveRetry waveClear)
elif [[ "${1:-}" == "--contact" ]]; then
  xcrun simctl launch "$phone" "$app" --genesis-check --contact-check
  stages=(contactSetup forestContact deepContact struck sector evaded approach burn headOn flank counterLoss)
elif [[ "${1:-}" == "--fins" ]]; then
  xcrun simctl launch "$phone" "$app" --genesis-check --fin-check
  stages=(compare before half jet jetSwim sail sailSwim bud restored growing lastMolt mature)
elif [[ "${1:-}" == "--restart" ]]; then
  xcrun simctl launch "$phone" "$app" --genesis-check --before-restart
  stages=(setup bud restored growing lastMolt mature)
elif [[ "${1:-}" == "--deep" ]]; then
  xcrun simctl launch "$phone" "$app" --genesis-check --depth-fixtures
  stages=(setup mother leviathan warning devourer ancient lastMolt fin tendril thorn shell volt veil antenna repair largeText)
else
  xcrun simctl launch "$phone" "$app" --genesis-check
  stages=(origin swim lab molt fins journal forestScene forestCensus deepScene deepCensus)
fi
for stage in "${stages[@]}"; do
  for ((n=0;n<90;n++)); do
    if [[ -s "$container/Documents/failure.txt" ]]; then
      cat "$container/Documents/failure.txt"
      xcrun simctl io "$phone" screenshot "DerivedData/Checks/failure.png"
      exit 1
    fi
    if [[ -s "$container/Documents/$stage.ready" ]]; then break; fi
    sleep 1
  done
  xcrun simctl io "$phone" screenshot "DerivedData/Checks/$stage.png"
  test -s "$container/Documents/$stage.ready"
  if [[ "$stage" == jet || "$stage" == sail ]]; then
    xcrun simctl io "$phone" recordVideo --codec=h264 "DerivedData/Checks/$stage.mp4" &
    take=$!
    sleep 2
  elif [[ "$stage" == jetSwim || "$stage" == sailSwim ]]; then
    kill -INT "$take" || true
    wait "$take" || true
    test -s "DerivedData/Checks/${stage%Swim}.mp4"
  fi
  if [[ "$stage" == waveAim || "$stage" == waveRetry ]]; then
    xcrun simctl io "$phone" recordVideo --codec=h264 "DerivedData/Checks/$stage.mp4" &
    titanRecorder=$!
    sleep 2
  elif [[ "$stage" == waveHit || "$stage" == waveClear ]]; then
    kill -INT "$titanRecorder" || true
    wait "$titanRecorder" || true
    if [[ "$stage" == waveHit ]]; then
      test -s DerivedData/Checks/waveAim.mp4
    else
      test -s DerivedData/Checks/waveRetry.mp4
    fi
  fi
  if [[ "$stage" == sector ]]; then
    xcrun simctl io "$phone" recordVideo --codec=h264 DerivedData/Checks/evade.mp4 &
    recorder=$!
    sleep 2
  fi
  if [[ "$stage" == evaded ]]; then
    kill -INT "$recorder" || true
    wait "$recorder" || true
    test -s DerivedData/Checks/evade.mp4
  fi
  if [[ "$stage" == flank ]]; then
    xcrun simctl io "$phone" recordVideo --codec=h264 DerivedData/Checks/counter.mp4 &
    recorder=$!
    sleep 2
  fi
  if [[ "$stage" == counterLoss ]]; then
    kill -INT "$recorder" || true
    wait "$recorder" || true
    test -s DerivedData/Checks/counter.mp4
  fi
  if [[ "$stage" == origin ]]; then
    xcrun simctl io "$phone" recordVideo --codec=h264 DerivedData/Checks/genesis.mp4 &
    recorder=$!
    sleep 2
  fi
  if [[ "$stage" == journal ]]; then
    kill -INT "$recorder" || true
    wait "$recorder" || true
    test -s DerivedData/Checks/genesis.mp4
  fi
  if [[ "$stage" == deepCensus ]]; then
    cp "$container/Documents/"census-{48,132}.csv DerivedData/Checks/
  fi
  if [[ "$stage" == bud ]]; then
    cp "$container/Documents/ocean-v1.json" DerivedData/Checks/pre-restart.json
    xcrun simctl terminate "$phone" "$app"
    xcrun simctl launch "$phone" "$app" --genesis-check --after-restart
    continue
  fi
  if [[ "$stage" == repair ]]; then
    xcrun simctl ui "$phone" content_size extra-extra-extra-large
    sleep 1
  fi
  touch "$container/Documents/$stage.continue"
done
