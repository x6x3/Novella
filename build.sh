#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
OUT=build
MIN=14.0
VER=1.0.0b-fork.4
CF=(-x objective-c -isysroot "$SDK" -miphoneos-version-min=$MIN -fobjc-arc -fobjc-exceptions -fvisibility=hidden -O2 -Wall -Wno-unused-function -Wno-deprecated-declarations -I Sources)
mkdir -p "$OUT"
rm -rf "$OUT"/*.o "$OUT"/*.dylib "$OUT/NovellaPrefs.bundle"
sg() { if command -v ldid >/dev/null 2>&1; then ldid -S "$1"; else codesign -f -s - "$1"; fi; }
TL=()
PL=()
for A in arm64 arm64e; do
    for F in novella overlay; do
        xcrun --sdk iphoneos clang -arch $A "${CF[@]}" -c Sources/$F.m -o "$OUT/${F}_$A.o"
        TL+=("$OUT/${F}_$A.o")
    done
    xcrun --sdk iphoneos clang -arch $A "${CF[@]}" -c Sources/prefs.m -o "$OUT/prefs_$A.o"
    PL+=("$OUT/prefs_$A.o")
done
xcrun --sdk iphoneos clang -arch arm64 -arch arm64e -isysroot "$SDK" -miphoneos-version-min=$MIN \
    -dynamiclib -install_name "@rpath/Novella.dylib" \
    -framework Foundation -framework UIKit -framework StoreKit -framework Security -framework QuartzCore -framework CoreGraphics -lobjc \
    "${TL[@]}" -o "$OUT/Novella.dylib"
sg "$OUT/Novella.dylib"
PB="$OUT/NovellaPrefs.bundle"
mkdir -p "$PB"
xcrun --sdk iphoneos clang -arch arm64 -arch arm64e -isysroot "$SDK" -miphoneos-version-min=$MIN \
    -dynamiclib -install_name "@rpath/NovellaPrefs.bundle/NovellaPrefs" \
    -framework Foundation -framework UIKit -lobjc -undefined dynamic_lookup \
    "${PL[@]}" -o "$PB/NovellaPrefs"
sg "$PB/NovellaPrefs"
cp Sources/Info.plist "$PB/Info.plist"
sips -z 29 29 icon.png --out "$PB/icon.png" >/dev/null
sips -z 58 58 icon.png --out "$PB/icon@2x.png" >/dev/null
sips -z 87 87 icon.png --out "$PB/icon@3x.png" >/dev/null
lipo -info "$OUT/Novella.dylib"
lipo -info "$PB/NovellaPrefs"
echo "[+] built $VER"
