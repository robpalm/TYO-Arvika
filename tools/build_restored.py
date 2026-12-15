#!/usr/bin/env python3
"""Build and verify the reconstructed fixed-address v0.3 reference, not src/."""
import argparse
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
REFERENCE = ROOT / "analysis/TYO-Arvika-1988.bin"
ORIGINAL = ROOT / "original/TYO-Arvika-1988"
WORK = ROOT / "build/restored-original"
SHA256 = "977a0a0c1a71da014065722f8329110695e1889171f6912aab6464f3f436513d"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--vasm", default=os.environ.get("VASM", "vasmm68k_mot"))
    parser.add_argument("--pack", action="store_true", help="Also repack the verified reference using SABB")
    args = parser.parse_args()
    vasm = shutil.which(os.path.expanduser(args.vasm))
    if not vasm:
        parser.error("vasmm68k_mot not found; set VASM or use --vasm")
    if not (WORK / "src/main.s").is_file():
        parser.error("Run tools/restore-source.command first (or see tools/README.md).")
    reference = REFERENCE.read_bytes()
    if hashlib.sha256(reference).hexdigest() != SHA256:
        raise SystemExit("Reference image does not match the verified 1988 image.")
    # Use the generated reference directory as cwd: its includes and incbins
    # must resolve to the historical source/assets, never the modern project.
    with tempfile.TemporaryDirectory(prefix="reference-", dir=WORK) as tmp:
        output = Path(tmp) / "reference.bin"
        subprocess.run([vasm, "-m68000", "-Fbin", "-no-opt", "-o", str(output), "src/main.s"],
                       cwd=WORK, check=True)
        built = output.read_bytes()
        if built != reference:
            if len(built) != len(reference):
                raise SystemExit(f"Reference size mismatch: {len(built)} != {len(reference)}")
            offset = next(i for i, (a, b) in enumerate(zip(built, reference)) if a != b)
            raise SystemExit(f"Reference differs at ${0x40000 + offset:05X}")
        raw = WORK / "reference.bin"
        output.replace(raw)
    print(f"OK: {len(built)} bytes, byte-identical to unpacked original.")
    print(f"SHA-256: {hashlib.sha256(built).hexdigest()}")
    if args.pack:
        subprocess.run([sys.executable, str(ROOT / "tools/repack.py"), str(ORIGINAL),
                        str(raw), str(WORK / "TYO-Arvika-1988-repacked")], check=True)


if __name__ == "__main__":
    main()
