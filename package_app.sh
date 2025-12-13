#!/bin/bash

APP_NAME="MacMouseGestures_ver2"
OUTPUT_DIR="build/Release"

echo "🚀 Building Release Version..."
swift build -c release

echo "📦 creating App Bundle..."
mkdir -p "$APP_NAME.app/Contents/MacOS"
mkdir -p "$APP_NAME.app/Contents/Resources"

echo "📂 copying binary..."
cp ".build/release/MacMouseGestures" "$APP_NAME.app/Contents/MacOS/$APP_NAME"

echo "📄 copying Info.plist..."
cp "Info.plist" "$APP_NAME.app/Contents/"

echo "🔏 Signing app bundle..."
codesign --force --deep --sign - "$APP_NAME.app"

echo "✅ App Bundle created at: $(pwd)/$APP_NAME.app"
echo "👉 You can now move this to your Applications folder."
