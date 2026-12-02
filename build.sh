#!/bin/sh
set -eu
cd "$(dirname "$0")"
app="build/Lesson Ink.app"
mkdir -p "$app/Contents/MacOS" build/module-cache
cp Info.plist "$app/Contents/Info.plist"
MACOSX_DEPLOYMENT_TARGET=14.0 xcrun --sdk macosx swiftc -O -module-cache-path build/module-cache \
  Sources/Handwriting.swift Sources/LessonInk.swift -o "$app/Contents/MacOS/Lesson Ink"
codesign --force --sign - --identifier local.lessonink.mac "$app"
printf 'Built %s\n' "$app"
