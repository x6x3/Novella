#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
OUT=build
NAME=NovellaJailed
FIN=NovellaJailed
MIN=14.0
mkdir -p "$OUT"
rm -rf "$OUT"/*.o "$OUT"/*.dylib
LIBS=()
for A in arm64 arm64e; do
    echo "[*] $A"
    for F in novella novellaoverlay; do
        xcrun --sdk iphoneos clang -x objective-c -arch $A -isysroot "$SDK" -miphoneos-version-min=$MIN \
            -fobjc-arc -fobjc-exceptions -fvisibility=hidden -O2 -Wall -Wno-unused-function -Wno-deprecated-declarations \
            -I Sources -c Sources/$F.m -o "$OUT/${F}_$A.o"
        LIBS+=("$OUT/${F}_$A.o")
    done
done
xcrun --sdk iphoneos clang -arch arm64 -arch arm64e -isysroot "$SDK" -miphoneos-version-min=$MIN \
    -dynamiclib -install_name "@rpath/$NAME.dylib" \
    -framework Foundation -framework UIKit -framework StoreKit -lobjc \
    "${LIBS[@]}" -o "$OUT/$FIN.dylib"
if command -v ldid >/dev/null 2>&1; then ldid -S "$OUT/$FIN.dylib"; else codesign -f -s - "$OUT/$FIN.dylib"; fi
lipo -info "$OUT/$FIN.dylib"
echo "[+] done"
