<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# ADR-0064 — Flatter dialogs under Qt6

- Status: Accepted
- Date: 2026-12-27
- Deciders: Harald Lapp (project owner)

## Context

Under Qt6 (ADR-0061) the dialogs show the original's group boxes as double frames, page controls add a further frame
around them, and the gradient bar of the options pages looks dated. The look was tried as a prototype behind an
environment variable (ADR-0063).

## Decision

The flatter look is the program's look under Qt6; there is no switch. Unit `ModernLook` applies it when a dialog
shows:

- a group box is a bold caption with a line, without side frames;
- page controls lose the frame around their pages;
- the options pages have a plain title with a line instead of the gradient bar, and a lighter side bar.

Options, connect, SSH tunnel, search and replace, and the table editor use it. Controls are not moved in the forms,
and texts, order and behaviour stay the original's. The main window stays as it is.

This supersedes the last point of the decision of ADR-0063: the look is part of 1.0.0. It is an exception to
ADR-0001 ("the original is the blueprint") for the look of dialogs only.

## Consequences

- The dialogs look calmer, but no longer like the original's.
- A new dialog with group boxes has to call `ModernLook`, in `OnShow`: `ShowModal` creates the Qt widgets anew.
- The content of a group box starts a few pixels lower.
- The Win32 build, which is not released, keeps the original's look.

## Alternatives

- Keep it as a hidden prototype: nobody would see it.
- A setting to choose the look: two looks to check on three platforms.

## Related

ADR-0001, ADR-0061, ADR-0063.
