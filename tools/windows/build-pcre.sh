#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Builds PCRE 8.45 (PCRE1, which the backend uses) into the MSYS2 environment it runs in (UCRT64: /ucrt64), since
# MSYS2 no longer packages it (late 2026; only PCRE2 is left). Run in an MSYS2 UCRT64 shell; running it again does
# nothing when this version is installed. tools/package.sh ships the DLL with PCRE's licence.
#
#   tools/windows/build-pcre.sh
#
# Only the 8-bit library with UTF-8 and Unicode properties (the backend compiles with PCRE_UTF8), as a DLL; no C++
# wrapper, tools or tests. The source is checked against its SHA-256 (the value of the PCRE 8.45 release).
set -euo pipefail

VERSION=8.45
SHA256=4dae6fdcd2bb0bb6c37b5f97c33c2be954da743985369cddac3546e3218bffb8
URL="https://sourceforge.net/projects/pcre/files/pcre/$VERSION/pcre-$VERSION.tar.bz2/download"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PREFIX="${MSYSTEM_PREFIX:?run this in an MSYS2 UCRT64 shell}"
CACHE="$ROOT/tools/cache/pcre"

if [ "$(pkg-config --modversion libpcre 2>/dev/null || true)" = "$VERSION" ] && [ -f "$PREFIX/share/licenses/pcre/LICENCE" ]; then
  echo "PCRE $VERSION is installed in $PREFIX"
  exit 0
fi

mkdir -p "$CACHE"
TARBALL="$CACHE/pcre-$VERSION.tar.bz2"
[ -f "$TARBALL" ] || curl -fsSL -A Wget -o "$TARBALL" "$URL"
echo "$SHA256  $TARBALL" | sha256sum -c --quiet - || { rm -f "$TARBALL"; echo "checksum mismatch" >&2; exit 1; }

rm -rf "$CACHE/src" "$CACHE/build"
mkdir -p "$CACHE/src"
tar -xjf "$TARBALL" -C "$CACHE/src" --strip-components=1
# CMake 4 refuses what PCRE's CMakeLists of 2021 asks for: the old behaviour of CMP0026 (LOCATION, used only for the
# test programs and the character table rebuild, both off here), and a minimum version of 2.8.5
# (CMAKE_POLICY_VERSION_MINIMUM below)
sed -i '/^CMAKE_POLICY(SET CMP0026 OLD)/d' "$CACHE/src/CMakeLists.txt"
cmake -S "$CACHE/src" -B "$CACHE/build" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_SHARED_LIBS=ON \
  -DPCRE_SUPPORT_UTF=ON -DPCRE_SUPPORT_UNICODE_PROPERTIES=ON \
  -DPCRE_BUILD_PCRECPP=OFF -DPCRE_BUILD_PCREGREP=OFF -DPCRE_BUILD_TESTS=OFF \
  -DPCRE_SUPPORT_LIBBZ2=OFF -DPCRE_SUPPORT_LIBZ=OFF -DPCRE_SUPPORT_LIBREADLINE=OFF >/dev/null
cmake --build "$CACHE/build" >/dev/null
cmake --install "$CACHE/build" >/dev/null
install -Dm644 "$CACHE/src/LICENCE" "$PREFIX/share/licenses/pcre/LICENCE"
echo "PCRE $(pkg-config --modversion libpcre) installed in $PREFIX: $(cd "$PREFIX/bin" && ls libpcre.dll libpcreposix.dll | tr "\n" " ")"
