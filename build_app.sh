#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="Chunqiu"
DISPLAY_NAME="春秋镜"
APP_BUNDLE="${APP_NAME}.app"

echo "Building ${APP_NAME} (release)..."
swift build -c release

BIN_PATH="$(swift build -c release --show-bin-path)/${APP_NAME}"

rm -rf "${APP_BUNDLE}"
mkdir -p "${APP_BUNDLE}/Contents/MacOS"
mkdir -p "${APP_BUNDLE}/Contents/Resources"

cp "${BIN_PATH}" "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"
if [ -f "Resources/AppIcon.icns" ]; then
    cp "Resources/AppIcon.icns" "${APP_BUNDLE}/Contents/Resources/AppIcon.icns"
fi

cat > "${APP_BUNDLE}/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleDisplayName</key>
    <string>春秋镜</string>
    <key>CFBundleExecutable</key>
    <string>Chunqiu</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>io.chunqiu.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>春秋镜</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>CFBundleDocumentTypes</key>
    <array>
        <dict>
            <key>CFBundleTypeExtensions</key>
            <array>
                <string>md</string>
                <string>markdown</string>
                <string>txt</string>
            </array>
            <key>CFBundleTypeName</key>
            <string>Markdown / Text Document</string>
            <key>CFBundleTypeRole</key>
            <string>Editor</string>
        </dict>
    </array>
</dict>
</plist>
EOF

# Ad-hoc sign so macOS Gatekeeper / local launch runs cleanly
codesign --force --deep --sign - "${APP_BUNDLE}" 2>/dev/null || true

echo "Built ${APP_BUNDLE} successfully!"

if [ "${1:-}" = "--dmg" ]; then
    DMG_NAME="${APP_NAME}-arm64.dmg"
    STAGE_DIR="$(mktemp -d)"
    cp -R "${APP_BUNDLE}" "${STAGE_DIR}/"
    ln -s /Applications "${STAGE_DIR}/Applications"
    rm -f "${DMG_NAME}"
    hdiutil create -volname "Chunqiu" -srcfolder "${STAGE_DIR}" -ov -format UDZO "${DMG_NAME}"
    rm -rf "${STAGE_DIR}"
    echo "Built ${DMG_NAME} successfully!"
fi
