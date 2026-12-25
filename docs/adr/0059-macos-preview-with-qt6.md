<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# ADR-0059 — macOS preview with Qt6, next to 1.0.0

- Status: Accepted (built by the release workflow; tried by the owner on a Mac, 2026-12-25; first released with 1.0.0-rc.1)
- Date: 2026-12-25
- Deciders: Harald Lapp (project owner)
- Supersedes: ADR-0039

## Context

ADR-0039 deferred macOS until the widgetset decision of the Qt move: the first build used Cocoa, and every dialog
looked at was cut off. Since then Linux has moved to Qt6 with the Fusion style (ADR-0044, ADR-0045), and on
2026-11-23 the same Mac built the program with Qt6 unchanged; the connect and options dialogs were complete under Qt6
and still cut off under Cocoa (`docs/macos-setup.md`, section 7). So the comparison ADR-0039 waited for has been made.

1.0.0 is close (ADR-0055) and should not wait for a new platform: the main window, menus, HiDPI and interaction have
not been looked at on a Mac. GitHub's macOS runners (Apple Silicon) can build a package from the same tag as the
Windows and Linux ones (ADR-0040). Signing and notarisation need an Apple Developer account, which the project does
not have.

## Decision

- **Widgetset Qt6** on macOS, with the Fusion style, as on Linux. Cocoa is not pursued.
- **A preview, not a supported platform** for 1.0.0: the release workflow builds
  `QueryMole-<version>-macos-arm64.dmg` with `tools/package-macos.sh` on `macos-15` and adds it to the release after
  Windows and Linux are published. A failing macOS build never holds the release up. Faults found on macOS do not
  block 1.0.0; the preview becomes a platform in a later release once it has been tested.
- **Apple Silicon only**; the package runs on the runner's macOS version (15) and newer, because Homebrew's
  libraries are built for it.
- **Bundle:** `QueryMole.app` with the program in `Contents/MacOS`, the runtime files (XML, doc, fonts, locale) in
  `Contents/Resources`, Qt, Qt6Pas, the backend, the Homebrew libraries and Connector/C's plugins in
  `Contents/Frameworks` (macdeployqt). The program finds them through the new unit `AppPaths`: `RuntimeDir` is the
  program folder on Windows and Linux, as before, and `Contents/Resources` in a bundle; `MARIADB_PLUGIN_DIR` and the
  libcrypto of the PuTTY key reader point into the bundle. The package script fails if a file still refers to
  Homebrew or the build folders, and the workflow starts the bundled program once and fails if it loads anything
  from outside.
- **Signed ad hoc, not notarised.** Users remove the quarantine flag once
  (`xattr -dr com.apple.quarantine /Applications/QueryMole.app`); the README and the release notes say so.
- **No updates** on macOS in the preview: no Velopack library is bundled, so "Check for Updates ..." is disabled and
  the start-up question is not asked (ADR-0037's macOS part stays open).

## Consequences

Positive:
- Mac users get a build with 1.0.0 without delaying it; testing on real Macs can start.
- The Qt6 code and layout fixes of Linux serve macOS as well; no Cocoa-specific layout work.
- Windows and Linux are unchanged: `RuntimeDir` answers the program folder there.

Negative:
- macOS gets a release job that nobody can run locally except on a Mac; the first runs on GitHub will need fixes.
- Gatekeeper warns about an unidentified developer; without notarisation that stays.
- The package depends on Homebrew bottles (`pcre` is deprecated there, disabled from 2030-06-22) and on `-ld_classic`,
  which Apple has deprecated (ADR-0039's risks remain).
- Intel Macs and macOS versions older than the runner's get nothing.

## Alternatives considered

- **Keep macOS deferred until after 1.0.0 (ADR-0039 as it is):** no work now, but no Mac build to test with either.
- **macOS as a full platform in 1.0.0:** would make the release wait for testing that has not started.
- **Cocoa:** native look, but the forms are cut off and need layout work per dialog (ADR-0039).
- **Notarised package:** needs a paid Apple Developer account and the secrets in CI; can follow later without
  changing the bundle.

## Related

- ADR-0039 — superseded; its build notes stay in `docs/macos-setup.md`.
- ADR-0040 — releases from GitHub Actions; the macOS job joins them.
- ADR-0044, ADR-0045 — Qt6 and Fusion on Linux, now on macOS too.
- ADR-0037 — updates per platform; macOS stays open.
- ADR-0055 — 1.0.0; the preview does not hold it up.
