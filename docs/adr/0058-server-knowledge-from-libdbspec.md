<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# ADR-0058 — Server knowledge from libdbspec: profiles, capabilities, splitting, catalog queries and DDL

- Status: Proposed (for a release after 1.0.0: the feature freeze of ADR-0055 stands; the work is done on a branch
  and merged after 1.0.0); decision 3 amended by ADR-0061 (editor API, source of the gate's cases)
- Date: 2026-12-12
- Deciders: Harald Lapp (project owner)

## Context

Three proposed decisions need facts about servers that the program does not have today:

- **ADR-0054** (server profiles, Manticore first) detects the server's kind from the handshake, confirmed by a query
  where needed, and derives named capabilities per kind and version range. It plans both as tables maintained by
  hand in Pascal, growing with each server that is tested.
- **ADR-0036** (table model with server dialects) needs per-dialect reading of a table, generated DDL and the list of
  features a server has.
- **`docs/multi-database-inventory.md`** (ADR-0010's seam) lists statement splitting per dialect (PostgreSQL `$$`
  bodies, SQL Server `GO`, SQLite), highlighting, and catalog queries for each database as the work beyond MySQL.

The owner keeps these facts in a separate project, **database-specs** (MIT): machine-readable, versioned and tested
against real servers, for MySQL, MariaDB, PostgreSQL, SQL Server, SQLite, Manticore and Sphinx. Its built bundle
`db-specs.json` is the interface for clients. Reading it correctly is not trivial (version ranges, "a missing
engine means unknown, never unsupported", regular expressions, lexical rules that depend on `sql_mode`), so the owner
started **libdbspec** (`aurora/libdbspec`, MPL-2.0): a Rust library with a C ABI that loads the bundle and answers
from it. Its ADR-0001 names QueryMole as the first consumer and leaves open how QueryMole builds and ships it. What it
offers (ABI 0.6, not stable yet, no release or tag yet):

- **Detection:** the library names the queries detection needs for a protocol (`NULL` = the handshake's version
  text); the caller runs each once and hands back the answers; the result is engine and version.
- **Profile** (one per server, immutable, shareable between threads): capabilities with four values (supported,
  partial, unsupported, unknown), keyword lookup, and derived profiles for session settings (`sql_mode`
  `ANSI_QUOTES`, `NO_BACKSLASH_ESCAPES`).
- **Lexer and splitter:** tokens with byte offsets for highlighting; units to send, with `DELIMITER`, `GO`,
  executable comments and `BEGIN ... END` blocks handled from the lexical spec.
- **Query contracts** (`introspection.list-columns`, `list-indexes`, ... 20 of them): the variant for the profile,
  placeholders in the driver's style (`?` for Connector/C), and transforms that turn rows of engines without a
  catalog into the contract's columns (Manticore: `DESCRIBE`, `SHOW TABLE t INDEXES`).
- **Operations** (`ddl.add-column`, `ddl.rename-column`, `session.cancel-query`, ... 25 of them): statements rendered
  for the profile, with identifiers and strings quoted for the dialect; `QuoteIdentifier` / `QuoteString` directly.
- **A Pascal binding** in libdbspec's repository (`bindings/pascal/src`: `DbSpec.Native`, `DbSpec.Types`,
  `DbSpec.Strings`, `DbSpec`), layered like velopack-pas; FPC 3.2 tested in libdbspec's CI. It loads the library at
  run time (`DbSpecLibraryName`, else `DBSPEC_LIBRARY`, else next to the executable, else the search path), checks the
  ABI version, and `DbSpecTryLoad` lets a program run on without it.

The program already ships one Rust library through a C ABI and a Pascal binding of the owner's: Velopack through
velopack-pas (ADR-0014, ADR-0018). Its native library is taken from a velopack-pas release when the submodule is on a
release tag, and otherwise built from source in an AlmaLinux 9 container (`tools/package-appimage.sh`), so that it
runs on the glibc the AppImage targets (ADR-0027).

What database-specs covers today, compared with ADR-0054's first needs: the Manticore facts are recorded (aliases from
28.4 and only as select-list prefixes; no `SHOW FULL COLUMNS`; Buddy's empty answers to `SHOW INDEX` and others),
but as notes and EBNF, not yet as named capabilities: the bundle has 17 capabilities (`dml.returning`,
`schema.stored-routines`, `query.window-functions`, ...), none for table aliases or qualified columns. The bundle is a
few MB: 2.2 MB at the commit libdbspec pins, about 7 MB in a current database-specs build that includes the
`verification` section (test results, about 3 MB, not needed at run time); `syntax` and `keywords` take another 0.9 MB.

## Decision

Proposed:

1. **libdbspec is the source of server knowledge.** Detection, capabilities, splitting and tokens for dialects other
   than MySQL's, catalog queries of servers without MySQL's catalog, and generated statements for dialects other than
   MySQL's come from libdbspec and the database-specs bundle, not from tables in Pascal or C. A fact that is missing
   is added to database-specs (a capability, a query variant, an operation), with its test there; QueryMole gets it by
   moving the pin. QueryMole keeps no copy of these facts.

   **Direction, including MySQL and MariaDB:** the lexical rules (comments, strings, identifiers, client commands such
   as `DELIMITER`), the keyword lists per server and version, and statement splitting are to come from libdbspec for
   *every* dialect, MySQL and MariaDB included; no second source for them is kept in QueryMole in the long run. For
   MySQL and MariaDB the switch is its own step, gated as decision 3 says (identical results on the matrix first);
   until then the existing splitter and highlighter run unchanged.

2. **This amends ADR-0054, it does not supersede it.** ADR-0054's structure stays: a profile per connection; code asks
   for a capability, never for the kind or version; the backend is given the capabilities it needs (its decision 3);
   Manticore first with a container in the matrix; the connect dialog and stored connections unchanged; unknown
   servers behave as today. What changes:
   - its rule table for detection (decision 1) becomes libdbspec's detection; the program runs the queries the
     library names on the new connection (a failing one, such as `SHOW VERSION` on MySQL, is an empty answer, not an
     error for the user);
   - its hand-maintained capability table (decision 2) becomes `TDbProfile.Capability`. The program maps the four
     values per use: **unsupported** turns a function off or changes the generated SQL; **supported** and
     **unknown** keep today's behaviour (unknown is never treated as unsupported, which is ADR-0054's "never worse
     than today"); **partial** is decided per capability in code, with the database-specs note as the reason;
   - the capabilities ADR-0054 names (table aliases, columns qualified by table name, column details) are requested
     from database-specs as named capabilities before the Manticore work starts (follow-up below). Until they exist,
     the Manticore work waits; no interim Pascal table.
   - One profile is detected per connection made from the connect dialog and shared, immutable, with the result
     tabs' and the cancel connection's threads; a connection whose session settings differ gets a derived profile
     (`WithSetting`). This answers ADR-0054's concern about shared state per connection.
   - **The profile is detected again whenever the main connection is made again:** after a reconnect (ADR-0043), with
     File > Connect, and for the connection test of the connection manager, because the server behind an address can
     change (failover, upgrade). The old profile is released when the last thread using it is done.
   - **Detection queries are read-only.** The queries the library names at connect come from a data file. QueryMole
     runs only statements that start with `SELECT`, `SHOW`, `DESCRIBE`, `DESC` or `EXPLAIN`, and refuses (and
     traces) anything else; the user's own statements are not affected. This keeps a changed bundle file from
     running anything that writes at connect, so the file needs no signature (the program's folder is writable for
     the user who runs it, as the program itself is).

3. **What is used where** (each item still needs its own implementation work and matrix tests; this ADR decides the
   source, not the order):
   - *ADR-0054:* detection and capabilities, as above.
   - *Catalog queries:* for kinds whose catalog differs from MySQL's (Manticore first: `introspection.list-columns`
     instead of `SHOW FULL COLUMNS`, `list-indexes` instead of Buddy's empty `SHOW INDEX`), the schemata tree and the
     result grid's key detection use the query contract, bound with `?` placeholders, and its transform. For MySQL and
     MariaDB the existing `myx_catalogs.c` / `SHOW` paths stay.
   - *Splitting and tokens:* libdbspec's lexer and splitter are the source for all dialects. For dialects the
     program does not handle yet (PostgreSQL, SQL Server, SQLite) they are used as soon as the driver seam exists. For
     MySQL and MariaDB the order is: (1) the highlighter's keyword lists per server and version, (2) the lexer for
     highlighting, (3) the splitter. Each step needs a check on the matrix that the old and the new source give
     identical results for the test scripts (units, tokens, colours); the original's behaviour is the reference, so a
     difference is a bug of one side that is settled in database-specs or in the program, never accepted silently.
     Until a step passes, its old code stays. What libdbspec does not offer yet (the syntax check, the EBNF
     diagrams, the highlighting classes) is asked of it in `docs/libdbspec-requests.md`; each use in the program
     needs its own ADR (ADR-0047).
   - *Quoting:* SQL the program generates for a non-MySQL kind quotes through the profile (`QuoteIdentifier`,
     `QuoteString`), which also respects `ANSI_QUOTES`.
   - *DDL (ADR-0036):* the operations are single changes (add a column, rename a column, ...); ADR-0036 writes one
     `ALTER TABLE` from the difference of two models. Whether ADR-0036's dialects are built on the operations, use
     them only for dialects other than MySQL's, or not at all is **not decided here**; ADR-0036 decides it when it is
     designed. Reading a table into ADR-0036's model may use the introspection contracts.

4. **Integration modelled on velopack-pas:**
   - libdbspec is a git submodule in `third_party/libdbspec`, pinned to a release tag (a commit while no release
     exists). The project adds `../third_party/libdbspec/bindings/pascal/src` to its unit path; only that folder is
     compiled into the program.
   - The library is loaded at run time with `DbSpecTryLoad`, from next to the program file or from `DBSPEC_LIBRARY`.
     **QueryMole starts and works without it**: no library or no bundle means no profile beyond today's MySQL/MariaDB
     handling (ADR-0004), exactly the current behaviour. The binding's ABI check refuses a library of another major
     version or an older minor one; that is handled like a missing library, and written to the trace (`QBR_TRACE`).
     So that a missing library can be diagnosed without a trace, the About dialog gets one line: the library's
     version and the bundle's date, or "not loaded".
   - The submodule pins binding and library together: the binary comes from the same tag as the binding, so the 0.x
     ABI need not be stable for QueryMole to use it.

5. **Open questions of libdbspec ADR-0001:**
   - **(a) Prebuilt or built from source — recommended: prebuilt, with the Velopack fallback.** `tools/package.sh`,
     `tools/package-appimage.sh` and the CI workflows take `dbspec.dll` (win-x64) and `libdbspec.so` (linux-x64) from
     the libdbspec release the submodule is on, checked against the release's checksums; `DBSPEC_LIBRARY` names a
     ready file instead. When the submodule is not on a release tag, `package-appimage.sh` builds the library from
     source in the AlmaLinux 9 container (as for Velopack), and the Windows DLL is cross-built in the distrobox with
     `cargo build --release --target x86_64-pc-windows-gnu`. The everyday `./build.sh` needs no Rust: a developer
     without the library runs the program without libdbspec, or points `DBSPEC_LIBRARY` at one. As for the other
     DLLs, `tools/package.sh` checks the imports of `dbspec.dll` and stops when it needs anything but Windows' own
     libraries (a Rust `windows-gnu` build should not; if it does, libdbspec links the MinGW runtime statically).
   - **(b) The bundle — recommended: a separate file next to the library, the runtime form.** `db-specs.json` is
     shipped next to the program file (not embedded into the library or into `querymole`), so an update of the facts
     is a file, and the binding's `LoadFromFile` reads it. It is the bundle libdbspec's release was tested with, taken
     from the same release. QueryMole asks database-specs / libdbspec for a **runtime bundle** without
     `verification` and `syntax` (follow-up); until it exists, the full bundle is shipped as it is. QueryMole never
     edits or strips the bundle itself: it is another project's interface. Embedding (the bytes in a resource of
     `querymole`, loaded through `LoadFromBytes`) stays possible if a single-file layout is ever needed; not chosen.
   - **(c) Packaging:** the library and the bundle go next to the program file in the Windows folder (portable zip
     and Velopack package) and in the AppImage's `usr/bin`, where the binding looks first; Velopack updates carry them
     like any other file of the program (ADR-0037). `licenses/libdbspec/` holds libdbspec's MPL-2.0 text and
     database-specs' MIT text.
   - **(d) Licence: compatible.** libdbspec (library and binding) is MPL-2.0 without an "Incompatible With Secondary
     Licenses" notice, so it can be combined with GPL-2.0-or-later code (MPL-2.0 section 3.3); its source is public in
     the pinned submodule, which meets MPL-2.0's source requirement for the files QueryMole ships. The Pascal files of
     the binding that are compiled into the program stay MPL-2.0 (file-level copyleft; the rest of the program stays
     GPL-2.0-or-later) and are named as such in `NOTICE` and `docs/licenses.md`. The bundle is MIT. Both are entered
     with the implementation (ADR-0047 rule 6).

