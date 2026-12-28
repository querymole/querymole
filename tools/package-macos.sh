#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Builds the macOS package (ADR-0059, ADR-0066): QueryMole.app with the Qt6 widgetset, in a disk image. Run on a Mac
# with Apple Silicon that has what tools/macos-setup.sh installs (Homebrew packages including qtbase, Lazarus 4.8).
#
#   tools/package-macos.sh              build everything, write dist/QueryMole-<version>-macos-arm64.dmg
#   tools/package-macos.sh --no-build   reuse app/bin/querymole and backend/build-macos, only bundle and pack
#
# 1. libQt6Pas (the LCL's Qt6 binding) is built once from the Lazarus sources into tools/cache/qt6pas (a framework);
# 2. the backend and the program are built by build.sh with QBR_WIDGETSET=qt6;
# 3. the bundle gets the program in Contents/MacOS, the runtime files in Contents/Resources (unit AppPaths), the
#    Connector/C plugins in Contents/Frameworks/mariadb/plugin; macdeployqt copies Qt, Qt6Pas, the backend and
#    every Homebrew library into Contents/Frameworks and points them at each other;
# 4. a check fails the build if any file still refers to Homebrew or to the build folders;
# 5. everything is signed ad hoc (Apple Silicon runs no unsigned code) and packed with hdiutil.
#
# The package is not notarised: users remove the quarantine flag (README, release notes). It runs on the macOS
# version of the build machine and newer, since Homebrew's libraries are built for that version
# (MACOSX_DEPLOYMENT_TARGET below only covers what is built here).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
DIST="$ROOT/dist"
BREW="${HOMEBREW_PREFIX:-/opt/homebrew}"
LAZARUS="${LAZARUS_DIR:-/Applications/Lazarus}"
QT6PAS="$ROOT/tools/cache/qt6pas"
BACKEND="$ROOT/backend/build-macos"
APP="$DIST/QueryMole.app"
OUT="$DIST/QueryMole-$VERSION-macos-arm64.dmg"
export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-$(sw_vers -productVersion | cut -d. -f1).0}"

do_build=1
for a in "$@"; do
  case "$a" in
    --no-build) do_build=0 ;;
    -h|--help) sed -n '2,19p' "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done

[ "$(uname -s)" = Darwin ] || { echo "this script is for macOS" >&2; exit 1; }
[ "$(uname -m)" = arm64 ] || { echo "only Apple Silicon (arm64) is packaged (ADR-0059)" >&2; exit 1; }
QMAKE="$BREW/bin/qmake6"
MACDEPLOYQT="$BREW/bin/macdeployqt6"
[ -x "$MACDEPLOYQT" ] || MACDEPLOYQT="$BREW/opt/qtbase/bin/macdeployqt"
[ -x "$QMAKE" ] && [ -x "$MACDEPLOYQT" ] || { echo "Qt 6 is missing: brew install qtbase" >&2; exit 1; }

if [ "$do_build" = 1 ]; then
  echo "== libQt6Pas"
  FW="$QT6PAS/src/Qt6Pas.framework/Versions/6/Qt6Pas"
  if [ ! -f "$FW" ]; then
    rm -rf "$QT6PAS/src"
    mkdir -p "$QT6PAS"
    cp -R "$LAZARUS/lcl/interfaces/qt6/cbindings/" "$QT6PAS/src"
    (cd "$QT6PAS/src" && "$QMAKE" Qt6Pas.pro >/dev/null && make -j"$(sysctl -n hw.ncpu)" >/dev/null)
    install_name_tool -id @rpath/Qt6Pas.framework/Versions/6/Qt6Pas "$FW"
  fi

  echo "== backend and application (Qt6, macOS $MACOSX_DEPLOYMENT_TARGET and newer)"
  touch "$ROOT/app/qbr.lpr"   # relink: the library folders are not part of lazbuild's check
  (cd "$ROOT" && QBR_WIDGETSET=qt6 QBR_FPC_OPTS="-Ff$QT6PAS/src -k-rpath -k$QT6PAS/src" \
    ./build.sh --backend --runtime)
fi
[ -f "$ROOT/app/bin/querymole" ] && [ -d "$BACKEND" ] || { echo "app/bin/querymole or backend/build-macos is missing" >&2; exit 1; }
otool -L "$ROOT/app/bin/querymole" | grep -q Qt6Pas \
  || { echo "app/bin/querymole was not built with Qt6 (no Qt6Pas)" >&2; exit 1; }

