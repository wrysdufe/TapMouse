set -e
app="outputs/轻点鼠标.app"
mkdir -p "$app/Contents/MacOS"
$(cat work/cc) work/main.m -o "$app/Contents/MacOS/TapMouse"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>轻点鼠标</string>
<key>CFBundleDisplayName</key><string>轻点鼠标</string>
<key>CFBundleExecutable</key><string>TapMouse</string>
<key>CFBundleIdentifier</key><string>local.eitan.TapMouse</string>
<key>CFBundleVersion</key><string>2</string>
<key>CFBundleShortVersionString</key><string>2.0</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
xattr -cr "$app"
codesign --force --sign - "$app"
"$app/Contents/MacOS/TapMouse" --test
