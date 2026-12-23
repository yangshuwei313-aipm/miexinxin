#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
stage=$(mktemp -d "${TMPDIR:-/tmp}/MieXinXin.XXXXXX")
app="$stage/咩薪薪.app"
mkdir -p "$app/Contents/"{Resources,MacOS}
plutil -lint Info.plist
cp -X Info.plist "$app/Contents/"
cp -X Assets/{spring,christmas}.png "$app/Contents/Resources/"
xcrun swift -module-cache-path "$PWD/build/cache" Tools/Icon.swift "$app/Contents/Resources/AppIcon.icns"
for arch in arm64 x86_64; do
    xcrun swiftc -O -module-cache-path "$PWD/build/cache" -target "$arch-apple-macosx12.0" Sources/*.swift -o "build/$arch"
done
xcrun lipo -create build/arm64 build/x86_64 -output "$app/Contents/MacOS/MieXinXin"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --deep "$app"
ditto -c -k --norsrc --noextattr --keepParent "$app" build/MieXinXin-macOS.zip
printf "Application: %s\n" "$app"
shasum -a 256 build/MieXinXin-macOS.zip
