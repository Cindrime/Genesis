#!/bin/bash
# Smoke test on a new disposable simulator. Never install on a user's existing device.
set -euo pipefail
cd "$(dirname "$0")/.."
source Tools/record.sh
mkdir -p DerivedData/Checks
runtime=$(xcrun simctl list runtimes -j | python3 Tools/Release/runtime.py)
echo "Using $runtime"
phone=$(xcrun simctl create GenesisQA com.apple.CoreSimulator.SimDeviceType.iPhone-14-Pro-Max "$runtime")
finish_simulation() {
  local result=$?
  set +e
  abort_recording
  if [[ -s "${runPath:-}" ]]; then
    container=$(cat "$runPath")
    for report in launch-trace.txt failure.txt; do
      if [[ -s "$container/Documents/$report" ]]; then
        cp "$container/Documents/$report" DerivedData/Checks/
        cat "DerivedData/Checks/$report"
      fi
    done
    if [[ $result != 0 && "${suite:-0}" == 0 ]]; then
      xcrun simctl io "$phone" screenshot DerivedData/Checks/interruption.png
      python3 Tools/Release/crash.py "$HOME/Library/Logs/DiagnosticReports" "$(cat DerivedData/Checks/launch.pid 2>/dev/null || true)" > DerivedData/Checks/termination.txt
      cat DerivedData/Checks/termination.txt
    fi
  fi
  xcrun simctl shutdown "$phone" || true
  xcrun simctl delete "$phone"
  exit "$result"
}
trap finish_simulation EXIT
xcrun simctl boot "$phone"
extra=(COMPILER_INDEX_STORE_ENABLE=NO)
if [[ "${GENESIS_REFERENCE:-0}" == 1 ]]; then
  [[ "${1:-}" == --chapter-20 || "${1:-}" == --chapter-1[1-9] || "${1:-}" == --suite ]] || exit 2
  extra+=("SWIFT_ACTIVE_COMPILATION_CONDITIONS=DEBUG GENESIS_REFERENCE")
fi
if [[ "${GENESIS_REFERENCE:-0}" == 1 || "${1:-}" == --chapter-* || "${1:-}" == --suite ]]; then
  extra+=(SWIFT_OPTIMIZATION_LEVEL=-O SWIFT_COMPILATION_MODE=wholemodule)
fi
xcodebuild -project Genesis.xcodeproj -scheme Genesis -configuration Debug \
  "${extra[@]}" -destination "id=$phone" -derivedDataPath "$PWD/DerivedData" CODE_SIGNING_ALLOWED=NO build
xcrun simctl bootstatus "$phone" -b
if [[ "${1:-}" == --portrait ]]; then
  bash Tools/Release/portrait.sh "$phone"
  exit 0
fi
# A Metal test gets its own process. Even an unavailable device or a
# failure before readback must not suppress the normal ARView attempt.
if [[ "${GENESIS_METAL_CHECK:-0}" == 1 ]]; then
  echo "$runtime" > DerivedData/ios-runtime.txt
  if ! bash Tools/Release/metal-simulator.sh "$phone" > DerivedData/metal-check.txt 2>&1; then
    echo "Metal probe unsuccessful. Proceeding to the ordinary app."
  fi
  cat DerivedData/metal-check.txt
fi
if [[ "${GENESIS_CONTROLS:-0}" != 0 ]]; then
  bash Tools/Release/controls.sh "$phone"
