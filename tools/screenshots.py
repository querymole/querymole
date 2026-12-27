#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Screenshots of every window the developer modes reach without a server, in English and German.

    screenshots.py <querymole program> <output folder>

Writes <output folder>/<language>/<window>.png (ADR-0061); exits with 1 when a run failed or hung. On Linux start it
under xvfb-run. tools/compare_screenshots.py compares the folders of several platforms.
"""
import pathlib
import re
import subprocess
import sys
import tempfile

LANGUAGES = ('en', 'de')
DIALOGS = ('about', 'credits', 'textsearch', 'regex', 'optionpages:0,1,2,3')


def main():
    program = pathlib.Path(sys.argv[1]).resolve()
    out = pathlib.Path(sys.argv[2]).resolve()
    failed = []

    def run(data, *args):
        try:
            code = subprocess.run([str(program), '-datadir', str(data), *map(str, args)], timeout=90).returncode
        except subprocess.TimeoutExpired:
            code = 'timeout'
        if code != 0:
            failed.append(f'{args[0]} {args[-1]}: {code}')

    for language in LANGUAGES:
        shots = out / language
        shots.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as data:
            # the first run writes the options file, then the language is set in it
            run(data, '--shot-connect', shots / 'connect.png')
            options = next(pathlib.Path(data).rglob('mysqlx_common_options.xml'), None)
            if options is None:
                failed.append(f'{language}: no options file')
                continue
            text = options.read_text(encoding='utf-8')
            text, found = re.subn(r'(name="Language" value=")[^"]*"', rf'\g<1>{language}"', text)
            if not found:
                failed.append(f'{language}: no language option')
            options.write_text(text, encoding='utf-8')

            run(data, '--shot-connect', shots / 'connect.png')
            run(data, '--shot-options', shots / 'options')
            run(data, '--shot-ssh', shots / 'ssh.png')
            run(data, '--shot-update-question', shots / 'update.png')
            run(data, '--start-disconnected', '--shot-main', shots / 'main.png')
            for dialog in DIALOGS:
                name = dialog.split(':')[0]
                run(data, '--start-disconnected', '--shot-main', shots / f'main_{name}.png',
                    '--dialog', dialog, shots / f'{name}.png')
            for extra in shots.glob('main_*.png'):
                extra.unlink()

    print(f'{len(list(out.rglob("*.png")))} screenshots in {out}')
    for line in failed:
        print(f'::error title=screenshots::{line}')
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
