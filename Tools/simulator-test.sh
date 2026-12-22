#!/bin/bash
# Test only the orchestration in a temporary directory, with no simulator or app.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
mkdir -p "$work/Tools/Release" "$work/bin"
cp Tools/{simulator,record}.sh "$work/Tools/"
cp Tools/Release/{runtime,crash}.py "$work/Tools/Release/"
cd "$work"
export PATH="$work/bin:$PATH"
cat > bin/xcodebuild <<'BASH'
#!/bin/bash
echo build >> calls
BASH
cat > bin/xcrun <<'BASH'
#!/bin/bash
set -eu
[[ "$1" == simctl ]]
case "$2" in
  list) echo '{"runtimes":[{"identifier":"iOS-18","version":"18.0","isAvailable":true},{"identifier":"iOS-18-5","version":"18.5","isAvailable":true},{"identifier":"iOS-17","version":"17.5","isAvailable":true}]}' ;;
  create)
    if [[ "${GENESIS_RUNTIME:-latest}" == earliest ]]; then [[ "$5" == iOS-18 ]]
    else [[ "$5" == iOS-18-5 ]]; fi
    echo Disposable ;;
  install) echo install >> calls ;;
  get_app_container) printf "%s/test%s\n" "$PWD" "$(wc -l < calls | tr -d ' ')" ;;
  launch)
    docs="$("$0" simctl get_app_container)/Documents"
    mkdir -p "$docs"
    echo "fixture" > "$docs/launch-trace.txt"
    if [[ "$SCENARIO" == native ]]; then [[ "$7" == --compact-scene ]]; fi
    name="test${6##*-}"
    if [[ "$name" == test20 ]]; then name=strike20; fi
    if [[ "$SCENARIO" == missing ]]; then
      echo unavailable > "$docs/failure.txt"
    else
      printf 'warmup\n%s\n' "$name" > "$docs/chapter.txt"
      touch "$docs/warmup.ready" "$docs/$name.ready"
      echo ok > "$docs/warmup.ready"
      echo ok > "$docs/$name.ready"
      if [[ "$name" != test15 || "$SCENARIO" != fault ]]; then
        echo synthetic > "$docs/$name.report"
      fi
    fi ;;
  io)
    if [[ "$4" == screenshot ]]; then echo fixture > "$5"; exit; fi
    [[ "$4" == recordVideo ]]
    exec python3 -c 'import sys, signal
from pathlib import Path
def stop(*args):
    Path(sys.argv[1]).write_text("fixture")
    sys.exit(0)
signal.signal(signal.SIGINT,stop)
print("Recording started",flush=True)
signal.pause()' "$6" ;;
  boot|bootstatus|uninstall|shutdown|delete) echo "$2" >> calls ;;
  *) exit 2 ;;
esac
BASH
chmod +x bin/*
unset GENESIS_COMPACT GENESIS_CONTROLS GENESIS_PART GENESIS_REFERENCE GENESIS_METAL_CHECK GENESIS_RUNTIME
! echo '{"runtimes":[]}' | python3 Tools/Release/runtime.py >runtime.txt 2>&1
grep -q 'No installed' runtime.txt
! xcrun simctl list runtimes -j | GENESIS_RUNTIME=19.0 python3 Tools/Release/runtime.py >runtime.txt 2>&1
grep -q 'Unavailable' runtime.txt
mkdir Reports
for n in 123 456 789; do
  printf '{}\n{"procName":"Genesis","pid":%d,"exception":{"signal":"SIG%d"}}\n' "$n" "$n" > "Reports/Genesis-$n.ips"
done
python3 Tools/Release/crash.py Reports 123 > report.txt
grep -q SIG123 report.txt
! grep -Eq 'SIG456|SIG789' report.txt
python3 Tools/Release/crash.py Reports 111 | grep -q 'No host crash report'
for SCENARIO in ok fault missing single early late native; do
  export SCENARIO
  mkdir "$SCENARIO"
  cp -R Tools "$SCENARIO/"
  (
    cd "$SCENARIO"
    mode=--suite
    if [[ "$SCENARIO" == single ]]; then mode=--chapter-11; export GENESIS_RUNTIME=earliest; fi
    if [[ "$SCENARIO" == early || "$SCENARIO" == late ]]; then
      export GENESIS_REFERENCE=1 GENESIS_PART="$SCENARIO"
    fi
    if [[ "$SCENARIO" == native ]]; then export GENESIS_PART=late GENESIS_COMPACT=1; fi
    if [[ "$SCENARIO" == early ]]; then export GENESIS_RUNTIME=18.5; fi
    status=0
    bash Tools/simulator.sh "$mode" >log 2>&1 || status=$?
    [[ "$(grep -c ^build calls)" == 1 && "$(grep -c ^delete calls)" == 1 ]]
    case "$SCENARIO" in
      ok) [[ "$status" == 0 && "$(grep -c ^install calls)" == 10 ]]
          test -s DerivedData/Run-20/Metamorfosi.mp4
          for n in {11..19}; do test -s "DerivedData/Run-$n/test$n.report"; done ;;
      fault) [[ "$status" != 0 && -s DerivedData/Run-15/interruption.png && -s DerivedData/Run-19/test19.report ]] ;;
      missing) [[ "$status" != 0 && "$(grep -c ^install calls)" == 1 && -s DerivedData/Run-20/failure.txt ]] ;;
      early) [[ "$status" == 0 && "$(grep -c ^install calls)" == 5 ]]
          for n in {11..15}; do test -s "DerivedData/Run-$n/test$n.report"; done ;;
      late|native) [[ "$status" == 0 && "$(grep -c ^install calls)" == 4 ]]
          for n in {16..19}; do test -s "DerivedData/Run-$n/test$n.report"; done ;;
      single) [[ "$status" == 0 && -s DerivedData/Checks/test11.report ]] ;;
    esac
    echo "Orchestration fixture passed — $SCENARIO"
  )
done
