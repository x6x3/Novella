#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
OUT=build
NAME=Nvl
VER=1.0.0-fork.1
PKG=com.x6x3.novella
for V in rootful rootless roothide; do
    case $V in
        rootful)  ARCH=iphoneos-arm;    PFX=/Library ;;
        rootless) ARCH=iphoneos-arm64;   PFX=/var/jb/Library ;;
        roothide) ARCH=iphoneos-arm64e;  PFX=/var/jb/Library ;;
    esac
    D="$OUT/deb_$V"
    rm -rf "$D"
    mkdir -p "$D/DEBIAN" "$D$PFX/MobileSubstrate/DynamicLibraries"
    cp "$OUT/$NAME.dylib" "$D$PFX/MobileSubstrate/DynamicLibraries/"
    cp layout/Library/MobileSubstrate/DynamicLibraries/Nvl.plist "$D$PFX/MobileSubstrate/DynamicLibraries/"
    cat > "$D/DEBIAN/control" <<EOF
Package: $PKG
Name: Novella
Version: $VER
Architecture: $ARCH
Description: Next-gen universal Free IAP. Based on Satella by paisseon. StoreKit 1/2, NSURLProtocol, OpenIAP, Unity, RevenueCat, Qonversion, Adapty, Superwall, Glassfy, Purchasely, receipt gen, thread-safe proxies, per-app config, stealth.
Maintainer: x6x3
Author: x6x3
Section: Tweaks
Depends: firmware (>= 14.0)
EOF
    DEB="$OUT/${NAME}_${V}.deb"
    dpkg-deb -Zxz -b "$D" "$DEB" 2>/dev/null || dpkg-deb -b "$D" "$DEB"
    echo "--- $DEB"
    dpkg-deb -I "$DEB" | grep -E "Package|Architecture"
    dpkg-deb -c "$DEB" | grep dylib
    rm -rf "$D"
done
echo "[+] done"
