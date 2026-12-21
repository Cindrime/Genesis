#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
swiftc -O -whole-module-optimization Core/*.swift Tools/Cost/main.swift -o "$work/cost"
echo "run,operation,vertices,samples,medianNanoseconds,p95Nanoseconds,checksum"
for run in 1 2 3; do
  "$work/cost" "$@" | awk -v run="$run" 'NR>1 {print run "," $0}'
done
