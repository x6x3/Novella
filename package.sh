#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
OUT=build
NAME=Novella
VER=1.0.0b-fork.1
FIN=Novella_$VER
PKG=com.x6x3.novella
for V in rootful rootless roothide; do
    case $V in
        rootful)  ARCH=iphoneos-arm;    PFX=/Library ;;
        rootless) ARCH=iphoneos-arm64;   PFX=/var/jb/Library ;;
        roothide) ARCH=iphoneos-arm64e; PFX=/var/jb/Library ;;
    esac
    D="$OUT/deb_$V"
    rm -rf "$D"
    mkdir -p "$D/DEBIAN" "$D$PFX/MobileSubstrate/DynamicLibraries" "$D$PFX/PreferenceBundles" "$D$PFX/PreferenceLoader/Preferences"
    cp "$OUT/$FIN.dylib" "$D$PFX/MobileSubstrate/DynamicLibraries/$NAME.dylib"
    cp -R "$OUT/NovellaPrefs.bundle" "$D$PFX/PreferenceBundles/"
    cp Prefs/Resources/entry.plist "$D$PFX/PreferenceLoader/Preferences/Novella.plist"
    cp Sources/Novella.plist "$D$PFX/MobileSubstrate/DynamicLibraries/$NAME.plist"
    cat > "$D/DEBIAN/control" <<EOF
Package: $PKG
Name: Novella
Version: $VER
Architecture: $ARCH
Description: Free IAP tweak forked from Satella. Hooks StoreKit, NSURLProtocol, OpenIAP, Unity, RevenueCat, Qonversion, Adapty, Superwall, Glassfy, Purchasely. Thread-safe proxies, receipt generation, per-app config, stealth.
Maintainer: x6x3
Author: x6x3
Section: Tweaks
Depends: mobilesubstrate, firmware (>= 14.0), preferenceloader
Icon: https://x6x3.github.io/repo/icons/novella.png
Depiction: https://x6x3.github.io/repo/novella.html
SileoDepiction: https://x6x3.github.io/repo/novella.json
EOF
    DEB="$OUT/${FIN}_${V}.deb"
    dpkg-deb --root-owner-group -Zxz -b "$D" "$DEB" 2>/dev/null || dpkg-deb --root-owner-group -b "$D" "$DEB"
    echo "--- $DEB"
    dpkg-deb -I "$DEB" | grep -E "Package|Architecture"
    dpkg-deb -c "$DEB" | grep -E "dylib|Novella\.plist|NovellaPrefs.bundle/$"
    rm -rf "$D"
done
echo "[+] done"
