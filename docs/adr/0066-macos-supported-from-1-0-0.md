<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# ADR-0066 — macOS is a supported platform from 1.0.0: ADR-0059 amended

- Status: Accepted (owner, 2026-12-28); the check on a Mac and the macOS test job are still to be run
- Date: 2026-12-28
- Deciders: Harald Lapp (project owner)
- Amends: ADR-0059 ("a preview, not a supported platform"; the rest stands). Also ADR-0055's consequence "1.0.0 covers
  Windows and Linux only"

## Context

ADR-0059 ships macOS as a preview next to 1.0.0: a failing macOS build does not hold a release up, faults on macOS do
not block 1.0.0, and the preview "becomes a platform in a later release once it has been tested". The owner now wants
macOS supported from 1.0.0.

What exists (`docs/macos-setup.md`, section 8): the release workflow builds `QueryMole-<version>-macos-arm64.dmg` on
`macos-15`, starts the bundled program once and checks that it loads nothing from outside the bundle. The owner tried
the package on a Mac on 2026-12-25; what was looked at is not recorded.

`screenshots.yml` photographs the windows that need no server on macOS as well.

What does not exist:

- **A check of the program on a Mac.** The documentation lists as not checked: the main window, the menus (Qt uses the
  global menu bar), HiDPI, a connection, the SSH tunnel, and opening a downloaded `.dmg`.
- **Tests on macOS.** The test workflow runs on Linux only; the server matrix needs containers, which GitHub's Apple
  Silicon runners do not offer.
- **A notarised package.** Users have to run `xattr` in Terminal once. Notarising needs a paid Apple Developer account.
- **Updates.** "Check for Updates ..." is disabled on macOS.
- **Intel Macs and macOS before 15.**

1.0.0-rc.1 is prepared but neither tagged nor published (2026-12-28); its notes say that faults on macOS do not hold
1.0.0 up.

## Decision

1. **Supported means the same as on Windows and Linux:** a fault that would block a release there blocks it on macOS.
   Supported is Apple Silicon with macOS 15 or newer. Intel Macs and older versions stay out.
2. **The macOS package is a required part of a release.** In `release.yml` the job loses `continue-on-error`, and
   `publish` needs it as it needs Windows and Linux. A release has all three packages or is not published.
3. **1.0.0 waits for a check on a Mac,** written down like `docs/linux-manual-test.md` in `docs/macos-manual-test.md`:
   - opening the downloaded `.dmg` and the first start as the README describes it;
   - the main window, menus and shortcuts (global menu bar, Cmd and Ctrl), on a Retina and on an ordinary display;
   - connecting with and without TLS to MySQL and MariaDB, running, editing and applying results, scripts, exports;
   - the SSH tunnel with password, key file and agent; stored connections and options after a restart.

   Faults found are fixed or listed as known problems by the owner's decision. Another release candidate carries the
   fixes, since rc.1's notes say that macOS does not hold 1.0.0 up.
4. **The tests that need no container run on macOS in CI,** against one server installed with Homebrew on the runner.
   The matrix of six servers stays on Linux: server differences do not depend on the platform.
5. **Known limits of 1.0.0, named in the README and the release notes:** not notarised, and no updates in the program.
   Both are additions for a 1.x release. They need an Apple Developer account (notarisation) and ADR-0037's open macOS
   part (updates).
6. **The freeze of ADR-0055 stands.** Only fixes, tests and documentation for macOS go into 1.0.0. libdbspec in the
   macOS package (branch for ADR-0058) comes after 1.0.0 like the rest of that work.

With this ADR change: `release.yml`; `README.md` (platforms, download table), `ROADMAP.md` (road to
1.0.0, "After 1.0.0"), the macOS section of `AGENTS.md`, `docs/macos-setup.md`, the 1.0.0 release notes, and the status
lines of ADR-0059 and ADR-0055 in the index.

## Consequences

Positive:
- Mac users get a program that is tested and fixed like the others, and one release means the same on all platforms.
- Faults on macOS are found before 1.0.0 instead of by its users.

Negative:
- 1.0.0 comes later: by the manual check, the fixes it brings and another release candidate.
- Every later release depends on macOS too: on GitHub's runner, on Homebrew's current packages (they are not pinned)
  and on Apple's deprecated linker (`-ld_classic`). A change there can stop a Windows and Linux release until it is
  fixed or this ADR is amended.
- Every release needs someone with a Mac; the development machines are Windows and Linux.
- "Supported" with a Terminal command at the first start is a rough beginning, and users must fetch updates by hand.

## Alternatives considered

- **Keep the preview for 1.0.0, support in 1.1.0 (ADR-0059 as it is):** 1.0.0 is not delayed and keeps what rc.1's
  notes say. Costs: Mac users wait. The way out if the check in point 3 finds more than a few faults.
- **Supported, but the macOS job may still fail:** a release without its macOS package would then be normal, which
  is a preview under another name.
- **Notarisation and updates as conditions for 1.0.0:** the better first impression, but it needs the paid account, secrets in
  CI and new work on the updater during the freeze.
- **Intel Macs as well:** a second build and a second machine to check it on.

## Related

- ADR-0059 — the preview; bundle, widgetset Qt6 and signing stay as decided there.
- ADR-0055 — 1.0.0, freeze and release candidates.
- ADR-0037, ADR-0040 — updates per platform; releases from GitHub Actions.
- ADR-0044 — the manual checklist on Linux, the model for the one on macOS.
- ADR-0058 — libdbspec, after 1.0.0.
