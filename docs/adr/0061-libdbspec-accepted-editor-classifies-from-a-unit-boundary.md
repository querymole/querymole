<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# ADR-0061 — libdbspec: ADR-0058 accepted; highlighting and splitting classify again from a unit boundary, behind an equality gate

- Status: Proposed (for a release after 1.0.0, with ADR-0058: the feature freeze of ADR-0055 stands; accepting it also
  sets ADR-0058 to Accepted)
- Date: 2026-12-27
- Deciders: Harald Lapp (project owner)

## Context

ADR-0058 (Proposed, 2026-12-12) makes libdbspec the source of server knowledge. Since then, in this repository and in
libdbspec:

- **The integration of ADR-0058's decisions 1, 2, 4, 5 and 6 is built** on the branch `feature/libdbspec` (not merged;
  the freeze stands): `third_party/libdbspec` is a submodule on the release tag `v0.2.0` (C ABI 0.8); `DbSpecSupport`
  loads the library and `db-specs.json` at start with `DbSpecTryLoad` and never fails; `TMySQLConn` detects a profile
  after every connect and reconnect, running only statements that start with `SELECT`, `SHOW`, `DESCRIBE`, `DESC` or
  `EXPLAIN`; the About dialog names the library, its licence and the bundle format, apart from the original's
  copyright; `tools/fetch-dbspec.sh` puts library, bundle and licences into the Windows and AppImage packages from the
  release (checked against `SHA256SUMS`; `dbspec.dll` is checked to import only Windows' own libraries). The matrix
  test `TConnectTest.TestDetectedProfileMatchesServer` compares the detected engine and version with Connector/C's on
  MySQL 5.7, 8.0, 8.4, 9 and MariaDB 10.11, 11.4, and is skipped without the library. Nothing in the program uses the
  profile yet, so nothing visible changes.
- **libdbspec changed the shape of the editor API.** `docs/libdbspec-requests.md` (request 2) asked for line-based
  highlighting, `highlight(line, state_in) -> tokens, state_out`, because SynEdit stores one value per line (`Range`)
  and re-scans until the state at a line's end is unchanged. libdbspec's ADR-0005 (Accepted, 2026-12-26) replaced it:
  database-specs' context rules classify a word by the whole statement (whether `INT` in line 3 is a type depends on
  `CREATE TABLE t (` in line 1), so a per-line state would have to carry the statement's tokens. Instead the client
  keeps the classified tokens, asks for the units (`split_from`), finds the one that contains the first changed
  offset (`unit_at`) and classifies again from that unit's start, with the terminator in effect there (`terminator`
  per unit) and a derived profile if an earlier unit changed `sql_mode` (`changes_setting`), until the tokens equal
  the old ones. ABI 0.8 has this (`highlight_from`, `split_from`, `unit_at`; the Pascal binding gives offsets in the
  `string`'s own unit as well as in bytes).
- **What the program has to be compared with.** The highlighter is `TUCESQLHighlighter` (`app/compat`, derived from
  SynEdit's `TSynSQLSyn`, ADR-0012); the script panel splits with its own tokenizer and keeps per-line state in
  `TLineData` (`ScriptPanel.pas`: statements of the line, end state of the lexer, pending command, the active
  `DELIMITER`). Both are the original's behaviour, which is the reference (ADR-0001).

ADR-0058 decision 3 already fixes the order for MySQL and MariaDB (keyword lists per server and version, the lexer for
highlighting, the splitter) and the gate (identical results on the matrix first; a difference is a bug of one side),
but it assumed the line-based form for highlighting, and it leaves open where the cases for the gate come from.

## Decision

Proposed:

1. **ADR-0058 is accepted** for what is built (decisions 1, 2, 4, 5, 6 as written), with its date for the merge:
   after 1.0.0. Decision 3 stays as written except for the part replaced by decision 2 here.
2. **Highlighting uses libdbspec's editor API as libdbspec's ADR-0005 defines it, not a line API.** Request 2 in
   `docs/libdbspec-requests.md` ("line-based and incremental use") is superseded; the file says so. The program's side
   of the bookkeeping, which libdbspec leaves to the client: a token cache per document; after a change, `split_from`
   from the cached unit start before the change, `unit_at` for the first changed offset, `highlight_from` with that
   unit's terminator and settings from there until the tokens match the cache; a mapping of the tokens onto lines for
   the editor. `TLineData` already holds the statement boundaries, the delimiter and the pending command per line and
   is the starting point for the cache; SynEdit's per-line `Range` is not used to carry classes. How this fits into
   `TUCESQLHighlighter` (SynEdit asks per line for tokens and attributes) is the implementation's design, decided
   in the ADR of step 2 below, not here. A line API (`highlight_line`, lexical classes only) may be requested later
   if the cache is too slow; it is not a precondition.
3. **The equality gate is a test on the matrix, in three steps, in ADR-0058's order. Each step has its own short ADR
   before the program switches to the library for it** (ADR-0058 decision 3 and ADR-0047 stand): (1) keyword lists
   per server and version (`Profile.Keyword`), (2) token classes (`highlight_from`) against what
   `TUCESQLHighlighter` colours, (3) units (`split_from`) against what the script panel sends. The old code stays
   until its step passes. The old code is the reference: a difference is a bug that is settled in database-specs
   (a case and a fix there, then a new pin) or in the program; it is not accepted silently. Where the original's
   behaviour is itself wrong for a current server, the owner decides, and the decision is written down in the ADR of
   that step with the case.
4. **The cases come from QueryMole.** A corpus of SQL scripts, kept in this repository (`tests/sql/`, a folder of
   `.sql` files with a short header per file naming the servers it is meant for): the statements the test units
   already send, plus scripts for what ADR-0058 names (`DELIMITER`, `BEGIN ... END` bodies, executable comments
   `/*! */` and `/*M! */`, `ANSI_QUOTES` and `NO_BACKSLASH_ESCAPES`, unterminated strings and comments, UTF-8 text).
   The comparison runs the old code and libdbspec on each script and compares keywords, tokens with colours, and
   units; it runs on the server matrix, because `sql_mode` and the version decide what is a keyword. The same scripts
   are offered to database-specs as cases for its `tests/split` and highlight fixtures, so the other side tests them
   against real servers too.
5. **What libdbspec lacks goes back as requests, not as code here.** Each gap found by the gate becomes an entry in
   `docs/libdbspec-requests.md` (or a fix in database-specs); QueryMole keeps no second table of facts (ADR-0058
   decision 1).
6. **Not part of this decision and not started:** code completion (libdbspec ADR-0004 is only proposed; the schema
   names would come from the program's own cache), the syntax check with positions (request 3, nothing in ABI 0.8),
   the documentation diagrams (request 4). Each needs its own ADR and, being new features, ADR-0047's rules.

Not decided here: the design of the token cache and its fit into SynEdit (ADR of step 2); the format and size limits
of the corpus beyond the cases above; whether the corpus also runs without the library (it needs it for the new side;
the old side's results could be checked in as expected files so that the gate is not lost when the library is
missing).

## Consequences

Positive:

- Highlighting gets the classes of database-specs' reference, context rules included, also across lines, which the
  line-based form could not give; the library stays stateless and its profile shareable.
- The same calls serve highlighting, "run the statement under the cursor" and script execution; the splitter and the
  highlighter agree by construction once both are switched.
- The gate turns "libdbspec behaves like the original" into a test on six servers instead of an assumption, and
  every difference ends in a test case in database-specs.
- The work stays in small steps, each invisible to users when its gate passes, each with the old code as the way back.

Negative / costs:

- **The client does the bookkeeping** that SynEdit's `Range` did: a token cache per document, re-classifying from a
  unit start, mapping tokens to lines. For a long script a change in an early unit re-classifies much of the rest if
  the terminator or a setting changes; libdbspec measured about 60 ms for 211 KB of SQL, which is acceptable, but
  the editor must not block on it.
- **A corpus to build and keep**, and a comparison harness that drives two highlighters. The harness needs the
  library and the bundle, so the gate cannot run on a machine without them.
- **Three more small ADRs** before the code switches; that is the price of ADR-0047's rule, kept deliberately.
- **The old behaviour is the reference, and it is old:** differences where libdbspec is right for MySQL 9 or MariaDB
  11 and the original is wrong will come up; each is an owner decision with a case, not an automatic fix.
- Nothing is gained for users until step 1 is switched; until then the integration only detects servers.

## Alternatives considered

- **Insist on a line API in libdbspec** (request 2 as written). Rejected by libdbspec's ADR-0005 for a reason that
  holds here: the context rules look at the whole statement, so a per-line state that reproduces them would have to
  carry the statement's tokens. A later lexical-only `highlight_line` stays possible.
- **Keep SynEdit's `Range` as the carrier and approximate the context rules per line.** Fast to build, but the
  classes would differ from the reference in exactly the cases database-specs' rules exist for (type after `(`,
  name after `FROM`, function before `(`), and the gate would fail on them.
- **Switch highlighting and splitting at once, without the gate.** Less work, and no way to tell whether a changed
  colour or a changed unit is a bug; ADR-0058 ruled this out and the original is the blueprint (ADR-0001).
- **Keep the old highlighter and splitter for MySQL and MariaDB permanently** and use libdbspec only for other
  dialects. No risk for the existing dialects, but two sources of facts (ADR-0058's direction names this as the
  thing to avoid) and the same keyword lists and rules maintained twice.
- **Rewrite ADR-0058 to include all of this.** ADRs are immutable; ADR-0058 stays as the record of the decision, and
  this one amends its decision 3.

## Related

- ADR-0058 — server knowledge from libdbspec: accepted by this ADR; its decision 3 amended (editor API, the source of
  the gate's cases).
- ADR-0054 — server profiles and capabilities; unchanged by this ADR (detection and capabilities come from ADR-0058).
- ADR-0047 — features after parity: additive, off by default, in the original's style; each step switches behind its
  own ADR.
- ADR-0012 — the SQL editor as a UniCodeEditor-compatible layer over SynEdit; the token cache has to fit it.
- ADR-0001 — the original is the blueprint; its behaviour is the reference of the gate.
- ADR-0004 — Connector/C's version reading, which the detection test compares with.
- libdbspec ADR-0005 (`aurora/libdbspec`, `docs/adr/0005-editor-api-reclassify-from-a-unit-boundary.md`) — the editor
  API this ADR adopts; libdbspec ADR-0004 (code completion, proposed) and its `docs/roadmap.md`, steps 1 and 2.
- `docs/libdbspec-requests.md` — request 2 superseded by decision 2; gaps found by the gate are added there.
- `docs/multi-database-inventory.md` — the dialects whose splitting and highlighting come from the same API once the
  driver seam exists.