fi
app=it.cindrime.genesis
# Every run is scoped to the freshly created GenesisQA device above.
# A subshell gives each chapter its own recording trap and failure status.
capture_session() (
set -euo pipefail
trap abort_recording EXIT
xcrun simctl install "$phone" DerivedData/Build/Products/Debug-iphonesimulator/Genesis.app
container=$(xcrun simctl get_app_container "$phone" "$app" data)
printf '%s\n' "$container" > "$runPath"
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
          start_recording "$out/$stage.mp4"
        elif [[ "$stage" == replenish || "$stage" == crest08 ]]; then
          stop_recording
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
if [[ "${1:-}" =~ ^--chapter-[0-9][0-9]$ ]]; then
  docs="$container/Documents"
  args=(--genesis-check "$1")
  if [[ "${GENESIS_COMPACT:-0}" == 1 ]]; then
    echo "Compact RealityKit scene in the full-resolution SwiftUI interface"
    args+=(--compact-scene)
  fi
  launch=$(xcrun simctl launch "$phone" "$app" "${args[@]}")
  echo "$launch"
  echo "${launch##* }" > DerivedData/Checks/launch.pid
  for ((n=0;n<150;n++)); do
    if [[ -s "$docs/failure.txt" ]]; then cat "$docs/failure.txt"; exit 1; fi
    if [[ -s "$docs/chapter.txt" ]]; then break; fi
    sleep 1
  done
  test -s "$docs/chapter.txt"
  stages=()
  while IFS= read -r name; do
    [[ "$name" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 1
    stages+=("$name")
  done < "$docs/chapter.txt"
  [[ "${#stages[@]}" -ge 2 && "${stages[0]}" == warmup ]]
  cp "$docs/chapter.txt" DerivedData/Checks/
elif [[ "${1:-}" == "--performance" ]]; then
  mkdir -p "$container/Documents"
  cp Tools/Ascent/ascent-2033.json "$container/Documents/"
  xcrun simctl launch "$phone" "$app" --genesis-check --performance
  stages=(perfSetup perfHigh perfLow perfGallery perfPhoto perfBack perfRise perfReport)
elif [[ "${1:-}" == "--titans" ]]; then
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
  stages=(setup bud restored recovered growing lastMolt mature)
elif [[ "${1:-}" == "--deep" ]]; then
  xcrun simctl launch "$phone" "$app" --genesis-check --depth-fixtures
  stages=(setup mother leviathan warning devourer ancient lastMolt fin tendril thorn shell volt veil antenna repair largeText)
else
  xcrun simctl launch "$phone" "$app" --genesis-check
  stages=(origin swim lab molt fins journal forestScene forestCensus deepScene deepCensus)
fi
for stage in "${stages[@]}"; do
  echo "Waiting for $stage"
  for ((n=0;n<190;n++)); do
    if (( n % 30 == 0 )) && [[ -s "$container/Documents/launch-trace.txt" ]]; then
      cp "$container/Documents/launch-trace.txt" DerivedData/Checks/
      tail -1 DerivedData/Checks/launch-trace.txt
    fi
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
  if [[ "$stage" == silverPrint ]]; then cp "$container/Documents/silver-print.jpg" DerivedData/Checks/; fi
  if [[ "${1:-}" == --chapter-* && "$stage" != warmup ]]; then
    test -s "$container/Documents/$stage.report"
    cp "$container/Documents/$stage.report" DerivedData/Checks/
    echo "Verified $stage: $(cat "$container/Documents/$stage.report")"
  fi
  if [[ "${1:-}" == --chapter-20 ]]; then
    case "$stage" in
      warmup) start_recording DerivedData/Checks/Metamorfosi.mp4 ;;
      strike20) stop_recording ;;
      passage20) start_recording DerivedData/Checks/Awakening.mp4 ;;
      roots20) stop_recording ;;
    esac
  fi
  case "$stage" in
    perfBack|jet|sail|waveAim|waveRetry) start_recording "DerivedData/Checks/$stage.mp4" ;;
    sector) start_recording DerivedData/Checks/evade.mp4 ;;
    flank) start_recording DerivedData/Checks/counter.mp4 ;;
    origin) start_recording DerivedData/Checks/genesis.mp4 ;;
    perfRise|jetSwim|sailSwim|waveHit|waveClear|evaded|counterLoss|journal) stop_recording ;;
  esac
  if [[ "$stage" == perfReport ]]; then
    cp "$container/Documents/"{rise.json,intervals.txt,perf*.csv} DerivedData/Checks/
    test -s DerivedData/Checks/perfBack.mp4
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
  if [[ "${1:-}" == "--restart" ]]; then
    docs="$container/Documents"
    case "$stage" in
      restored)
        xcrun simctl terminate "$phone" "$app"
        cmp DerivedData/Checks/pre-restart.json "$docs/ocean-v1.json"
        cmp "$docs/ocean-v1.json" "$docs/ocean-v1.backup.json"
        # This is the disposable simulator created above. Never touch a real save.
        printf '{"version":2,"world":' > "$docs/ocean-v1.json"
        xcrun simctl launch "$phone" "$app" --genesis-check --after-damage
        continue ;;
      recovered)
        cmp DerivedData/Checks/pre-restart.json "$docs/ocean-v1.backup.json"
        start_recording DerivedData/Checks/Recovery.mp4 ;;
      mature)
        stop_recording
        cmp "$docs/ocean-v1.json" "$docs/ocean-v1.backup.json"
        python3 - "$docs" <<'PYTHON'
