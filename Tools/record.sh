# Sourced by simulator.sh. Do not advance the app until simctl accepts SIGINT.
recording_pid=
recording_log=
recording_path=

abort_recording() {
  if [[ -n "$recording_pid" ]]; then
    kill -KILL "$recording_pid" 2>/dev/null || true
    wait "$recording_pid" 2>/dev/null || true
    recording_pid=
  fi
}

start_recording() {
  [[ -z "$recording_pid" ]] || return 1
  recording_path="$1"
  recording_log="$1.log"
  NSUnbufferedIO=YES xcrun simctl io "$phone" recordVideo --codec=h264 "$recording_path" >"$recording_log" 2>&1 &
  recording_pid=$!
  local attempt
  for ((attempt=0;attempt<${CAPTURE_POLLS:-240};attempt++)); do
    if ! kill -0 "$recording_pid" 2>/dev/null; then break; fi
    if grep -Fq 'Recording started' "$recording_log" 2>/dev/null; then
      echo "Recording started: $1"
      return 0
    fi
    sleep 0.25
  done
  echo "No recording handshake for $1" >&2
  cat "$recording_log" >&2 || true
  abort_recording
  return 1
}

stop_recording() {
  [[ -n "$recording_pid" ]] || return 1
  kill -INT "$recording_pid" || { abort_recording; return 1; }
  local attempt
  for ((attempt=0;attempt<${CAPTURE_POLLS:-240};attempt++)); do
    if ! kill -0 "$recording_pid" 2>/dev/null; then
      wait "$recording_pid" || true
      recording_pid=
      cat "$recording_log"
      test -s "$recording_path" && return 0
      return 1
    fi
    sleep 0.25
  done
  echo "Recording did not stop for $recording_path" >&2
  abort_recording
  return 1
}
