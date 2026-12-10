#!/usr/bin/env python3
"""Translate the observed backwards SABB bit decoder; no Amiga execution."""
from pathlib import Path
import struct

def unpack(code):
    p=0xe8
    packed,size,checksum=struct.unpack_from('>III',code,p)
    p+=12+packed
    if p>len(code): raise ValueError('packed size outside hunk')
    out=bytearray(size); pos=size
    def word():
        nonlocal p,checksum
        p-=4
        if p<0xf4: raise ValueError('input exhausted')
        v=struct.unpack_from('>I',code,p)[0]; checksum ^= v; return v
    buffer=word()
    def bit():
        nonlocal buffer
        carry=buffer&1; buffer>>=1
        if not buffer:
            v=word(); carry=v&1; buffer=(v>>1)|0x80000000
        return carry
    def bits(n):
        v=0
        for _ in range(n): v=(v<<1)|bit()
        return v
    def literal(n):
        nonlocal pos
        for _ in range(n):
            pos-=1
            if pos<0: raise ValueError('output underflow')
            out[pos]=bits(8)
    while pos>0:
        if not bit():
            if not bit(): literal(bits(3)+1); continue
            n=2; distance=bits(8)
        else:
            t=bits(2)
            if t==3: literal(bits(8)+9); continue
            if t<2: n=t+3; distance=bits(9+t)
            else: n=bits(8)+1; distance=bits(12)
        for _ in range(n):
            pos-=1
            if pos<0 or pos+distance>=size: raise ValueError(f'bad copy at {pos}, distance {distance}, len {n}')
            out[pos]=out[pos+distance]
    if checksum: raise ValueError(f'checksum mismatch {checksum:08x}')
    return out

def main():
    import argparse
    parser = argparse.ArgumentParser(description="Unpack the original Arvika HUNK")
    parser.add_argument("input", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    original = args.input.read_bytes()
    head = struct.unpack_from('>9I', original)
    if head[:5] != (1011, 0, 2, 0, 1) or head[7] != 1001 or head[5] != head[8]:
        raise ValueError('Unexpected Arvika HUNK header')
    end = 36 + head[8] * 4
    if end > len(original):
        raise ValueError('Truncated code hunk')
    image = unpack(original[36:end])
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(image)
    print(f'Unpacked {len(image)} bytes: {args.output} (checksum OK)')

if __name__ == '__main__':
    main()
