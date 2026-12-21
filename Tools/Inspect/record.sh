#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
swiftc -O -whole-module-optimization Core/*.swift Tools/Inspect/main.swift -o "$work/inspect"
for mode in grasp crowns; do
  if [[ "$mode" == grasp ]]; then
    size=1280x720
    rate=6
    name=Grasp
  else
    size=1280x680
    rate=30
    name=Crowns
  fi
  "$work/inspect" "--$mode" | ffmpeg -loglevel error -f rawvideo -pix_fmt rgb24 -s "$size" -r "$rate" -i - \
    -c:v libx264 -preset fast -crf 16 -pix_fmt yuv420p -movflags +faststart "$work/$name.mp4"
  cp "$work/$name.mp4" "Media/Depth/$name.mp4"
done
