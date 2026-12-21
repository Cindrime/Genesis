#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
output="$PWD/Media/Gameplay.mp4"
swiftc -O Core/*.swift Tools/Replay/main.swift -o "$work/replay"
cd "$work"
./replay | ffmpeg -loglevel error -f rawvideo -pix_fmt rgb24 -s 960x540 -r 20 -i - -c:v libx264rgb -preset ultrafast -crf 0 replay.mkv
ffmpeg -loglevel error -y -i replay.mkv -f f32le -ar 44100 -ac 1 -i replay.pcm -vf ass=replay.ass -c:v libx264 -preset fast -crf 17 -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart "$output"
echo "Video in $output. Intermedi in $work"
