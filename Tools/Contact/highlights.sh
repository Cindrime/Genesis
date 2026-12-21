#!/bin/bash
# Review copy for the 37f7859 fixtures. Each film plays at half speed.
# Use the raw simctl directory if available, otherwise the archived rotations.
set -euo pipefail
cd "$(dirname "$0")/../.."
m=Media/Predation
evade="$m/Evade.mp4"
counter="$m/Counter.mp4"
rotate=""
if [[ $# == 1 ]]; then
  evade="$1/evade.mp4"
  counter="$1/counter.mp4"
  rotate="transpose=cclock,"
fi
ffmpeg -v error -n -loop 1 -t 1.2 -i "$m/sector.jpg" -i "$evade" \
  -loop 1 -t 1.6 -i "$m/flank.jpg" -i "$counter" \
  -filter_complex "
    [0:v]scale=1560:720,setsar=1,fps=30,format=yuv420p[a];
    [1:v]trim=duration=1.6,setpts=2*(PTS-STARTPTS),${rotate}scale=1560:720,setsar=1,fps=30,format=yuv420p[b];
    [2:v]scale=1560:720,setsar=1,fps=30,format=yuv420p[c];
    [3:v]trim=duration=2.2,setpts=2*(PTS-STARTPTS),${rotate}scale=1560:720,setsar=1,fps=30,format=yuv420p[d];
    [a][b][c][d]concat=n=4:v=1:a=0[v]" -map '[v]' \
  -c:v libx264 -preset fast -crf 17 -movflags +faststart "$m/Predation.mp4"