6. **ADR-0047's rules:** nothing visible changes for MySQL and MariaDB; the existing paths stay there, and the matrix
   test checks that the detected profile is `mysql` / `mariadb` with the version Connector/C reports (as
   `TestDetectedVersionMatchesServer` does). The change shows only on servers the program handled wrongly before
   (Manticore: functions off instead of error dialogs, ADR-0054), in the original's way of disabling what a server
   lacks; no new option, no new dialog, no change to stored files. A test run without the library checks that the
   program behaves as today.

**Condition for the plan:** the Manticore work and the prebuilt packaging need a tagged libdbspec release and the named
capabilities in database-specs. If neither exists when the work for the release after 1.0.0 starts, this ADR is
looked at again (an interim solution in QueryMole, or a later release); it is not stretched.

Not decided here: the date of the MySQL and MariaDB steps in 3 (the direction is decided, the order and the gate are
in 3); ADR-0036's use of operations (see 3); whether
the C backend's query builder (`myx_query.cpp`) gets more from libdbspec than the capabilities ADR-0054 passes it;
macOS (deferred, ADR-0039; libdbspec builds `libdbspec.dylib`).

## Consequences

Positive:

- ADR-0054's detection rules and capabilities, and later servers, become database-specs changes with tests against
  real servers, not Pascal tables that duplicate them; a new server or version boundary needs no QueryMole code
  where the capability already exists.
