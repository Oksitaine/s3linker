#!/bin/bash
set -euo pipefail

APP_NAME="PublicLink"
BUILD_DIR=".build/release"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
DMG_NAME="$APP_NAME.dmg"
DMG_DIR="$BUILD_DIR/dmg"

if [ ! -d "$APP_BUNDLE" ]; then
    echo "Error: App bundle not found at $APP_BUNDLE"
    echo "Run Scripts/build-app.sh first."
    exit 1
fi

echo "Creating DMG..."
rm -rf "$DMG_DIR"
mkdir -p "$DMG_DIR"

# Copy app to DMG staging
cp -R "$APP_BUNDLE" "$DMG_DIR/"

# Create symlink to Applications
ln -s /Applications "$DMG_DIR/Applications"

# Create DMG
rm -f "$BUILD_DIR/$DMG_NAME"
hdiutil create -volname "$APP_NAME" \
    -srcfolder "$DMG_DIR" \
    -ov -format UDZO \
    "$BUILD_DIR/$DMG_NAME"

# Cleanup
rm -rf "$DMG_DIR"

echo "DMG created at: $BUILD_DIR/$DMG_NAME"
