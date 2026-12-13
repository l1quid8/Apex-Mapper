#!/usr/bin/env python3
"""Minimal arm64 Mach-O reader: sections, crypt coverage, entropy map, objc graph."""
import struct, sys, json, math, collections

PATH = sys.argv[1]
data = open(PATH, 'rb').read()
print(f"file: {PATH}  bytes={len(data)}")

MAGIC = struct.unpack_from('<I', data, 0)[0]
assert MAGIC == 0xfeedfacf, hex(MAGIC)
cputype, cpusub, filetype, ncmds, sizeofcmds, flags, res = struct.unpack_from('<IIIIIII', data, 4)
print(f"cputype={cputype:#x} cpusub={cpusub:#x} filetype={filetype} ncmds={ncmds} flags={flags:#x}")

LC_SEGMENT_64 = 0x19
LC_ENCRYPTION_INFO_64 = 0x2C
LC_FUNCTION_STARTS = 0x26
LC_DYLD_CHAINED_FIXUPS = 0x80000034
LC_DYLD_INFO_ONLY = 0x80000022
LC_CODE_SIGNATURE = 0x1D
LC_UUID = 0x1B

sections = []
segments = []
crypt = None
func_starts = None
chained_fixups = None
dyld_info = None
off = 32
for i in range(ncmds):
    cmd, cmdsize = struct.unpack_from('<II', data, off)
    if cmd == LC_SEGMENT_64:
        (segname, vmaddr, vmsize, fileoff, filesize, maxprot, initprot,
         nsects, sflags) = struct.unpack_from('<16sQQQQiiII', data, off + 8)
        name = segname.rstrip(b'\0').decode()
        segments.append(dict(name=name, vmaddr=vmaddr, vmsize=vmsize, fileoff=fileoff,
                             filesize=filesize, initprot=initprot, nsects=nsects))
        so = off + 72
        for s in range(nsects):
            (sectname, segn, addr, size, offset, align, reloff, nreloc,
             sflags2, r1, r2, r3) = struct.unpack_from('<16s16sQQIIIIIIII', data, so)
            sections.append(dict(seg=segn.rstrip(b'\0').decode(),
                                 name=sectname.rstrip(b'\0').decode(),
                                 addr=addr, size=size, offset=offset,
                                 align=align, flags=sflags2, reserved1=r1))
            so += 80
    elif cmd == LC_ENCRYPTION_INFO_64:
        cryptoff, cryptsize, cryptid, pad = struct.unpack_from('<IIII', data, off + 8)
        crypt = dict(cryptoff=cryptoff, cryptsize=cryptsize, cryptid=cryptid)
    elif cmd == LC_FUNCTION_STARTS:
        d_off, d_size = struct.unpack_from('<II', data, off + 8)
        func_starts = (d_off, d_size)
    elif cmd == LC_DYLD_CHAINED_FIXUPS:
        d_off, d_size = struct.unpack_from('<II', data, off + 8)
        chained_fixups = (d_off, d_size)
    elif cmd == LC_DYLD_INFO_ONLY:
        vals = struct.unpack_from('<10I', data, off + 8)
        dyld_info = dict(zip(['rebase_off','rebase_size','bind_off','bind_size',
                              'weak_bind_off','weak_bind_size','lazy_bind_off',
                              'lazy_bind_size','export_off','export_size'], vals))
    off += cmdsize

print(f"\nencryption: {crypt}")
cstart = crypt['cryptoff']; cend = crypt['cryptoff'] + crypt['cryptsize']
print(f"crypt range [{cstart}, {cend}) = {crypt['cryptsize']} bytes")

def in_crypt(o, size):
    if size == 0: return False
    return o >= cstart and (o + size) <= cend

print(f"\n{'segment':<14}{'section':<20}{'addr':>12}{'filesize':>12}{'fileoff':>12}  crypt")
total_enc = 0
for s in sections:
    if s['size'] == 0: continue
    cov = 'FULL' if in_crypt(s['offset'], s['size']) else ('none' if not (cstart <= s['offset'] < cend or cstart <= s['offset']+s['size']-1 < cend) else 'PARTIAL')
    if cov != 'none': total_enc += s['size']
    print(f"{s['seg']:<14}{s['name']:<20}{s['addr']:>12x}{s['size']:>12}{s['offset']:>12}  {cov}")
print(f"\ntotal bytes in fully/partially encrypted sections: {total_enc}")

# ---- entropy map of the crypt range ----
print("\n--- entropy map, 16 KiB blocks over crypt range ---")
BLK = 16384
nblk = (crypt['cryptsize'] + BLK - 1)//BLK
lowent = []
ents = []
for i in range(nblk):
    start = cstart + i*BLK
    chunk = data[start:start+BLK]
    if not chunk: break
    cnt = collections.Counter(chunk)
    ent = -sum((c/len(chunk))*math.log2(c/len(chunk)) for c in cnt.values())
    ents.append(ent)
    if ent < 6.0:
        lowent.append((i, start, len(chunk), round(ent, 3), chunk[:32]))
print(f"blocks={len(ents)} min={min(ents):.3f} max={max(ents):.3f} mean={sum(ents)/len(ents):.3f}")
print(f"blocks with entropy < 6.0: {len(lowent)}")
for b in lowent[:25]:
    print(f"  blk {b[0]} @{b[1]:#x} len={b[2]} H={b[3]} {b[4].hex()}")

# how many blocks are all-zero or highly repetitive
zero_blocks = sum(1 for i in range(nblk) if set(data[cstart+i*BLK:cstart+(i+1)*BLK]) == {0})
print(f"all-zero blocks: {zero_blocks}")

# ---- plaintext scan: any ASCII-run of len>=8 at all inside crypt range? ----
print("\n--- ASCII runs >= 12 chars inside crypt range ---")
runs = 0
samples = []
i = 0
seg = data[cstart:cend]
cur = []
curstart = 0
for i, b in enumerate(seg):
    if 32 <= b < 127:
        if not cur: curstart = i
        cur.append(b)
    else:
        if len(cur) >= 12:
            runs += 1
            if len(samples) < 20: samples.append((curstart, bytes(cur).decode('ascii','replace')))
        cur = []
if len(cur) >= 12:
    runs += 1
    samples.append((curstart, bytes(cur).decode('ascii','replace')))
print(f"runs>=12: {runs}")
for s in samples: print(f"  @{cstart+s[0]:#x} {s[1]!r}")

# ---- LC_FUNCTION_STARTS ----
if func_starts:
    foff, fsize = func_starts
    blob = data[foff:foff+fsize]
    addrs = []
    val = 0; shift = 0; i = 0
    for b in blob:
        val |= (b & 0x7f) << shift
        if b & 0x80:
            shift += 7
        else:
            if val == 0:
                break
            addrs.append(val)
            val = 0; shift = 0
    print(f"\n--- LC_FUNCTION_STARTS: {len(addrs)} functions, blob={fsize} bytes ---")
    # sizes
    sizes = [addrs[i+1]-addrs[i] for i in range(len(addrs)-1)]
    sizes.sort()
    if sizes:
        print(f"  first={addrs[0]:#x} last={addrs[-1]:#x}")
        print(f"  size px50={sizes[len(sizes)//2]} px90={sizes[int(len(sizes)*0.9)]} max={sizes[-1]} sum={sum(sizes)}")
