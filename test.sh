#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
swift=(xcrun swiftc -module-cache-path "$PWD/build/cache")
"${swift[@]}" Sources/Motion.swift Tests/Logic.swift -o build/logic
build/logic
"${swift[@]}" Sources/{Motion,Pet,Confetti}.swift Tests/Interface.swift -o build/interface
build/interface "$PWD/Assets"
