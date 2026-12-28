#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
OUT=build
NAME=Nvl
MIN=14.0
mkdir -p "$OUT"
rm -rf "$OUT"/*.o "$OUT"/${NAME}_*.dylib "$OUT/$NAME.dylib"
LIBS=()
for A in arm64 arm64e; do
    echo "[*] $A"
    xcrun --sdk iphoneos clang -x objective-c -arch $A -isysroot "$SDK" -miphoneos-version-min=$MIN \
        -fobjc-arc -fobjc-exceptions -fvisibility=hidden -O2 -Wall -Wno-unused-function -Wno-deprecated-declarations \
        -I Sources -c Sources/nvl.m -o "$OUT/nvl_$A.o"
    xcrun --sdk iphoneos clang -arch $A -isysroot "$SDK" -miphoneos-version-min=$MIN \
        -dynamiclib -install_name "@rpath/$NAME.dylib" \
        -framework Foundation -framework UIKit -framework StoreKit -lobjc \
        "$OUT/nvl_$A.o" -o "$OUT/${NAME}_$A.dylib"
    LIBS+=("$OUT/${NAME}_$A.dylib")
done
lipo -create "${LIBS[@]}" -output "$OUT/$NAME.dylib"
if command -v ldid >/dev/null 2>&1; then ldid -S "$OUT/$NAME.dylib"; else codesign -f -s - "$OUT/$NAME.dylib"; fi
lipo -info "$OUT/$NAME.dylib"
echo "[+] done"
