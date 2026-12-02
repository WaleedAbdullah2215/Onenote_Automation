#!/bin/sh
set -eu
cd "$(dirname "$0")"
app="build/Waleed Lesson Ink.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" build/module-cache
cp Info.plist "$app/Contents/Info.plist"
MACOSX_DEPLOYMENT_TARGET=14.0 xcrun --sdk macosx swiftc -O -module-cache-path build/module-cache \
  Sources/*.swift -o "$app/Contents/MacOS/Lesson Ink"
MACOSX_DEPLOYMENT_TARGET=14.0 xcrun --sdk macosx swiftc -O -module-cache-path build/module-cache \
  Sources/Brand.swift Tools/RenderBrand.swift -o build/render-brand
build/render-brand build "$app/Contents/Resources/WaleedLessonInk.icns"
codesign --force --sign - --identifier local.lessonink.mac "$app"
touch "$app"
printf 'Built %s\n' "$app"
