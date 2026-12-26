<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# ADR-0062 — Drag the query editor higher

- Status: Accepted
- Date: 2026-12-26
- Deciders: Harald Lapp (project owner)

## Context

The query editor in the toolbar is three lines high and grows with the text up to ten. To write or read a longer
statement comfortably there is only "Maximize Query Edit" (F11), which changes the whole layout. The original has no
way to keep the small editor higher.

## Decision

A handle (a row of dots) below the query editor can be dragged. The height set this way is a **minimum**: the editor
still grows with the text up to ten lines. It is never lower than the original three lines and at most half the window
high. A double click on the handle restores the original behaviour. The height is stored as the option
`SQLEditorHeight` (0 = not set). The handle is hidden while the editor is maximized.

## Consequences

- Until the handle is dragged the editor behaves as before; the dots are the only visible addition.
- The previous release ignores the unknown option and drops it when it saves the options.
- Fixed with it, independent of the handle: the editor grows at once on Enter, not only on the next key.

## Alternatives

- A higher minimum for everybody: takes room from the results also when it is not wanted.
- A setting in the options dialog: harder to find and to try than dragging.

## Related

ADR-0001 (the original is the blueprint), ADR-0047 (additive features).
