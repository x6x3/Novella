#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
OUT=build
VER=1.0.0b-fork.5
PKG=com.x6x3.novella
for V in rootful rootless roothide; do
    case $V in
        rootful)  ARCH=iphoneos-arm;    PFX=/Library ;;
        rootless) ARCH=iphoneos-arm64;  PFX=/var/jb/Library ;;
        roothide) ARCH=iphoneos-arm64e; PFX=/var/jb/Library ;;
    esac
    D="$OUT/deb_$V"
    rm -rf "$D"
    mkdir -p "$D/DEBIAN" "$D$PFX/MobileSubstrate/DynamicLibraries" "$D$PFX/PreferenceBundles" "$D$PFX/PreferenceLoader/Preferences"
    cp "$OUT/Novella.dylib" "$D$PFX/MobileSubstrate/DynamicLibraries/Novella.dylib"
    cp Sources/Novella.plist "$D$PFX/MobileSubstrate/DynamicLibraries/Novella.plist"
    cp -R "$OUT/NovellaPrefs.bundle" "$D$PFX/PreferenceBundles/"
    cp Sources/entry.plist "$D$PFX/PreferenceLoader/Preferences/Novella.plist"
    cat > "$D/DEBIAN/control" <<CTL
Package: $PKG
Name: Novella
Version: $VER
Architecture: $ARCH
Description: By x6x3, forked from Paisseon. Free IAP tweak with expanded SDK support.
Maintainer: x6x3
Author: x6x3
Section: Tweaks
Depends: firmware (>= 14.0), mobilesubstrate
Icon: https://raw.githubusercontent.com/x6x3/Novella/emt/icon-small.png
Depiction: https://x6x3.github.io/repo/novella.html
SileoDepiction: https://x6x3.github.io/repo/novella.json
CTL
    DEB="$OUT/Novella_${VER}_${V}.deb"
    dpkg-deb --root-owner-group -Zxz -b "$D" "$DEB" >/dev/null
    dpkg-deb -I "$DEB" | grep -E "Package|Architecture"
    dpkg-deb -c "$DEB" | grep -E "dylib|Novella.plist|NovellaPrefs.bundle/$"
    rm -rf "$D"
done
echo "[+] packaged"
