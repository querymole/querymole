# Architecture Decision Records

Binding decisions for query-browser-revival. Each ADR is immutable once
accepted; to change a decision, add a new ADR that supersedes the old one (and
mark the old one `Superseded by ADR-XXXX`).

Template: Status · Context · Decision · Consequences · Alternatives ·
Related.

| ADR | Title | Status |
|---|---|---|
| [0001](0001-revive-as-fork-windows-ui-as-blueprint.md) | Revive the Query Browser as a fork; the Windows UI is the blueprint | Accepted; first milestone completed by ADR-0047 |
| [0002](0002-port-ui-to-lazarus-lcl.md) | Port the UI to Free Pascal / Lazarus (LCL) | Accepted |
| [0003](0003-keep-c-backend-as-transition-layer.md) | Keep the C backend as a transitional layer, built with CMake | Accepted (transitional) |
| [0004](0004-mariadb-connector-c-and-server-support-matrix.md) | MariaDB Connector/C as client library; server support matrix | Accepted |
| [0005](0005-tls-preferred-with-plaintext-fallback.md) | TLS "preferred" with fallback to an unencrypted connection | Accepted (default); UI option deferred; mechanism replaced by ADR-0042 |
| [0006](0006-generated-pascal-interface-layer-with-original-names.md) | Generate the Pascal interface layer under the original unit and type names | Accepted |
| [0007](0007-replace-third-party-delphi-libraries.md) | Replace third-party Delphi libraries with LCL equivalents and thin shims | Accepted |
| [0008](0008-ui-fidelity-via-dfm-conversion-and-screenshots.md) | UI fidelity: convert the DFMs, review by screenshots | Accepted; reference screenshots outstanding |
| [0009](0009-hidpi-and-vector-icons.md) | HiDPI scaling and vector icons come after functional parity | Proposed (deferred) |
| [0010](0010-multi-database-support-via-driver-seam.md) | Other RDBMS (PostgreSQL) via a driver seam, after parity | Proposed (design seam only) |
| [0011](0011-license-gpl-2-or-later.md) | License: GPL-2.0-or-later, as the original | Accepted |
| [0012](0012-sql-editor-compatibility-layer-over-synedit.md) | SQL editor: a UniCodeEditor-compatible layer over SynEdit | Accepted; visual review outstanding |
| [0013](0013-inline-help-reference-and-multiple-servers.md) | Inline help (reference) with several servers and versions | Superseded in part by ADR-0016 |
| [0014](0014-release-packaging-and-updates-with-velopack.md) | Release packaging and updates with Velopack | Accepted (packaging and updates in use) |
| [0015](0015-mpl-1-1-only-components-and-the-help-viewer.md) | MPL-1.1-only components and the help viewer | Proposed (IpHtml part resolved by ADR-0016; SynEdit part open) |
| [0016](0016-help-from-the-connected-server.md) | Help reference from the connected server | Accepted (implemented) |
| [0017](0017-trim-menus-for-first-release.md) | Trim the menus for the first release | Accepted |
| [0018](0018-update-check-with-velopack-pas.md) | Update check with velopack-pas and GitHub releases | Accepted (verified on Windows and Linux) |
| [0019](0019-user-data-directory-of-the-original.md) | User data directory: the original's folder on each platform | Superseded in part by ADR-0030 (new folder with import) |
| [0020](0020-cancel-queries-on-the-server.md) | Cancel queries on the server, never the wrong one | Accepted (implemented; Windows cross-built only) |
| [0021](0021-no-os-specific-password-storage-outside-windows.md) | No "OS Specific" password storage outside Windows (for now) | Accepted (implemented on Linux) |
| [0022](0022-global-copy-paste-hotkeys-on-windows-only.md) | Global copy/paste hot keys on Windows only | Accepted |
| [0023](0023-pin-gtk-dpi-to-96.md) | Pin GTK's dpi setting to 96 on Linux | Deprecated (removed with GTK2, ADR-0044) |
| [0024](0024-gtk2-for-the-first-release-then-qt.md) | GTK2 for the first release, a move to Qt afterwards | Accepted (principle); superseded in part by ADR-0044 |
| [0025](0025-keep-the-package-id-when-renaming.md) | Keep the Velopack package id and the update feed when the application is renamed | Superseded by ADR-0030 |
| [0026](0026-first-release-as-alpha-without-updater.md) | First public release as an alpha: no updater, own version, About dialog with the revival's credits | Accepted (principle); copyright sentence amended by ADR-0031, credits and licence note by ADR-0032; updates superseded by ADR-0037; version include amended by ADR-0041 |
| [0027](0027-linux-appimage-built-on-almalinux-9.md) | Linux release as an AppImage, bundled GTK2 and backend built on AlmaLinux 9 | Accepted; toolkit changed to Qt6 (ADR-0044) |
| [0028](0028-bundled-tahoma-substitute-outside-windows.md) | Ship Wine's Tahoma stand-in and use it for the forms outside Windows | Accepted |
| [0029](0029-search-fields-match-parts-of-names.md) | Search fields: input without wildcards matches parts of names | Proposed |
| [0030](0030-rename-to-querymole.md) | Rename the application to QueryMole before the public announcement | Accepted (implemented; busy animation open; About picture: ADR-0032; icon: ADR-0033) |
| [0031](0031-copyright-notice-of-the-maintainer.md) | Copyright notice of the project maintainer in NOTICE and the About dialog | Accepted |
| [0032](0032-querymole-artwork-in-the-about-dialog.md) | QueryMole artwork in the About dialog | Accepted (implemented) |
| [0033](0033-querymole-icon-replaces-the-lightning-bolt.md) | The QueryMole icon replaces the lightning bolt | Accepted (implemented; Windows not verified) |
| [0034](0034-table-editor-lists-follow-the-server.md) | Table editor: data types and storage engines follow current servers | Accepted |
| [0035](0035-table-editor-controls-for-newer-server-features.md) | Table editor: controls for newer server features, after parity | Proposed (layout not designed) |
| [0036](0036-pascal-table-model-with-server-dialects.md) | Table editor: a Pascal table model with server dialects | Proposed (after parity) |
| [0037](0037-updates-per-platform-appimage-on-linux.md) | Updates with Velopack: AppImage on Linux, Velopack's standard packages on Windows and macOS | Accepted (principle); Linux and Windows implemented and verified, macOS open |
| [0038](0038-program-file-named-querymole.md) | The program file is named `querymole` | Accepted |
| [0039](0039-macos-deferred-until-the-qt-decision.md) | macOS is deferred until the widgetset decision of the Qt move | Superseded by ADR-0059 |
| [0040](0040-releases-built-by-github-actions.md) | Releases are built and published by GitHub Actions | Accepted |
| [0041](0041-version-include-generated-at-build-time.md) | The version include is generated at build time, not committed | Accepted |
| [0042](0042-tls-preferred-without-a-second-attempt.md) | TLS "preferred" in one attempt, without certificate verification | Accepted |
| [0043](0043-dead-connections-do-not-block-the-window.md) | Dead connections do not block the window | Accepted (Windows backend build not checked) |
| [0044](0044-qt6-on-linux-before-the-first-release.md) | Qt6 on Linux before the first release | Accepted; switched with 0.1.0-alpha.6, GTK2 removed after alpha.9 |
| [0045](0045-qt6-fusion-style-and-standard-palette.md) | Qt6 build draws with the Fusion style and its standard palette | Accepted |
| [0046](0046-test-workflow-on-every-push.md) | Every push is built and tested by GitHub Actions | Accepted |
| [0047](0047-parity-reached-features-after-parity.md) | Functional parity is reached; new features follow, each with its own decision | Accepted |
| [0048](0048-ssh-tunnel-with-libssh.md) | SSH tunnel for connections, built on libssh | Accepted (implemented; Windows checks by hand open) |
| [0049](0049-json-and-json-lines-export.md) | JSON and JSON Lines export of result sets | Accepted (implemented) |
| [0050](0050-csv-export-options-and-tsv.md) | CSV export options and a TSV export format | Accepted (implemented) |
| [0051](0051-connection-manager-test-button-and-groups.md) | Connection manager: a test button and groups of connections | Accepted (implemented) |
| [0052](0052-connect-animation-start-without-connection-automatic-update-check.md) | Connect animation, starting without a connection, automatic update check | Accepted (implemented) |
| [0053](0053-groups-in-the-connect-dialog-and-stored-ssh-password.md) | Groups in the connect dialog's list, and the stored SSH password | Accepted (implemented) |
| [0054](0054-server-profiles-and-capabilities-manticore-first.md) | Server profiles and capabilities for MySQL-protocol servers, Manticore first | Proposed; detection rules and capability table amended by ADR-0058 |
| [0055](0055-version-numbers-from-1-0-0.md) | Version numbers from 1.0.0 on | Accepted; one exception to the feature freeze in ADR-0063; macOS included by ADR-0066 |
| [0056](0056-connection-character-set-utf8mb4.md) | The connection uses utf8mb4 | Accepted |
| [0057](0057-memory-guard-for-large-result-sets.md) | A memory guard for large result sets | Proposed (1.1.0) |
| [0058](0058-server-knowledge-from-libdbspec.md) | Server knowledge from libdbspec: profiles, capabilities, splitting, catalog queries and DDL | Proposed (after 1.0.0) |
| [0059](0059-macos-preview-with-qt6.md) | macOS preview with Qt6, next to 1.0.0 | Accepted; "a preview" amended by ADR-0066 |
| [0060](0060-windows-build-on-msys2-ucrt64-with-own-pcre.md) | Windows builds on MSYS2 UCRT64, with PCRE 8.45 built by the project | Accepted |
| [0061](0061-qt6-on-windows-one-widgetset-everywhere.md) | Qt6 on Windows too: one widgetset, one font, one look | Accepted (branch; checks by hand open) |
| [0062](0062-drag-the-query-editor-higher.md) | Drag the query editor higher | Accepted |
| [0063](0063-qt6-and-the-editor-handle-before-1-0-0.md) | Qt6 on Windows and the editor handle still go into 1.0.0 | Accepted; the look of the dialogs changed by ADR-0064 |
| [0064](0064-flatter-dialogs-under-qt6.md) | Flatter dialogs under Qt6 | Accepted |
| [0066](0066-macos-supported-from-1-0-0.md) | macOS is a supported platform from 1.0.0: ADR-0059 amended | Accepted (check on a Mac open) |

## Numbering

`NNNN-kebab-title.md`, zero-padded, monotonically increasing. Do not reuse
numbers. Status values: `Proposed`, `Accepted`, `Deprecated`, `Superseded by
ADR-XXXX`; compound values such as `Accepted (principle); implementation
deferred` are used where plain `Accepted` would overstate how built a decision
is.
