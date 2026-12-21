#!/bin/bash
# Exercise the recorder protocol without Apple SDKs or a connected device.
set -euo pipefail
cd "$(dirname "$0")/.."
source Tools/record.sh
temp=$(mktemp -d)
trap 'abort_recording; rm -f "$temp"/{xcrun,out.mp4,out.mp4.log}; rmdir "$temp"' EXIT
cat > "$temp/xcrun" <<'PY'
#!/usr/bin/env python3
from pathlib import Path
import signal
import sys
import time
mode = sys.argv[3]
def finish(*_):
    if mode != "empty":
        Path(sys.argv[-1]).write_bytes(b"fixture")
    sys.exit(0)
if mode == "failed":
    sys.exit(1)
if mode != "stuck":
    signal.signal(signal.SIGINT, finish)
if mode != "silent":
    time.sleep(0.35)
    print("Recording started", file=sys.stderr, flush=True)
while True:
    time.sleep(1)
PY
chmod +x "$temp/xcrun"
export PATH="$temp:$PATH"
CAPTURE_POLLS=6
for phone in failed silent empty stuck delayed; do
  case "$phone" in
    failed|silent) if start_recording "$temp/out.mp4"; then exit 1; fi ;;
    empty|stuck)
      start_recording "$temp/out.mp4"
      if stop_recording; then exit 1; fi ;;
    delayed)
      start_recording "$temp/out.mp4"
      stop_recording
      test "$(cat "$temp/out.mp4")" = "fixture" ;;
  esac
  test -z "$recording_pid"
done
echo "Five recorder scenarios passed."
