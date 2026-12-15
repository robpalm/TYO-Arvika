#!/usr/bin/env python3
"""Recreate the five modern build assets from the verified original memory image."""
from pathlib import Path
import hashlib

ROOT = Path(__file__).resolve().parents[1]
IMAGE = ROOT / "analysis/TYO-Arvika-1988.bin"
BASE = 0x40000
SHA256 = "977a0a0c1a71da014065722f8329110695e1889171f6912aab6464f3f436513d"
# End addresses are exclusive. Keep the original text region (including
# the wrap marker and trailing data) unchanged in the modern build.
REGIONS = {
    "patterns.bin": (0x40C3C, 0x4285C),
    "music-samples.bin": (0x4285C, 0x4C8E8),
    "scrolltext-region.bin": (0x58000, 0x60000),
    "logo-planes.bin": (0x60000, 0x61338),
    "font-planes.bin": (0x64000, 0x6AAE0),
}


def main():
    image = IMAGE.read_bytes()
    if hashlib.sha256(image).hexdigest() != SHA256:
        raise SystemExit("Reference image does not match the verified 1988 image.")
    directory = ROOT / "assets"
    outputs = {directory / name: image[start - BASE:end - BASE]
               for name, (start, end) in REGIONS.items()}
    # Check every existing asset first; never overwrite deliberate edits.
    for path, data in outputs.items():
        if path.exists() and path.read_bytes() != data:
            raise SystemExit(f"Existing asset differs from the original: {path}")
    directory.mkdir(parents=True, exist_ok=True)
    for path, data in outputs.items():
        if path.exists():
            print(f"Verified {path.name}: {len(data)} bytes")
        else:
            with path.open("xb") as output:
                output.write(data)
            print(f"Created {path.name}: {len(data)} bytes")


if __name__ == "__main__":
    main()
