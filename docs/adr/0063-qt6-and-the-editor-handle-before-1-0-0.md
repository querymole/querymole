<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# ADR-0063 — Qt6 on Windows and the editor handle still go into 1.0.0

- Status: Accepted
- Date: 2026-12-26
- Deciders: Harald Lapp (project owner)

## Context

ADR-0055 froze the features of the 1.0 line from `1.0.0-beta.1` on: `master` takes only fixes, documentation and
tests. On the branch `qt6-everywhere` Windows moved to Qt6 with one font on all platforms (ADR-0061), and the query
editor got a handle to drag it higher (ADR-0062). `1.0.0-rc.1` is prepared but not tagged yet.

From 1.0.0 on the program promises compatibility. Changing the widgetset of the Windows version in a 1.x release would
change how it looks for every user of a finished version.

## Decision

- As an exception to the feature freeze of ADR-0055, the branch is merged into `master` before `1.0.0-rc.1` is tagged:
  Qt6 on Windows, the shared fonts and the editor handle are part of 1.0.0.
- After the merge the freeze applies again.
- 1.0.0 is not released before a candidate built this way has been installed, updated to from `1.0.0-beta.3` and used
  on Windows.
- The flatter look of some dialogs is a prototype, not a feature of 1.0.0: it shows only when the environment variable
  `QBR_MODERN_DIALOGS` is set. Making it the default, or removing it, needs its own decision.

## Consequences

- One widgetset to maintain and to test for the whole 1.x line.
- The candidate carries more risk than a release candidate normally does; faults it finds may need further candidates.
- The handle's dots are visible without being switched on, which departs from "off by default" (ADR-0047). Its
  behaviour changes only when it is used.

## Alternatives

- Move Windows to Qt6 in 1.1.0: keeps the freeze, but changes the look of a finished version in a minor release.
- Keep Win32 for the whole 1.x line: keeps two widgetsets and two looks to maintain.

## Related

ADR-0047, ADR-0055, ADR-0061, ADR-0062.
