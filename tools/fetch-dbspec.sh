#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Provides libdbspec's library, the bundle and the licence texts for a package (ADR-0058, 5a-5c).
#
#   tools/fetch-dbspec.sh <linux-x64|windows-x64> <dest>
#
# <dest> receives the library (libdbspec.so or dbspec.dll), db-specs.json and licenses/ (libdbspec's MPL-2.0 text,
# database-specs' MIT text, the BUILD-INFO files). By default they are taken from the libdbspec release that
# third_party/libdbspec is on (checked against the release's SHA256SUMS). DBSPEC_LIBRARY and DBSPEC_BUNDLE name ready
# files instead (both must be set; only libdbspec's own licence is then copied and database-specs' text is missing).
# Exit status 3: the submodule is not on a release tag and no files were given: the caller ships without libdbspec
# (QueryMole runs without it) or builds the library from source.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
platform="${1:?platform (linux-x64 or windows-x64)}"
dest="${2:?destination folder}"
case "$platform" in
  linux-x64) lib=libdbspec.so ;;
  windows-x64) lib=dbspec.dll ;;
  *) echo "unknown platform: $platform" >&2; exit 2 ;;
esac

rm -rf "$dest"
mkdir -p "$dest/licenses"
if [ -n "${DBSPEC_LIBRARY:-}" ] || [ -n "${DBSPEC_BUNDLE:-}" ]; then
  [ -f "${DBSPEC_LIBRARY:-}" ] && [ -f "${DBSPEC_BUNDLE:-}" ] \
    || { echo "DBSPEC_LIBRARY and DBSPEC_BUNDLE must both name existing files" >&2; exit 1; }
  cp "$DBSPEC_LIBRARY" "$dest/$lib"
  cp "$DBSPEC_BUNDLE" "$dest/db-specs.json"
  cp "$ROOT/third_party/libdbspec/LICENSE" "$dest/licenses/LICENSE-libdbspec.txt"
  echo "warning: database-specs' licence text (MIT) is not in $dest/licenses when the files are given by hand" >&2
  exit 0
fi

py="${PYTHON:-python3}"
command -v "$py" >/dev/null 2>&1 || py=python
exec "$py" "$ROOT/third_party/libdbspec/scripts/fetch-release.py" "$dest" --platform "$platform"
