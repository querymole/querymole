<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# ADR-0061 — Qt6 on Windows too: one widgetset, one font, one look

- Status: Accepted (implemented on the branch `qt6-everywhere`; checks by hand on Windows open)
- Date: 2026-12-26
- Deciders: Harald Lapp (project owner)

## Context

Linux (ADR-0044) and the macOS preview (ADR-0059) use Qt6, Windows used the LCL's Win32 widgetset. Two widgetsets
mean two sets of control metrics and two places for every layout fault, and each platform drew text with another
rasterizer and partly another font. The roadmap had parked Qt6 on Windows until after 1.0.0; the owner decided to
try it on a branch now.

## Decision

- **Windows is built with Qt6** (`./build.sh`, `tools/package.sh`, the workflows). `QBR_WIDGETSET=win32` still builds
  the Win32 program; it is not released.
- **User interface code follows the widgetset** (`{$IFDEF LCLWIN32}`), operating system functions (registry, DPAPI,
  sockets, processes) follow `MSWINDOWS`.
- **Same drawing on all platforms** (`app/compat/QtPlatform.pas`, `QtStyle.pas`):
  - Fusion style (ADR-0045) with an **explicit light palette**: Qt's "standard palette" follows the Windows dark mode.
  - The **bundled Tahoma** (ADR-0028) on every platform, Windows included, and 11 px Tahoma for menus and the other
    text the toolkit draws itself.
  - FreeType text rendering on Windows and macOS, fonts at 96 dpi, and the desktop's scale factor passed through
    instead of rounded (the LCL rounds it, which makes 150 % into 200 %).
  - Glyphs are hinted **vertically only** on every platform: the CI's Windows runner otherwise drew texts a few
    percent wider than Linux and macOS.
  - The Windows platform plugin does not follow the desktop's **dark mode** (`darkmode=0`): on a dark desktop Fusion
    drew check boxes without a frame in spite of the light palette.
- **"MS Sans Serif" is drawn as the bundled Tahoma** (forms, tree headers, default and data font), since every
  platform replaced it with a font of its own. The font lists of the options mark the bundled families with
  a dot (•) in front and no longer offer MS Sans Serif. The options file keeps plain family names, so the previous release
  reads it. This differs from the original's lists on purpose.
- **Texts that do not fit get room at run time** (longer German captions in the options, the toolbar, the text
  importer). The generated forms are unchanged. Where a caption was cut off in the original's layout as well, the
  port now differs from the original on purpose.
- **libQt6Pas** is built from the binding sources of the installed Lazarus (`tools/windows/build-qt6pas.sh`), Qt comes
  from MSYS2 UCRT64 (ADR-0060) and is shipped with `windeployqt`.
- **Comparison in CI:** `.github/workflows/screenshots.yml` photographs the windows that need no server on the three
  platforms and puts them side by side (`tools/screenshots.py`, `tools/compare_screenshots.py`).

## Consequences

Positive:
- One widgetset to tune, and screenshots of the platforms can be compared.

Negative:
- **The global copy and paste hot keys (Ctrl+Alt+Shift+C/V, ADR-0022) are missing from the Qt6 build.** They are
  received as a window message of the Win32 widgetset. A window of its own for `RegisterHotKey` would bring them
  back; until then this is a regression against the Win32 releases and against ADR-0022.
- The Windows package gets larger (Qt, the platform plugin, libQt6Pas).
- The controls no longer look like Windows controls (Fusion).
- Qt's LGPL-3.0 applies to the Windows package as to the others (`docs/licenses.md`).

## Alternatives considered

- **Stay with Win32 on Windows:** closest to the original's controls, but the differences between the platforms stay.
- **Qt's Windows styles:** a different look on Windows only, against the aim of this decision.

## Related

- ADR-0001, ADR-0022, ADR-0028 (now all platforms), ADR-0044, ADR-0045 (palette amended), ADR-0059, ADR-0060.
