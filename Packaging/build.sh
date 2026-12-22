#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=1.0.0
name="IMERebound-$version-macOS-universal"
mkdir -p .build
work=$(mktemp -d "$PWD/.build/pkg.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
root="$work/image"
app="$root/IMERebound Installer.app"
bin="$app/Contents/MacOS"
res="$app/Contents/Resources"
mkdir -p "$bin" "$res"
for arch in arm64 x86_64; do
    flags=(-O -warnings-as-errors -target "$arch-apple-macos13.0")
    swiftc "${flags[@]}" Sources/*.swift -o "$work/helper-$arch"
    swiftc "${flags[@]}" Packaging/Installer.swift -o "$work/installer-$arch"
done
lipo -create "$work"/helper-* -output "$bin/IMERebound"
lipo -create "$work"/installer-* -output "$bin/Installer"
for exe in "$bin"/*; do
    lipo "$exe" -verify_arch arm64 x86_64
    codesign --force --sign - "$exe"
done
cp Packaging/Install.command "$res/Install.command"
cp 停止并取消自启.command "$res/Uninstall.command"
cp LICENSE "$root/LICENSE.txt"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>IMERebound Installer</string>
<key>CFBundleIdentifier</key><string>io.github.imerebound.installer</string>
<key>CFBundleExecutable</key><string>Installer</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>CFBundleLocalizations</key><array><string>en</string><string>zh-Hans</string></array>
</dict></plist>
PLIST
plutil -lint "$app/Contents/Info.plist"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
hdiutil create -quiet -ov -format UDZO -fs HFS+ -volname "IMERebound $version" -srcfolder "$root" ".build/$name.dmg"
cd .build
shasum -a 256 "$name.dmg" | tee "$name.dmg.sha256"