import json, sys
from pathlib import Path
docs = Path(sys.argv[1])
damaged, = docs.glob('ocean-damaged-*.json')
assert damaged.read_bytes() == b'{"version":2,"world":'
before = json.loads(Path('DerivedData/Checks/pre-restart.json').read_bytes())['world']
after = json.loads((docs / 'ocean-v1.json').read_bytes())['world']
assert before['mutations'] == after['mutations'] and len(after['mutations']) == 16
assert before['animals'][0]['dna'] == after['animals'][0]['dna']
assert before['animals'][0]['action'] != after['animals'][0]['action']
print('Recovered final molt. Both copies match, all 16 mutations retained, original quarantined.')
PYTHON
        ;;
    esac
  fi
  if [[ "$stage" == repair ]]; then
    xcrun simctl ui "$phone" content_size extra-extra-extra-large
    sleep 1
  fi
  touch "$container/Documents/$stage.continue"
done
)

runPath=$(mktemp)
if [[ "${1:-}" == "--suite" ]]; then
  for n in {11..20}; do test ! -e "DerivedData/Run-$n" || exit 1; done
  test -z "$(ls -A DerivedData/Checks)" || exit 1
fi
if [[ "${1:-}" != "--suite" ]]; then
  capture_session "$@"
  exit 0
fi

# One boot, one build, ten clean installs. Preserve reports even if a later
# chapter fails. Stop early only for an unavailable first frame or a crash
# before chapter registration, common to every scene.
suite=1
result=0
chapters=(20 11 12 13 14 15 16 17 18 19)
case "${GENESIS_PART:-all}" in
  early) chapters=(11 12 13 14 15) ;;
  late) chapters=(16 17 18 19) ;;
  all) ;;
  *) exit 2 ;;
esac
for chapter in "${chapters[@]}"; do
  echo "Starting chapter $chapter"
  : > "$runPath"
  set +e
  capture_session "--chapter-$chapter"
  status=$?
  set -e
  container=$(cat "$runPath")
  if [[ -n "$container" ]]; then
    for report in launch-trace.txt failure.txt; do
      if [[ -s "$container/Documents/$report" ]]; then
        cp "$container/Documents/$report" DerivedData/Checks/
        cat "DerivedData/Checks/$report"
      fi
    done
  fi
  if [[ "$status" != 0 ]]; then
    result=1
    xcrun simctl io "$phone" screenshot DerivedData/Checks/interruption.png || true
    python3 Tools/Release/crash.py "$HOME/Library/Logs/DiagnosticReports" "$(cat DerivedData/Checks/launch.pid 2>/dev/null || true)" > DerivedData/Checks/termination.txt
    cat DerivedData/Checks/termination.txt
  fi
  mv DerivedData/Checks "DerivedData/Run-$chapter"
  mkdir DerivedData/Checks
  echo "Chapter $chapter exited with $status"
  if [[ ! -s "DerivedData/Run-$chapter/chapter.txt" ]]; then
    result=1
    break
  fi
  # Only uninstall from the isolated temporary simulator created by this script.
  xcrun simctl uninstall "$phone" "$app"
done
: > "$runPath"
if [[ "${GENESIS_METAL_CHECK:-0}" == 1 ]]; then
  grep -q '^Verified 30 Metal samples$' DerivedData/metal-check.txt || result=1
fi
exit "$result"