echo "== bundle"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APP/Contents/Frameworks/mariadb/plugin"
install -m 755 "$ROOT/app/bin/querymole" "$APP/Contents/MacOS/querymole"
for d in XML doc fonts locale; do
  cp -R "$ROOT/app/bin/$d" "$APP/Contents/Resources/$d"
done
cp "$ROOT/LICENSE" "$ROOT/NOTICE" "$APP/Contents/Resources/"

# Connector/C's authentication plugins (caching_sha2_password for MySQL 8 and newer, ...), as on Linux
PLUGINS="$(brew --prefix mariadb-connector-c)/lib/mariadb/plugin"
for p in caching_sha2_password client_ed25519 dialog mysql_clear_password sha256_password; do
  cp "$PLUGINS/$p.so" "$APP/Contents/Frameworks/mariadb/plugin/"
done

# icon from the 256 pixel master (ADR-0033); larger sizes are left out rather than scaled up
ICONSET="$DIST/querymole.iconset"
rm -rf "$ICONSET" && mkdir -p "$ICONSET"
for s in 16 32 128 256; do
  sips -z $s $s "$ROOT/app/images/querymole.png" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
done
for s in 16 32 128; do
  sips -z $((s * 2)) $((s * 2)) "$ROOT/app/images/querymole.png" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/querymole.icns"
rm -rf "$ICONSET"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>QueryMole</string>
  <key>CFBundleDisplayName</key><string>QueryMole</string>
  <key>CFBundleIdentifier</key><string>io.github.querymole.querymole</string>
  <key>CFBundleExecutable</key><string>querymole</string>
  <key>CFBundleIconFile</key><string>querymole.icns</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>${VERSION%%-*}</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>$MACOSX_DEPLOYMENT_TARGET</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
EOF

