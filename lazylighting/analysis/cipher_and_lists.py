#!/usr/bin/env python3
"""Where do all the method lists live? Plus cipher-mode test and plaintext float-table hunt."""
import struct, sys, collections, math

PATH = '/tmp/ll-re/Payload/LazyLighting.app/LazyLighting'
data = open(PATH, 'rb').read()
ncmds = struct.unpack_from('<I', data, 16)[0]

sections = {}; segments = []; crypt = None
off = 32
for _ in range(ncmds):
    cmd, cmdsize = struct.unpack_from('<II', data, off)
    if cmd == 0x19:
        segname, vmaddr, vmsize, fileoff, filesize, mp, ip, nsects, sf = \
            struct.unpack_from('<16sQQQQiiII', data, off + 8)
        segments.append((segname.rstrip(b'\0').decode(), vmaddr, filesize, fileoff))
        so = off + 72
        for _s in range(nsects):
            sn, sgn, addr, size, soff, align, reloff, nreloc, fl, r1, r2, r3 = \
                struct.unpack_from('<16s16sQQIIIIIIII', data, so)
            sections[(sgn.rstrip(b'\0').decode(), sn.rstrip(b'\0').decode())] = dict(addr=addr, size=size, offset=soff)
            so += 80
    elif cmd == 0x2C:
        co, cs, cid, _p = struct.unpack_from('<IIII', data, off + 8); crypt = (co, cs, cid)
    off += cmdsize

IMAGE_BASE = 0x100000000
def va2off(va):
    for name, vmaddr, filesize, fileoff in segments:
        if fileoff is not None and vmaddr <= va < vmaddr + filesize and filesize:
            o = fileoff + (va - vmaddr)
            if 0 <= o < len(data): return o
    return None
def raw(va, n):
    o = va2off(va)
    return data[o:o+n] if o is not None and o + n <= len(data) else None
def dp(va):
    b = raw(va, 8)
    if not b: return None
    v = struct.unpack('<Q', b)[0]
    if v == 0: return None
    if v >> 63: return ('bind', v & 0xFFFFFF)
    t = v & 0xFFFFFFFFF; h = (v >> 36) & 0xFF; p = (h << 56) | t
    return p + IMAGE_BASE if p < IMAGE_BASE else p
def u32(va):
    b = raw(va, 4); return struct.unpack('<I', b)[0] if b else None

cstart, csize, cid = crypt
cend = cstart + csize
ML = sections[('__TEXT', '__objc_methlist')]
ML_LO, ML_HI = ML['addr'], ML['addr'] + ML['size']
print(f"__objc_methlist VA {ML_LO:#x}..{ML_HI:#x}  ({ML['size']} bytes, file {ML['offset']}) "
      f"-> inside crypt? {cstart <= ML['offset'] and ML['offset']+ML['size'] <= cend}")

# walk class list
sec = sections[('__DATA_CONST', '__objc_classlist')]
classes = []
for o in range(0, sec['size'], 8):
    p = dp(sec['addr'] + o)
    if isinstance(p, int): classes.append(p)

buckets = collections.Counter()
proto_conformances = 0
ivar_total = 0; prop_total = 0
mle = collections.Counter()
in_ml = 0; outside = []
ivar_offsets = []
for cva in classes:
    db = dp(cva + 32)
    if not isinstance(db, int): continue
    ro = db & ~7
    bm = dp(ro + 32); bp = dp(ro + 40); iv = dp(ro + 48); pr = dp(ro + 64)
    if isinstance(bm, int):
        if ML_LO <= bm < ML_HI: in_ml += 1
        else: outside.append(bm)
        fl = u32(bm)
        buckets['has-method-list'] += 1
        if fl is not None: mle[(fl >> 2) & 0xfffc] += 1
    else:
        buckets['null' if bm is None else 'bind'] += 1
    if isinstance(bp, int) and bp:
        n = u32(bp + 4)
        proto_conformances += n or 0
    if isinstance(iv, int) and iv:
        n = u32(iv + 4)
        if n and n < 5000:
            ivar_total += n
            for k in range(n):
                p = dp(iv + 8 + k * 8)
                if isinstance(p, int) and p:
                    op = dp(p)          # ivar_t.offset is a POINTER to the offset
                    if isinstance(op, int):
                        v = u32(op)
                        if v is not None: ivar_offsets.append(v)
    if isinstance(pr, int) and pr:
        prop_total += u32(pr + 4) or 0

