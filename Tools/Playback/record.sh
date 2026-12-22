#!/usr/bin/env bash
# Isolated diagnostic renderer. No app, network, credentials or Xcode target.
set -euo pipefail
tool="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$tool/../.." && pwd)"
work="$(mktemp -d)"
destination="${1:-$work/Genesis-Core.mp4}"
if [[ "$destination" != /* ]]; then destination="$PWD/$destination"; fi
if [[ -e "$destination" ]]; then echo "File già presente: $destination" >&2; exit 1; fi
if [[ ! -d "$(dirname "$destination")" ]]; then echo "Cartella di destinazione assente." >&2; exit 1; fi
for program in swiftc ffmpeg ffprobe; do command -v "$program" >/dev/null; done
echo "File di lavoro in $work"
cd "$work"
mkdir lib out
export FILM_WIDTH="${FILM_WIDTH:-1280}"
height=$((FILM_WIDTH * 9 / 16))
export LD_LIBRARY_PATH="$work/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export DYLD_LIBRARY_PATH="$work/lib${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
ext=so
if [[ "$(uname -s)" == Darwin ]]; then ext=dylib; fi
swiftc -D DEBUG -O -whole-module-optimization -enable-testing -j 3 -emit-module -emit-library \
  -module-name GenesisCore "$root"/Core/*.swift -o "lib/libGenesisCore.$ext" \
  -emit-module-path lib/GenesisCore.swiftmodule
swiftc -parse-as-library -O -whole-module-optimization -j 3 -I lib -L lib -lGenesisCore \
  -D GENESIS_REPLAY "$root"/App/Reference/*.swift "$tool"/VerifyTissue.swift -o verifyTissue
./verifyTissue
swiftc -O -whole-module-optimization -j 3 -I lib -L lib -lGenesisCore -D GENESIS_REPLAY "$root"/App/Reference/*.swift "$tool"/Swift/*.swift -o render
./render mix
if [[ "${INSPECT:-0}" == 1 ]]; then
  ./render inspect
  echo "Fotogrammi diagnostici in $work/out"
  exit 0
fi
render_part() {
  local file=$1
  shift
  ./render "$@" 2>"$file.log" | ffmpeg -y -v error -f rawvideo -s "${FILM_WIDTH}x$height" \
    -pix_fmt rgb24 -r 30 -i - -threads 1 -c:v libx264 -preset ultrafast -crf 12 -pix_fmt yuv444p "$file.mkv"
}
pids=()
: > parts.lst
for ((i=0;i<4;i++)); do
  printf "file 'part%d.mkv'\n" "$i" >> parts.lst
  render_part "part$i" render "$i" 4 &
  pids+=("$!")
done
for pid in "${pids[@]}"; do wait "$pid"; done
render_part end outro
printf "file 'end.mkv'\n" >> parts.lst
ffmpeg -v error -n -f concat -safe 0 -i parts.lst -f f32le -ar 44100 -ac 2 -i score.pcm \
  -vf 'ass=story.ass,format=yuv420p' -threads 3 -c:v libx264 -preset veryfast -crf 16 \
  -c:a aac -b:a 192k -movflags +faststart -shortest "$destination"
expected="$(sed -n 's/.*outputFrames=\([0-9]*\).*/\1/p' route.txt)"
actual="$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$destination")"
[[ "$actual" == "$expected" ]] || { echo "Fotogrammi $actual invece di $expected" >&2; exit 1; }
ffmpeg -nostdin -v error -xerror -i "$destination" -f null -
echo "Video verificato in $destination"