- Catalog queries for servers without MySQL's catalog (Manticore's `DESCRIBE`) and splitting for other dialects come
  ready, which is a large part of the inventory's PostgreSQL step.
- One profile per connection, immutable and shareable, fits the threads of result tabs and query cancel.
- Without the library the program is exactly today's; the risk for MySQL and MariaDB users is the detection queries
  at connect, nothing else.
- The pattern (submodule, binding on the unit path, run-time loading, release asset with a source fallback) is the
  one already in use for Velopack.

Negative / costs:

- **A Rust toolchain in the build** wherever the library is built from source: the AlmaLinux 9 container for the
  AppImage and the distrobox for the Win64 cross-build (`x86_64-pc-windows-gnu`, MinGW-w64) while the submodule is
  not on a release tag; the test container (`tests/ci/Containerfile`) needs either the release asset (network) or
  cargo. This is the cost ADR-0003 avoided for the backend; here it is bounded to one library and to the fallback.
- **A third native binary to ship** (after the backend libraries and Velopack's), plus a data file of several MB, in
  both packages and in every update.
- **The bundle format is a cross-project interface:** QueryMole depends on database-specs' `format_version` and on
  libdbspec's ABI. A format change means a new libdbspec release and a new pin before QueryMole can take new facts.
- **Detection queries at every connect:** each query the bundle names for the MySQL protocol runs once per
  connection made from the connect dialog (failing ones are expected); one or a few round trips more than today.
- **Waiting on two other projects:** the Manticore work needs named capabilities in database-specs, and the
  prebuilt path needs libdbspec releases built for an old enough glibc; both are outside this repository.
- More moving parts in a failure: a wrong fact in database-specs now turns a function off in QueryMole. The rule that
  unknown is never unsupported limits that to facts someone recorded.

## Alternatives considered

- **ADR-0054 as written, a capability table in Pascal.** No new dependency, but it duplicates facts that are already
  kept and tested in database-specs, and every other consumer of those facts would keep its own copy.
- **Pascal constants generated from the bundle** (allowed by database-specs' README). No runtime dependency and good
  for capabilities alone, but splitting, query variants, transforms and quoting are logic; a generator would
  re-implement libdbspec in Pascal.
- **Supersede ADR-0054.** Most of it (profile per connection, capabilities instead of version checks, the backend
  given capabilities, Manticore first, the server list) stays valid; only its two tables change source.
- **Build from source as the only way** (cargo in `build.sh` and every CI job). Always matches the submodule, but
  puts Rust into every developer's and every CI build; kept as the fallback, as for Velopack.
- **Link `libdbspec.a` statically into `querymole`.** One file less, but the library becomes required (no start
  without it), and linking a Rust staticlib's runtime dependencies through FPC on two platforms is its own work.
- **Embed the bundle into the library or into `querymole`.** One file less, but every change of facts needs a new
  binary, and the program file grows by several MB.
- **Copy the binding into this repository.** As with velopack-pas: the binding is maintained with the library and
  shared with other programs.

## Related

- ADR-0054 — server profiles and capabilities; amended: its detection rules and capability table come from libdbspec.
- ADR-0036 — table model with server dialects; may use libdbspec's introspection contracts and operations (open).
- ADR-0010 and `docs/multi-database-inventory.md` — the driver seam; libdbspec gives dialect knowledge (splitting,
  catalog queries, quoting), not drivers.
- ADR-0047 — the rules for features after parity (additive, unchanged for MySQL and MariaDB, licence check).
- ADR-0014, ADR-0018 — Velopack and velopack-pas, the model for submodule, binding and run-time loading.
- ADR-0027, ADR-0037 — the AppImage's glibc baseline and the update packages that carry the library and bundle.
- ADR-0003 — the C backend; the Rust toolchain it avoided enters here, bounded to one library.
- ADR-0004 — MariaDB's version reading through Connector/C, which the detection test compares with.
- ADR-0011, `docs/licenses.md` — GPL-2.0-or-later and the licence check (MPL-2.0 compatible, MIT).
- libdbspec ADR-0001 (`aurora/libdbspec`, `docs/adr/0001-rust-library-with-c-abi-over-the-database-specs-bundle.md`)
  — the library, its scope and the questions decided in decision 5 here.
- Follow-ups outside this repository:
  - database-specs: named capabilities for ADR-0054's needs (table aliases, columns qualified by table name, column
    details), with Manticore's version ranges.
  - database-specs / libdbspec: a runtime bundle without `verification` and `syntax`, published with libdbspec's
    releases.
  - libdbspec / database-specs: what QueryMole asks for beyond slice 2 (splitting and highlighting for every
    dialect, a syntax check with error positions, EBNF and railroad diagrams for documentation, and more) is in
    `docs/libdbspec-requests.md`.
  - libdbspec: tagged releases with `dbspec.dll` (win-x64), `libdbspec.so` (linux-x64, built for glibc 2.34 or
    older, as ADR-0027 needs), the runtime bundle, the licence texts and checksums, and a fetch script like
    velopack-pas's `fetch-native.py`.
