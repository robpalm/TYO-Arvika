#!/usr/bin/env python3
"""Recreate the reviewed v0.3 source layout from a byte-identical IRA listing."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

BASE = 0x40000

def digest(data):
    return hashlib.sha256(data).hexdigest()

def generate(image, recipe, destination):
    if digest(image) != recipe['sha256']:
        raise ValueError('Input does not match the reviewed 1988 image; recipe is version-specific.')
    for name, source in recipe['source'].items():
        path = destination / 'src' / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(source, encoding='utf-8')
    for name, (start, end) in recipe['assets'].items():
        path = destination / 'assets' / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(image[start-BASE:end-BASE])

def assemble(vasm, source, output, cwd):
    subprocess.run([vasm, '-m68000', '-Fbin', '-no-opt', '-o', str(output), str(source)], cwd=cwd, check=True)
    return output.read_bytes()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('listing', type=Path)
    parser.add_argument('destination', type=Path, help='Root for generated src/ and assets/')
    parser.add_argument('--vasm', default=os.environ.get('VASM', 'vasmm68k_mot'))
    parser.add_argument('--recipe', type=Path, default=Path(__file__).with_name('restore-layout.json'))
    args = parser.parse_args()
    listing, dest = args.listing.resolve(), args.destination.resolve()
    recipe = json.loads(args.recipe.read_text(encoding='utf-8'))
    for name in ('src', 'assets'):
        if (dest / name).exists() or (dest / name).is_symlink():
            parser.error(f'{dest / name} already exists; choose an empty destination to protect edits.')
    vasm = shutil.which(os.path.expanduser(args.vasm))
    if not vasm:
        parser.error('vasmm68k_mot not found; supply --vasm /path/to/vasmm68k_mot or set VASM.')
    with tempfile.TemporaryDirectory(prefix='arvika-restore-') as tmp:
        work = Path(tmp)
        image = assemble(vasm, listing, work / 'original.bin', listing.parent)
        generate(image, recipe, work)
        rebuilt = assemble(vasm, work / 'src/main.s', work / 'restored.bin', work)
        if rebuilt != image:
            raise SystemExit('Restored source does not assemble byte-identically; nothing copied.')
        dest.mkdir(parents=True, exist_ok=True)
        for name in ('src', 'assets'):
            shutil.copytree(work / name, dest / name)
    print(f'OK: {len(image)} bytes, byte-identical. SHA256: {digest(image)}')
    print(f'Generated {dest / "src"} and {dest / "assets"}')

if __name__ == '__main__':
    main()
