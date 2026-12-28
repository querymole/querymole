<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# macOS: manual test checklist

The check ADR-0066 asks for before 1.0.0: what no automated check covers on macOS. Work through it on a Mac with Apple
Silicon and macOS 15 or newer, with the packaged program (the `.dmg`), not with a build from the checkout.

Mark each row `ok`, `bug` (what happened) or `n/a`. A failure counts as a port bug if the same step works in the Linux
or Windows version. Each `bug` becomes a line in `docs/macos-setup.md` ("Found in the manual test") and is fixed or accepted as
a known problem of 1.0.0 by the owner.

| Tested | |
|---|---|
| Version / commit | |
| Mac, macOS version | |
| Displays (Retina, ordinary) | |
| Date | |

## Setup

**The package.** Either a manual run of the release workflow for the branch (GitHub, Actions, "release", "Run
workflow"; the artifact `macos` holds the `.dmg`, nothing is published), or on the Mac:

```bash
tools/macos-setup.sh
tools/package-macos.sh
```

Rows 1 to 3 need the `.dmg` as a browser downloaded it: a file built on the Mac itself has no quarantine flag.

**Test servers** with throw-away data, on any machine with podman or docker that the Mac reaches (MySQL 8.4 offers TLS,
MariaDB 10.11 does not in its default setup):

```bash
podman run -d --name qbr-manual-mysql -p 34300:3306 -e MYSQL_ROOT_PASSWORD=qbr-test docker.io/library/mysql:8.4
podman run -d --name qbr-manual-mariadb -p 34301:3306 -e MARIADB_ROOT_PASSWORD=qbr-test docker.io/library/mariadb:10.11
```

A schema to work with, run as a script in the program (row 21):

```sql
CREATE DATABASE qbr_manual;
USE qbr_manual;
CREATE TABLE kunde (id INT PRIMARY KEY AUTO_INCREMENT, name VARCHAR(50), notiz TEXT, bild LONGBLOB);
INSERT INTO kunde (name, notiz) VALUES ('Müller', NULL), ('漢字 😀', 'zwei'), ('Smith', '');
CREATE VIEW v_kunde AS SELECT id, name FROM kunde;
DELIMITER //
CREATE PROCEDURE p_count() BEGIN SELECT COUNT(*) FROM kunde; END //
DELIMITER ;
```

**SSH:** an account on a machine with an SSH server from which the test server is reachable (for example the machine
that runs the containers), with password login, a key file and a key in the agent (`ssh-add`).

## Checklist

### Package and first start

| # | Step | Expected | Result |
|---|---|---|---|
| 1 | Open the downloaded `.dmg`, drag `QueryMole.app` to Applications | window with the app and the link to Applications | |
| 2 | Start it before removing the quarantine flag | macOS refuses; note the wording of the message | |
| 3 | `xattr -dr com.apple.quarantine /Applications/QueryMole.app`, start again | the connect dialog appears, icon in the Dock | |
| 4 | Help > About; Help > Check for Updates | version is right; the update entry is disabled | |
| 5 | Quit and look into `~/Library/Application Support/QueryMole/` | the settings are there | |

### Connect dialog and connections

| # | Step | Expected | Result |
|---|---|---|---|
| 6 | Tab through all fields; Details >>; Enter in the password field | focus order as on Windows; nothing cut off; Enter connects | |
| 7 | Connect to MySQL 8.4, then `SHOW STATUS LIKE 'Ssl_cipher'` | connected; a cipher is named (TLS) | |
| 8 | Connect to MariaDB 10.11, same statement | connected; the value is empty (no TLS) | |
| 9 | Wrong password; unreachable host, then Cancel | server error shown; the dialog stays usable | |
| 10 | Store a connection with password in a group, quit, start, pick it | fields and password are restored | |
| 11 | Options > storage type list | `Plaintext` and `Obscured` only (ADR-0021) | |
| 12 | Connection manager: Test button, context menu, drag into a group | as on Linux | |

### SSH tunnel (ADR-0048)

| # | Step | Expected | Result |
|---|---|---|---|
| 13 | With a password | connects; an unknown host key is asked for once | |
| 14 | With a key file, without and with passphrase | connects; the passphrase is asked for | |
| 15 | With the agent (no key file, no password) | connects | |

### Main window, menus and shortcuts

| # | Step | Expected | Result |
|---|---|---|---|
| 16 | Look at the main window, resize it, full screen | nothing cut off or overlapping | |
| 17 | Menus: all in the global menu bar? Open every menu | every entry there once, enabled or disabled as on Linux; About, Preferences and Quit not lost | |
| 18 | Copy, paste, cut, undo, select all with Cmd and with Ctrl, in the editor, a text field and the grid | note which of the two works; it has to be the same everywhere | |
| 19 | Execute with Cmd+Enter and Ctrl+Enter, Ctrl+Tab, Cmd+Q, Cmd+W | note what each does; Cmd+Q asks for unsaved changes | |
| 20 | Context menus with right click, two fingers and Ctrl+click | the same menu | |

### Queries, results, scripts

| # | Step | Expected | Result |
|---|---|---|---|
| 21 | Script tab: run the script above; then with breakpoint, step, stop | the schema appears in the tree after a refresh | |
| 22 | Double click a table in the tree, run | result grid fills; `Müller` and `漢字 😀` are shown | |
| 23 | `SELECT SLEEP(30)`, Stop | cancelled, the window stays responsive | |
| 24 | Scroll with trackpad and wheel; resize columns; copy cells to another program | behaves as on Linux; the text is identical | |
| 25 | Edit: change a cell, set NULL, add and delete a row, apply; the same, discard | changed in the database only on apply | |
| 26 | Field viewer: text; load an image into `bild` | content shown | |
| 27 | Export CSV, JSON, Excel; open and save a script | file dialog works, the files are UTF-8 | |
| 28 | Drag a table and a column from the tree into the editor; reorder tabs; drag the splitters | as on Linux | |
| 29 | Table editor: open `kunde`, add a column, apply | the statement is shown and works | |
| 30 | Bookmarks and history: add, restart, open | still there | |
| 31 | Type accents and umlauts with dead keys and by holding a key | the character arrives once | |

### Display and system

| # | Step | Expected | Result |
|---|---|---|---|
| 32 | Retina display | text and icons at the right size; note what is blurred | |
| 33 | Ordinary display; move the window between the two | sizes stay right | |
| 34 | Dark mode of macOS | the program stays light and readable | |
| 35 | Help panel and online links | the reference comes from the server; links open the browser | |
| 36 | Options: every page, change a font, apply, restart | the change is kept | |
| 37 | Close the lid or sleep for some minutes, then run a query | works or reconnects, no hang | |

## If the program ends or hangs

Look for `/Applications/QueryMole.app/Contents/MacOS/querymole.error.txt`. A trace of the program flow
(`querymole.trace.txt` in the same folder) is written when it is started from Terminal like this:

```bash
QBR_TRACE=1 /Applications/QueryMole.app/Contents/MacOS/querymole
```

## Automated tests on the Mac

Not part of the checklist, but quickly done on the same machine. It starts a MySQL server of its own in a temporary folder and
removes it afterwards:

```bash
brew install mysql@8.4
tests/ci-macos.sh
```

## Afterwards

- Remove the test containers: `podman rm -f qbr-manual-mysql qbr-manual-mariadb`.
- Commit this file with the results; change the status lines in `docs/macos-setup.md` and `ROADMAP.md`.
