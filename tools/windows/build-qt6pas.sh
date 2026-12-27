#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Builds libQt6Pas, the C binding between the LCL's Qt6 widgetset and Qt (ADR-0061), from the binding sources of the
# installed Lazarus into tools/cache/qt6pas-win/Qt6Pas6.dll. Does nothing when it was already built for this Qt.
# Needs qt6-base and make of MSYS2 UCRT64. build.sh calls it for a Qt6 build.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LAZARUS="${LAZARUS_DIR:-/c/lazarus}"
export PATH="${MINGW_BIN:-/c/msys64/ucrt64/bin}:$PATH"
OUT="$ROOT/tools/cache/qt6pas-win"
STAMP="Qt $(qmake6 -query QT_VERSION), Lazarus $("$LAZARUS/lazbuild.exe" --version | tail -1)"

if [ -f "$OUT/Qt6Pas6.dll" ] && [ "$(cat "$OUT/stamp" 2>/dev/null)" = "$STAMP" ]; then exit 0; fi

echo "== libQt6Pas ($STAMP)"
rm -rf "$OUT" && mkdir -p "$OUT"
cp -r "$LAZARUS/lcl/interfaces/qt6/cbindings" "$OUT/src"
(cd "$OUT/src" && qmake6 Qt6Pas.pro >/dev/null && mingw32-make -j"$(nproc)" >/dev/null)
cp "$(find "$OUT/src" -name 'Qt6Pas6.dll' | head -1)" "$OUT/"
cp "$OUT/src/COPYING.TXT" "$OUT/"
rm -rf "$OUT/src"
echo "$STAMP" > "$OUT/stamp"
