#!/usr/bin/env python3
"""Draws app_icon.svg into every icon file of the app.

Needs rsvg-convert (brew install librsvg). Run from the project folder:
python3 tool/app_icon/generate.py
"""
import struct
import subprocess
import zlib
from pathlib import Path

SVG = Path(__file__).with_name('app_icon.svg').read_text()
MACOS = Path('macos/Runner/Assets.xcassets/AppIcon.appiconset')

# macOS icons have a margin. Elsewhere the square fills the picture.
CROPPED = SVG.replace('viewBox="0 0 1024 1024"', 'viewBox="100 100 824 824"')


def png(svg, size):
    return subprocess.run(
        ['rsvg-convert', '-w', str(size), '-h', str(size)],
        input=svg.encode(), stdout=subprocess.PIPE, check=True).stdout


def rgba_rows(data):
    """The pixel rows of an 8-bit RGBA PNG."""
    position, compressed = 8, b''
    while position < len(data):
        length, kind = struct.unpack('>I4s', data[position:position + 8])
        body = data[position + 8:position + 8 + length]
        if kind == b'IHDR':
            width, height, depth, color = struct.unpack('>IIBB', body[:10])
            assert (depth, color) == (8, 6), 'expected 8-bit RGBA'
        elif kind == b'IDAT':
            compressed += body
        position += length + 12

    raw, stride = zlib.decompress(compressed), width * 4
    rows, above = [], bytearray(stride)
    for y in range(height):
        start = y * (stride + 1)
        kind, row = raw[start], bytearray(raw[start + 1:start + 1 + stride])
        for x in range(stride):
            left = row[x - 4] if x >= 4 else 0
            up = above[x]
            corner = above[x - 4] if x >= 4 else 0
            if kind == 4:
                guess = left + up - corner
                add = min((left, up, corner), key=lambda v: abs(guess - v))
            else:
                add = (0, left, up, (left + up) // 2)[kind]
            row[x] = (row[x] + add) & 255
        rows.append(row)
        above = row
    return rows


def bitmap(size):
    """An icon as the bitmap that older Windows tools need."""
    pixels = b''.join(
        bytes(row[x + i] for x in range(0, len(row), 4) for i in (2, 1, 0, 3))
        for row in reversed(rgba_rows(png(CROPPED, size))))
    mask = bytes((size + 31) // 32 * 4 * size)
    header = struct.pack('<IiiHHIIiiII', 40, size, size * 2, 1, 32, 0,
                         len(pixels), 0, 0, 0, 0)
    return header + pixels + mask


def ico(sizes):
    images = [png(CROPPED, s) if s == 256 else bitmap(s) for s in sizes]
    offset, entries = 6 + 16 * len(sizes), b''
    for size, image in zip(sizes, images):
        entries += struct.pack('<BBBBHHII', size % 256, size % 256, 0, 0, 1,
                               32, len(image), offset)
        offset += len(image)
    return struct.pack('<HHH', 0, 1, len(sizes)) + entries + b''.join(images)


for size in (16, 32, 64, 128, 256, 512, 1024):
    (MACOS / f'appIcon_{size}.png').write_bytes(png(SVG, size))
Path('windows/runner/resources/app_icon.ico').write_bytes(
    ico((16, 24, 32, 48, 64, 128, 256)))
Path('assets/branding.png').write_bytes(png(CROPPED, 512))
