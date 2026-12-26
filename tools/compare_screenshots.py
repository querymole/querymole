#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Compares the screenshots of tools/screenshots.py between platforms (ADR-0061). Needs Pillow.

    compare_screenshots.py <folder with windows/, linux/, macos/> <output folder>

For every window it writes the platforms side by side (and the differences to Windows in red) and a table: the size of
each picture and the share of pixels that differ clearly from Windows. In GitHub Actions the table also becomes the
job summary and a notice.
"""
import os
import pathlib
import sys

from PIL import Image, ImageChops, ImageDraw

PLATFORMS = ('windows', 'linux', 'macos')
THRESHOLD = 48          # a channel further apart than this counts; smaller steps are anti-aliasing


def difference(a, b):
    """The mask of clearly different pixels in the common area, and their share."""
    w, h = min(a.width, b.width), min(a.height, b.height)
    r, g, bl = ImageChops.difference(a.crop((0, 0, w, h)), b.crop((0, 0, w, h))).split()
    mask = ImageChops.lighter(ImageChops.lighter(r, g), bl).point(lambda v: 255 if v > THRESHOLD else 0)
    return mask, mask.histogram()[255] / (w * h)


def main():
    root, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
    names = sorted({p.relative_to(root / pf).as_posix() for pf in PLATFORMS for p in (root / pf).rglob('*.png')})
    rows = []
    for name in names:
        images = {pf: Image.open(root / pf / name).convert('RGB') for pf in PLATFORMS if (root / pf / name).exists()}
        base = images.get('windows')
        cells, panels = [], []
        for pf in PLATFORMS:
            image = images.get(pf)
            if image is None:
                cells.append('missing')
                continue
            panels.append((pf, image))
            cell = f'{image.width}x{image.height}'
            if base is not None and pf != 'windows':
                mask, share = difference(base, image)
                cell += f' {share:.1%}'
                marked = image.crop((0, 0, *mask.size)).convert('L').convert('RGB')
                marked.paste((230, 0, 0), mask=mask)
                panels.append((f'{pf}: differences to windows', marked))
            cells.append(cell)
        rows.append((name, cells))

        sheet = Image.new('RGB', (sum(i.width + 10 for _, i in panels), max(i.height for _, i in panels) + 20), 'magenta')
        draw, x = ImageDraw.Draw(sheet), 0
        for label, image in panels:
            draw.text((x + 4, 4), label, fill='white')
            sheet.paste(image, (x, 20))
            x += image.width + 10
        target = out / name
        target.parent.mkdir(parents=True, exist_ok=True)
        sheet.save(target)

    table = ['| window | ' + ' | '.join(PLATFORMS) + ' |', '|' + '---|' * (len(PLATFORMS) + 1)]
    table += [f'| {name} | ' + ' | '.join(cells) + ' |' for name, cells in rows]
    print('\n'.join(table))
    out.mkdir(parents=True, exist_ok=True)
    (out / 'summary.md').write_text('\n'.join(table) + '\n', encoding='utf-8')
    if os.environ.get('GITHUB_STEP_SUMMARY'):
        with open(os.environ['GITHUB_STEP_SUMMARY'], 'a', encoding='utf-8') as f:
            f.write('\n'.join(table) + '\n')
        lines = [f'{n} | ' + ' | '.join(c) for n, c in rows]
        print('::notice title=screenshots::' + '%0A'.join(line.replace('%', '%25') for line in lines))


if __name__ == '__main__':
    main()