print(f"\nclasses with a method list: {buckets['has-method-list']}  null: {buckets['null']}  bind: {buckets['bind']}")
print(f"  of those, pointing INTO encrypted __objc_methlist: {in_ml}   pointing elsewhere: {len(outside)}")
for b in outside[:10]:
    seg = next((s[0] for s in segments if s[1] <= b < s[1] + s[2]), '?')
    print(f"    method list @{b:#x} in {seg}")
print(f"  relative method-list entries implied: {ML['size']//12} (12-byte entsize)")
print(f"  entsize histogram: {dict(mle)}")
print(f"protocol conformances: {proto_conformances}")
print(f"ivars {ivar_total}  properties {prop_total}")
if ivar_offsets:
    lo = collections.Counter(ivar_offsets)
    print(f"  distinct ivar offsets: {len(lo)}, max {max(ivar_offsets)}, most common {lo.most_common(6)}")

# ---------- cipher mode test ----------
print("\n--- cipher mode test on crypt range ---")
seg = data[cstart:cend]
blocks = [seg[i:i+16] for i in range(0, len(seg) - 16, 16)]
uniq = len(set(blocks))
print(f"16-byte blocks {len(blocks)}  unique {uniq}  duplicates {len(blocks)-uniq}")
print("  -> ECB would show mass duplicates (padding, repeated prologues); CBC/chained shows ~none")
# cross-file correlation with SC_Info
import os
for f in ['LazyLighting.supp', 'LazyLighting.supf', 'LazyLighting.v4.supp', 'LazyLighting.v5.supf']:
    p = '/tmp/ll-re/Payload/LazyLighting.app/SC_Info/' + f
    b = open(p, 'rb').read()
    cnt = collections.Counter(b); H = -sum((c/len(b))*math.log2(c/len(b)) for c in cnt.values())
    zero = b.count(0)
    print(f"  {f:<24} {len(b):>8} bytes  H={H:.3f}  zeros={zero}  "
          f"len-219136={len(b)-219136}  hexok={all(chr(x) in '0123456789abcdef' for x in b[:4])}")
    # does the payload look like a bitmap of blocks?
    print(f"    head: {b[:48].hex()}")

# ---------- plaintext float-table hunt in __DATA / __DATA_CONST __const ----------
print("\n--- float/double runs of 6+ in plaintext data sections ---")
for key in [('__DATA', '__data'), ('__DATA_CONST', '__const'), ('__DATA', '__const')]:
    s = sections.get(key)
    if not s: continue
    blob = data[s['offset']:s['offset'] + s['size']]
    runs = []
    i = 0
    n = len(blob)
    while i + 4 <= n:
        v = struct.unpack_from('<f', blob, i)[0]
        if v == v and 0.0 <= v <= 4.0 and (v != 0.0 or True):
            j = i; seq = []
            while j + 4 <= n:
                w = struct.unpack_from('<f', blob, j)[0]
                if w == w and -1000.0 <= w <= 1000.0 and abs(w) != float('inf'):
                    seq.append(round(w, 5)); j += 4
                else:
                    break
                if len(seq) > 400: break
            if len(seq) >= 6 and len(set(seq)) >= 4:
                runs.append((i, seq[:14]))
                i = j
            else:
                i += 4
        else:
            i += 4
    print(f"  {key[0]}.{key[1]}: {len(runs)} float runs >=6")
    for r in runs[:8]:
        print(f"    @{s['offset']+r[0]:#x} {r[1]}")