echo "== libraries (macdeployqt)"
# The program links only Qt6Pas, which macdeployqt neither copies (it is no Qt framework) nor looks into: copy it
# first and name it, so that the Qt frameworks behind it are deployed as well.
ditto "$QT6PAS/src/Qt6Pas.framework" "$APP/Contents/Frameworks/Qt6Pas.framework"
extra=("-executable=$APP/Contents/Frameworks/Qt6Pas.framework/Versions/6/Qt6Pas")
for p in "$APP"/Contents/Frameworks/mariadb/plugin/*.so; do extra+=("-executable=$p"); done
"$MACDEPLOYQT" "$APP" -always-overwrite "${extra[@]}" \
  -libpath="$BACKEND" -libpath="$QT6PAS/src" -libpath="$BREW/lib"

# everything finds its libraries in the bundle only: the run paths of the build folders (the program's, and the
# backend's, which CMake cannot make relative on macOS) are dropped
EXE="$APP/Contents/MacOS/querymole"
while IFS= read -r f; do
  file -b "$f" | grep -q Mach-O || continue
  for r in $(otool -l "$f" | awk '/cmd LC_RPATH/{getline; getline; print $2}'); do
    case "$r" in @executable_path/*|@loader_path/*) ;; *) install_name_tool -delete_rpath "$r" "$f" 2>/dev/null ;; esac
  done
  # macdeployqt keeps the install name of some copies (Qt's frameworks, brotli) at their Homebrew path: harmless for
  # loading, but it names a place outside the bundle; give every library in Frameworks its bundle-relative name
  id="$(otool -D "$f" | tail -n +2)"
  case "$f" in
    "$APP/Contents/Frameworks/"*) [ -n "$id" ] && install_name_tool -id "@rpath/${f#$APP/Contents/Frameworks/}" "$f" 2>/dev/null ;;
  esac
done < <(find "$APP/Contents" -type f)
otool -l "$EXE" | grep -q '@executable_path/../Frameworks' || install_name_tool -add_rpath @executable_path/../Frameworks "$EXE"

# libcrypto is opened at run time by OpenSSLCrypto.pas; libssh and Connector/C bring it, check that it is there
ls "$APP"/Contents/Frameworks/libcrypto.*.dylib >/dev/null 2>&1 \
  || { echo "libcrypto is not in the bundle (libssh/Connector/C should have brought it)" >&2; exit 1; }

echo "== check: nothing refers to Homebrew or the build folders, every library is in the bundle"
bad=0
while IFS= read -r f; do
  file -b "$f" | grep -q Mach-O || continue
  refs="$( { otool -L "$f" | tail -n +2 | awk '{print $1}'; otool -l "$f" | awk '/cmd LC_RPATH/{getline; getline; print $2}'; } \
    | grep -E "^($BREW|/usr/local|$ROOT|/Users/)" || true)"
  # names relative to the bundle must exist in it (dyld resolves @rpath through the program's run path, which is
  # Contents/Frameworks); a library's own name (its install name) is skipped
  for n in $(otool -L "$f" | tail -n +2 | awk '{print $1}'); do
    case "$n" in
      @rpath/*) t="$APP/Contents/Frameworks/${n#@rpath/}" ;;
      @executable_path/*) t="$APP/Contents/MacOS/${n#@executable_path/}" ;;
      @loader_path/*) t="$(dirname "$f")/${n#@loader_path/}" ;;
      *) continue ;;
    esac
    [ "$(basename "$n")" = "$(basename "$f")" ] && continue
    [ -e "$t" ] || refs="$refs${refs:+$'\n'}$n (missing)"
  done
  if [ -n "$refs" ]; then
    echo "${f#$APP/}:"; echo "$refs" | sed 's/^/  /'
    bad=1
  fi
done < <(find "$APP/Contents" -type f)
[ "$bad" = 0 ] || { echo "the bundle still depends on files outside it" >&2; exit 1; }

# licences of what is bundled (docs/licenses.md has the review); Homebrew keeps each formula's licence files
LIC="$APP/Contents/Resources/licenses"
mkdir -p "$LIC/lazarus" "$LIC/fonts/wine-tahoma" "$LIC/qt6pas"
cp "$LAZARUS"/COPYING.* "$LIC/lazarus/" 2>/dev/null || true
cp "$ROOT/docs/third-party/Bitstream-Vera-fonts.txt" "$LIC/fonts/"
cp "$ROOT/third_party/fonts/wine-tahoma/README.md" "$ROOT/third_party/fonts/wine-tahoma/LICENSE-LGPL-2.1.txt" "$LIC/fonts/wine-tahoma/"
cp "$QT6PAS/src/COPYING.TXT" "$LIC/qt6pas/"
cp "$ROOT/docs/licenses.md" "$LIC/README-licenses.md"
{
  echo "Libraries in Contents/Frameworks, copied from the Homebrew formulae named below (the libmysql*.dylib are built"
  echo "from this repository). Licence files of each formula are in licenses/brew/<formula>/."
  echo
  for f in $(ls "$APP/Contents/Frameworks" | sort); do
    case "$f" in mariadb|libmysql*|Qt6Pas.framework) continue ;; esac
    src="$(find "$BREW/Cellar" -name "$f" -not -path '*/Headers/*' 2>/dev/null | head -1)"
    formula="$(echo "${src#$BREW/Cellar/}" | cut -d/ -f1)"
    echo "$f | ${formula:-unknown} $(echo "${src#$BREW/Cellar/}" | cut -d/ -f2)"
    if [ -n "$formula" ] && [ ! -d "$LIC/brew/$formula" ]; then
      mkdir -p "$LIC/brew/$formula"
      find "$BREW/Cellar/$formula" -maxdepth 2 -type f \( -iname 'LICENSE*' -o -iname 'COPYING*' -o -iname 'NOTICE*' \) \
        -exec cp {} "$LIC/brew/$formula/" \;
    fi
  done
} > "$APP/Contents/Resources/THIRD-PARTY-LIBS.txt"
echo "== signing (ad hoc)"
# inside out: libraries, plugins and frameworks first, the bundle last
find "$APP/Contents/Frameworks" "$APP/Contents/PlugIns" -type f \( -name '*.dylib' -o -name '*.so' \) 2>/dev/null \
  | while read -r f; do codesign --force --sign - "$f"; done
for fw in "$APP"/Contents/Frameworks/*.framework; do
  [ -d "$fw" ] && codesign --force --sign - "$fw"
done
codesign --force --sign - "$APP"
codesign --verify --deep --strict "$APP"

echo "== disk image"
STAGE="$DIST/dmg"
rm -rf "$STAGE" "$OUT"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "QueryMole $VERSION" -srcfolder "$STAGE" -format UDZO -fs APFS "$OUT" >/dev/null
rm -rf "$STAGE"
echo "disk image: $OUT ($(du -h "$OUT" | cut -f1))"
