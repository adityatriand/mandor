#!/bin/zsh
# Builds dist/Mandor.dmg from a release build. Never installs into /Applications.
set -euo pipefail
cd "${0:A:h}/.."

VERSION="${VERSION:-$(cat VERSION)}"
APP="dist/Mandor.app"
rm -rf dist
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swift build -c release
cp .build/release/Mandor "$APP/Contents/MacOS/Mandor"

ICONSET=dist/AppIcon.iconset
mkdir -p "$ICONSET"
"$APP/Contents/MacOS/Mandor" --render-icon dist/icon-1024.png
for size in 16 32 128 256 512; do
  sips -z $size $size dist/icon-1024.png --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) dist/icon-1024.png --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Mandor</string>
  <key>CFBundleDisplayName</key><string>Mandor</string>
  <key>CFBundleIdentifier</key><string>com.mandor.app</string>
  <key>CFBundleExecutable</key><string>Mandor</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST

# Ad-hoc signature so Apple Silicon will launch the bundle; not notarized.
codesign --force --deep --sign - "$APP"

STAGE=dist/stage
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "Mandor" -srcfolder "$STAGE" -ov -format UDZO dist/Mandor.dmg >/dev/null
rm -rf "$STAGE" "$ICONSET" dist/icon-1024.png
echo "dist/Mandor.dmg"
