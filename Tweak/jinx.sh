#!/bin/sh
# Builds Jinx (https://github.com/Paisseon/Jinx) as a standalone Swift module so `import Jinx` works under theos.
# Usage: jinx.sh <sdk> <rootless 0|1>
# Output: .jinx-build/Jinx.o and .jinx-build/Jinx.swiftmodule
cd "$(dirname "$0")" || exit 1

SDK="$1"
ROOTLESS="$2"
SRC="${JINX_SRC:-$PWD/.jinx/Sources/Jinx}"
OUT="$PWD/.jinx-build"
DEFS=""
[ "$ROOTLESS" = "1" ] && DEFS="-DJINX_ROOTLESS"

if [ ! -d "$SRC" ]; then
    git clone -q --depth 1 -b development https://github.com/Paisseon/Jinx.git "$PWD/.jinx" >&2 || exit 1
fi

mkdir -p "$OUT"
FILES=$(find "$SRC" -name '*.swift')
# shellcheck disable=SC2086
xcrun swiftc -parse-as-library -O -wmo -module-name Jinx -target arm64-apple-ios12.2 -sdk "$SDK" $DEFS \
    -emit-module -emit-module-path "$OUT/Jinx.swiftmodule" -c $FILES -o "$OUT/Jinx.o" >&2
