#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
swiftc -D DEBUG -j 3 Core/*.swift Tools/Vivaio/Preview.swift -o "$work/trials"
"$work/trials"
