#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="SnapClip"
BUILD_DIR="$SCRIPT_DIR/build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

SOURCES=(
  "$SCRIPT_DIR/Sources/Localization.swift"
  "$SCRIPT_DIR/Sources/SettingsStore.swift"
  "$SCRIPT_DIR/Sources/HotKeyManager.swift"
  "$SCRIPT_DIR/Sources/CaptureEngine.swift"
  "$SCRIPT_DIR/Sources/HotKeyRecorderWindow.swift"
  "$SCRIPT_DIR/Sources/SnapClipApp.swift"
)

rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

MODULE_CACHE="${TMPDIR:-/tmp}/snapclip-module-cache"
if [[ ! -w "$(dirname "$MODULE_CACHE")" ]]; then
  MODULE_CACHE="/tmp/snapclip-module-cache"
fi
mkdir -p "$MODULE_CACHE"
export CLANG_MODULE_CACHE_PATH="$MODULE_CACHE"
export SWIFT_MODULECACHE_PATH="$MODULE_CACHE"

echo "→ Compiling $APP_NAME for Apple Silicon (arm64)..."
swiftc -O -target arm64-apple-macos13.0 \
  -module-cache-path "$MODULE_CACHE" \
  -framework AppKit \
  -framework Carbon \
  -framework ServiceManagement \
  "${SOURCES[@]}" \
  -o "$BUILD_DIR/${APP_NAME}_arm64"

echo "→ Compiling $APP_NAME for Intel (x86_64) to create a Universal Binary..."
if swiftc -O -target x86_64-apple-macos13.0 \
  -module-cache-path "$MODULE_CACHE" \
  -framework AppKit \
  -framework Carbon \
  -framework ServiceManagement \
  "${SOURCES[@]}" \
  -o "$BUILD_DIR/${APP_NAME}_x86_64" 2>/dev/null; then
  lipo -create \
    "$BUILD_DIR/${APP_NAME}_arm64" \
    "$BUILD_DIR/${APP_NAME}_x86_64" \
    -output "$MACOS_DIR/$APP_NAME"
  rm -f "$BUILD_DIR/${APP_NAME}_arm64" "$BUILD_DIR/${APP_NAME}_x86_64"
  echo "✓ Universal binary (arm64 + x86_64) built."
else
  mv "$BUILD_DIR/${APP_NAME}_arm64" "$MACOS_DIR/$APP_NAME"
  echo "✓ Native arm64 binary built."
fi

cp "$SCRIPT_DIR/Resources/Info.plist" "$CONTENTS_DIR/Info.plist"
cp -R "$SCRIPT_DIR/Resources/en.lproj" "$RESOURCES_DIR/en.lproj"
cp -R "$SCRIPT_DIR/Resources/es.lproj" "$RESOURCES_DIR/es.lproj"

echo "→ Generating AppIcon.icns..."
swift -module-cache-path "$MODULE_CACHE" "$SCRIPT_DIR/scripts/generate_icon.swift" "$RESOURCES_DIR/AppIcon.icns"

echo "→ Signing app bundle (ad-hoc)..."
codesign --force --deep --sign - "$APP_BUNDLE"

echo "✓ Done: $APP_BUNDLE"
