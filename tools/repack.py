"""Encode a fixed-address image using the original SABB backwards bitstream.
The Python decoder verifies every generated stream. Emulator testing is separate.
"""
from collections import defaultdict, deque
import struct
from unpack import unpack

def pack(image):
    data = bytes(image[::-1]); size=len(data)
    bits=[]; positions=defaultdict(deque); literal=[]
    def emit(v,n): bits.extend((v>>i)&1 for i in range(n-1,-1,-1))
    def flush():
        while literal:
            n=min(264,len(literal))
            if n<=8: emit(0,2); emit(n-1,3)
            else: emit(7,3); emit(n-9,8)
            for v in literal[:n]: emit(v,8)
            del literal[:n]
    def add(i):
        if i+2<=size:
            q=positions[data[i:i+2]]; q.append(i)
            while q and i-q[0]>4095: q.popleft()
    i=0
    while i<size:
        best=0; dist=0; cost=1000
        for j in reversed(positions.get(data[i:i+2],())):
            d=i-j
            if d>4095: break
            if d<=0: continue
            n=0; limit=min(256,size-i)
            while n<limit and data[i+n]==data[j+n]: n+=1
            # Select encodable match with highest approximate bit saving.
            for k,c in ((min(n,2),10) if d<=255 else (0,0), (min(n,3),12) if d<=511 else (0,0), (min(n,4),13) if d<=1023 else (0,0), (n,23)):
                if k<2 or (c==12 and k!=3) or (c==13 and k!=4) or (c==23 and k<4): continue
                if k*8-c>best*8-cost and k*8>c: best,dist,cost=k,d,c
            if best==256: break
        if best:
            flush()
            if cost==10: emit(1,2); emit(dist,8)
            elif cost==12: emit(4,3); emit(dist,9)
            elif cost==13: emit(5,3); emit(dist,10)
            else: emit(6,3); emit(best-1,8); emit(dist,12)
            for k in range(i,i+best): add(k)
            i+=best
        else:
            literal.append(data[i]); add(i); i+=1
            if len(literal)==264: flush()
    flush()
    # First word has an explicit sentinel. Subsequent words have 32 payload bits.
    first=len(bits)%32; words=[sum(v<<j for j,v in enumerate(bits[:first])) | (1<<first)]
    for i in range(first,len(bits),32): words.append(sum(v<<j for j,v in enumerate(bits[i:i+32])))
    checksum=0
    for w in words: checksum^=w
    payload=b''.join(struct.pack('>I',w) for w in reversed(words))
    return struct.pack('>III',len(payload),size,checksum)+payload

def executable(original,image):
    # Original has one code hunk and one 4-byte BSS hunk. Preserve the tail.
    head=list(struct.unpack_from('>9I',original)); old_size=head[8]*4
    assert head==[1011,0,2,0,1,18252,1,1001,18252]
    code=original[36:36+0xe8]+pack(image)
    assert unpack(code)==image
    assert len(code)%4==0
    head[5]=head[8]=len(code)//4
    return struct.pack('>9I',*head)+code+original[36+old_size:]

if __name__ == '__main__':
    import argparse
    from pathlib import Path
    parser = argparse.ArgumentParser(description="Pack an Arvika HUNK using SABB")
    parser.add_argument("original", type=Path)
    parser.add_argument("input", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    original = args.original.read_bytes()
    image = args.input.read_bytes()
    reference = unpack(original[36:36+struct.unpack_from('>I', original, 32)[0]*4])
    if len(image) != len(reference):
        parser.error('Image size changed; fixed-address layout must be retained')
    result = executable(original, image)
    if len(result) > len(original):
        parser.error('Packed executable exceeds original size; review memory-overlap risk')
    args.output.parent.mkdir(parents=True, exist_ok=True)
    temp = args.output.with_name(args.output.name + '.tmp')
    temp.write_bytes(result)
    temp.replace(args.output)
    print(f'Input:  {args.input} ({len(image)} bytes)')
    print(f'Output: {args.output} ({len(result)} bytes)')
    print('OK: Packed executable verified by decoder')
