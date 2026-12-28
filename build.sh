#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
OUT=build
NAME=Novella
FIN=Novella_1.0.0b-fork.1
MIN=14.0
mkdir -p "$OUT"
rm -rf "$OUT"/*.o "$OUT"/*.dylib
LIBS=()
for A in arm64 arm64e; do
    echo "[*] $A"
    xcrun --sdk iphoneos clang -x objective-c -arch $A -isysroot "$SDK" -miphoneos-version-min=$MIN \
        -fobjc-arc -fobjc-exceptions -fvisibility=hidden -O2 -Wall -Wno-unused-function -Wno-deprecated-declarations \
        -I Sources -c Sources/novella.m -o "$OUT/novella_$A.o"
    LIBS+=("$OUT/novella_$A.o")
done
xcrun --sdk iphoneos clang -arch arm64 -arch arm64e -isysroot "$SDK" -miphoneos-version-min=$MIN \
    -dynamiclib -install_name "@rpath/$NAME.dylib" \
    -framework Foundation -framework UIKit -framework StoreKit -lobjc \
    "${LIBS[@]}" -o "$OUT/$FIN.dylib"
if command -v ldid >/dev/null 2>&1; then ldid -S "$OUT/$FIN.dylib"; else codesign -f -s - "$OUT/$FIN.dylib"; fi
PB="$OUT/NovellaPrefs.bundle"
rm -rf "$PB" "$OUT"/prefs_*.o
mkdir -p "$PB"
PLIBS=()
for A in arm64 arm64e; do
    xcrun --sdk iphoneos clang -x objective-c -arch $A -isysroot "$SDK" -miphoneos-version-min=$MIN \
        -fobjc-arc -fvisibility=hidden -O2 -Wall \
        -I Prefs -c Prefs/NovellaRootListController.m -o "$OUT/prefs_$A.o"
    PLIBS+=("$OUT/prefs_$A.o")
done
xcrun --sdk iphoneos clang -arch arm64 -arch arm64e -isysroot "$SDK" -miphoneos-version-min=$MIN \
    -dynamiclib -install_name "@rpath/NovellaPrefs.bundle/NovellaPrefs" \
    -framework Foundation -framework UIKit -lobjc -undefined dynamic_lookup \
    "${PLIBS[@]}" -o "$PB/NovellaPrefs"
cp Prefs/Resources/Info.plist Prefs/Resources/Root.plist Prefs/Resources/icon*.png "$PB/"
if command -v ldid >/dev/null 2>&1; then ldid -S "$PB/NovellaPrefs"; else codesign -f -s - "$PB/NovellaPrefs"; fi
lipo -info "$OUT/$FIN.dylib"
echo "[+] done"
