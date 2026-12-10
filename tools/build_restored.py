#!/usr/bin/env python3
"""Assemble restored source, validate reference, and create an executable HUNK."""
from pathlib import Path
import argparse, hashlib, os, subprocess
from repack import executable
from unpack import unpack
root=Path(__file__).resolve().parents[1]; os.chdir(root)
parser=argparse.ArgumentParser(); parser.add_argument('--allow-changes',action='store_true',help='Allow deliberate edits after the baseline is verified'); args=parser.parse_args()
Path('build').mkdir(exist_ok=True)
raw=Path('build/Arvika-2026.bin'); output=Path('build/Arvika-2026'); temp=output.with_suffix('.tmp')
subprocess.run([os.environ.get('VASM','vasmm68k_mot'),'-m68000','-Fbin','-no-opt','-o',str(raw),'src/main.s'],check=True)
image=raw.read_bytes(); ref=Path('analysis/unpacked.bin').read_bytes()
if len(image)!=len(ref): raise SystemExit(f'Image size changed: {len(image)} vs {len(ref)}; fixed address layout must be retained')
if image!=ref:
    offset=next(i for i,(a,b) in enumerate(zip(image,ref)) if a!=b)
    if not args.allow_changes: raise SystemExit(f'First difference at ${0x40000+offset:05X}: built={image[offset]:02X}, original={ref[offset]:02X}. Reference build stopped.')
    print(f'Edited image: first difference at ${0x40000+offset:05X}')
else: print('Byte-identical assembled memory image:',hashlib.sha256(image).hexdigest())
original=Path('original/TYO-Arvika').read_bytes()
packed=executable(original,image)
if len(packed)>len(original): raise SystemExit('Packed executable exceeds original size; memory-overlap risk. Review before running.')
assert unpack(packed[36:])==image
print('Packed executable verified by independent decoder:',len(packed),'bytes')
temp.write_bytes(packed); temp.replace(output)
