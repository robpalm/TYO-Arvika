
#!/usr/bin/env python3

from pathlib import Path
import struct
import zlib

ROOT = Path(__file__).resolve().parent.parent
IMAGE = ROOT / "analysis/TYO-Arvika-1988.bin"
OUTPUT = ROOT / "assets/preview"
BASE = 0x40000

WIDTH = 320
HEIGHT = 41
PLANE_SIZE = WIDTH * HEIGHT // 8


def save_png(path, width, height, pixels):
    def chunk(kind, data):
        return (
            struct.pack(">I", len(data))
            + kind
            + data
            + struct.pack(">I", zlib.crc32(kind + data))
        )

    raw = b"".join(
        b"\x00" + bytes(pixels[y * width:(y + 1) * width])
        for y in range(height)
    )

    png = b"\x89PNG\r\n\x1a\n"

    png += chunk(b"IHDR", struct.pack(
        ">IIBBBBB", width, height, 8, 0, 0, 0, 0
    ))

    png += chunk(b"IDAT", zlib.compress(raw))
    png += chunk(b"IEND", b"")

    path.write_bytes(png)
    print(f"Exported: {path.name} ({len(png)} bytes)")
def export_logo(image):
    planes = []

    for address in (0x60000, 0x60668, 0x60CD0):
        offset = address - BASE
        data = image[offset:offset + PLANE_SIZE]

        if len(data) != PLANE_SIZE:
            raise ValueError("Incomplete logo bitplane")

        pixels = [
            (value >> bit) & 1
            for value in data
            for bit in range(7, -1, -1)
        ]

        planes.append(pixels)

    for i, plane in enumerate(planes):
        save_png(
            OUTPUT / f"logo-plane-{i}.png",
            WIDTH, HEIGHT,
            [pixel * 255 for pixel in plane]
        )

    palette = [0, 34, 68, 102, 136, 170, 204, 238]

    pixels = [
        palette[a | (b << 1) | (c << 2)]
        for a, b, c in zip(*planes)
    ]

    save_png(
        OUTPUT / "logo.png",
        WIDTH, HEIGHT, pixels
    )


def export_font(image):
    width = 320
    height = 228
    plane_size = width * height // 8
    offset = 0x64000 - BASE

    planes = []

    for i in range(3):
        start = offset + i * plane_size
        data = image[start:start + plane_size]

        assert len(data) == plane_size

        pixels = [
            (value >> bit) & 1
            for value in data
            for bit in range(7, -1, -1)
        ]

        planes.append(pixels)

        save_png(
            OUTPUT / f"font-plane-{i}.png",
            width, height,
            [pixel * 255 for pixel in pixels]
        )

    palette = [0, 34, 68, 102, 136, 170, 204, 238]

    pixels = [
        palette[a | (b << 1) | (c << 2)]
        for a, b, c in zip(*planes)
    ]

    save_png(
        OUTPUT / "font.png",
        width, height, pixels
    )


def main():
    print(f"Reading: {IMAGE}")

    image = IMAGE.read_bytes()
    print(f"Loaded: {len(image)} bytes")

    OUTPUT.mkdir(parents=True, exist_ok=True)
    print(f"Output directory: {OUTPUT}")

    export_logo(image)
    export_font(image)
    print("Export complete")
if __name__ == "__main__":
    main()
