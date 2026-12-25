<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# ADR-0060 — Windows builds on MSYS2 UCRT64, with PCRE 8.45 built by the project

- Status: Proposed (release and test workflows pass on GitHub since 2026-12-25, the package starts with a minimal PATH;
  the development machine not switched)
- Date: 2026-12-25
- Deciders: Harald Lapp (project owner)

## Context

The Windows program and its backend DLLs have been built with MSYS2's MINGW64 environment (gcc, glib2, libxml2,
pcre, libmariadbclient, libssh; `tools/package.sh` ships the DLLs from `C:\msys64\mingw64\bin`). In late 2026 MSYS2
stopped packaging two of them there:

- `mingw-w64-x86_64-libmariadbclient` is gone from MINGW64; MSYS2 keeps MariaDB Connector/C only in UCRT64 and the
  Clang environments. The release and test workflows have failed at the MSYS2 setup since (first seen 2026-12-23).
- PCRE1 (`pcre` 8.45, which the backend uses) is gone from every MSYS2 environment; only PCRE2 is left. The runners
  still found it only because their package database was older.

UCRT64 is MSYS2's recommended environment; it links against the Universal C Runtime, which is part of Windows 10 and
later (the program's minimum anyway). Moving the backend to PCRE2 changes the regular expression code of the C
backend in five files (about 120 calls) and is a change of its own, not one to make right before 1.0.0.

## Decision

- **UCRT64 instead of MINGW64** for everything built on Windows: the workflows (`msystem: UCRT64`, the
  `mingw-w64-ucrt-x86_64-` packages), `build.sh`, `tools/package.sh`, the tools and the test scripts default to
  `C:\msys64\ucrt64\bin`; `MINGW_BIN` still overrides it.
- **PCRE 8.45 built by the project:** `tools/windows/build-pcre.sh` builds the release tarball from pcre.org (checked
  against its SHA-256) with CMake into the MSYS2 environment, as a DLL with UTF-8 and Unicode properties, and
  `tools/package.sh` ships it with PCRE's licence. Linux (Fedora, AlmaLinux 9) and macOS (Homebrew, deprecated there)
  keep their system packages.
- **PCRE2 later:** porting the backend to PCRE2 is planned for after 1.0.0 (ROADMAP); it removes this script and
  Homebrew's deprecated formula together.

## Consequences

Positive:
- Windows builds and releases work again, with packages MSYS2 maintains.
- The backend code stays as it is for 1.0.0.

Negative:
- The development machine has to install the UCRT64 packages and run `build-pcre.sh` once; a MINGW64 build tree
  (`backend/build`) has to be rebuilt.
- PCRE1 is unmaintained since 2021; the project now builds it itself on Windows until the PCRE2 port.
- The C runtime of the shipped DLLs changes from msvcrt to UCRT; the Pascal program does not share heap memory with
  them (the backend frees what it allocates), so nothing should change, but it is a change in every DLL.

## Alternatives considered

- **Install the removed packages from MSYS2's file archive** (`pacman -U <url>`): quickest, but the files may be
  removed any time, and libmariadbclient would still be an old version.
- **Clang64:** also has libmariadbclient, but a different compiler for the old C code (ADR-0003) and other ABI details;
  UCRT64 keeps gcc.
- **PCRE2 now:** the right end state, but a change to the backend's regular expressions right before 1.0.0.

## Related

- ADR-0003 — the C backend and its libraries.
- ADR-0014, ADR-0040 — Windows packaging and the release workflow.
- ADR-0046 — the test workflow.
