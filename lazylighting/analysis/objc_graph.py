#!/usr/bin/env python3
"""Recover the nameless class graph: chained-fixup aware reads of plaintext __DATA."""
import struct, sys, json, collections, bisect

PATH = sys.argv[1]
data = open(PATH, 'rb').read()
ncmds = struct.unpack_from('<I', data, 16)[0]

sections = {}
segments = []
fstarts_blob = None
dylib_names = []
off = 32
for _ in range(ncmds):
    cmd, cmdsize = struct.unpack_from('<II', data, off)
    if cmd == 0x19:  # SEGMENT_64
        segname, vmaddr, vmsize, fileoff, filesize, maxprot, initprot, nsects, sflags = \
            struct.unpack_from('<16sQQQQiiII', data, off + 8)
        segments.append((segname.rstrip(b'\0').decode(), vmaddr, vmsize, fileoff, filesize))
        so = off + 72
        for _s in range(nsects):
            sn, sgn, addr, size, soff, align, reloff, nreloc, fl, r1, r2, r3 = \
                struct.unpack_from('<16s16sQQIIIIIIII', data, so)
            sections[(sgn.rstrip(b'\0').decode(), sn.rstrip(b'\0').decode())] = \
                dict(addr=addr, size=size, offset=soff)
            so += 80
    elif cmd == 0x26:  # FUNCTION_STARTS
        foff, fsize = struct.unpack_from('<II', data, off + 8)
        fstarts_blob = data[foff:foff + fsize]
    elif cmd in (0xc, 0x8000001f, 0x18, 0x80000023):  # LOAD/LOAD_WEAK/REEXPORT/LAZY DYLIB
        noff = struct.unpack_from('<I', data, off + 8)[0]
        nm = data[off + noff:data.index(b'\0', off + noff)].decode()
        dylib_names.append(nm)
    off += cmdsize

IMAGE_BASE = min(s[1] for s in segments if s[1] > 0)
print(f"image base {IMAGE_BASE:#x}  dylibs linked: {len(dylib_names)}")

def va2off(va):
    for name, vmaddr, vmsize, fileoff, filesize in segments:
        if fileoff and vmaddr <= va < vmaddr + filesize:
            return fileoff + (va - vmaddr)
    return None

def raw(va, n):
    o = va2off(va)
    if o is None or o + n > len(data): return None
    return data[o:o + n]

def decode_ptr(va):
    """Decode a 64-bit chained-fixup pointer stored at va. Returns VA or None (bind/unreadable)."""
    b = raw(va, 8)
    if not b: return None
    v = struct.unpack('<Q', b)[0]
    if v == 0: return None
    if v & (1 << 63):          # bind: target is an import ordinal
        return ('bind', v & 0xFFFFFF)
    target = v & 0xFFFFFFFFF   # 36-bit target
    high8 = (v >> 36) & 0xFF
    p = (high8 << 56) | target
    if p < IMAGE_BASE:         # DYLD_CHAINED_PTR_64_OFFSET: target is file-vm offset
        p += IMAGE_BASE
    return p

def u32(va):
    b = raw(va, 4)
    return struct.unpack('<I', b)[0] if b else None

def uleb(blob):
    out = []; val = 0; shift = 0
    for b in blob:
        val |= (b & 0x7f) << shift
        if b & 0x80: shift += 7
        else:
            if val == 0: break
            out.append(val); val = 0; shift = 0
    return out

TEXT = sections[('__TEXT', '__text')]['addr']
starts = []; acc = TEXT
for d in uleb(fstarts_blob):
    acc += d; starts.append(acc)
sizes = [starts[i + 1] - starts[i] for i in range(len(starts) - 1)]
ss = sorted(sizes)
print(f"functions {len(starts)}  textspan {starts[-1]-starts[0]}  median {ss[len(ss)//2]} "
      f"p90 {ss[int(len(ss)*.9)]} max {ss[-1]}")
def fsize(imp):
    i = bisect.bisect_left(starts, imp)
    if i < len(starts) and starts[i] == imp and i + 1 < len(starts):
        return starts[i + 1] - starts[i]
    return None

def ptrlist(secname, seg='__DATA_CONST'):
    sec = sections.get((seg, secname)) or sections.get(('__DATA', secname))
    if not sec: return []
    out = []
    for o in range(0, sec['size'], 8):
        p = decode_ptr(sec['addr'] + o)
        if isinstance(p, int): out.append(p)
    return out

classes = ptrlist('__objc_classlist')
cats = ptrlist('__objc_catlist')
protos = ptrlist('__objc_protolist')
print(f"classlist {len(classes)}  categories {len(cats)}  protocols {len(protos)}")

rows = []
for cva in classes:
    sup = decode_ptr(cva + 8)
    databits = decode_ptr(cva + 32)
    if not isinstance(databits, int): continue
    ro = databits & ~7
    flags = u32(ro); instStart = u32(ro + 4); instSize = u32(ro + 8)
    ivarLayout = decode_ptr(ro + 16); namePtr = decode_ptr(ro + 24)
    baseMethods = decode_ptr(ro + 32); baseProtos = decode_ptr(ro + 40)
    ivars = decode_ptr(ro + 48); baseProps = decode_ptr(ro + 64)
    nmeth = rel = 0; imps = []
    if isinstance(baseMethods, int) and baseMethods:
        mfl = u32(baseMethods); cnt = u32(baseMethods + 4)
        if mfl is not None and cnt is not None and cnt < 30000:
            nmeth = cnt
            relative = bool(mfl & 0x80000000)
            entsize = (mfl >> 2) & 0xfffc
            if not entsize: entsize = 12 if relative else 24
            if relative: rel = cnt
            else:
                for k in range(cnt):
                    e = baseMethods + 8 + k * entsize
                    imp = decode_ptr(e + 16)
                    if isinstance(imp, int): imps.append(imp)
    nivar = 0; ivlist = []
    if isinstance(ivars, int) and ivars:
        cnt = u32(ivars + 4)
        if cnt and cnt < 5000:
            nivar = cnt
            for k in range(cnt):
                p = decode_ptr(ivars + 8 + k * 8)
                if isinstance(p, int) and p:
                    o_ = u32(p + 8); s_ = u32(p + 16)
                    if o_ is not None and s_ is not None: ivlist.append((o_, s_))
    nprop = 0
    if isinstance(baseProps, int) and baseProps:
        nprop = u32(baseProps + 4) or 0
    rows.append(dict(va=cva, sup=sup if isinstance(sup, int) else None, flags=flags,
                     instSize=instSize, nmeth=nmeth, rel=rel, nivar=nivar, nprop=nprop,
                     imps=imps, ivlist=ivlist, namePtr=namePtr, ro=ro))

known = {r['va'] for r in rows}
children = collections.Counter()
for r in rows:
    if r['sup'] in known: children[r['sup']] += 1
tot_meth = sum(r['nmeth'] for r in rows)
tot_rel = sum(r['rel'] for r in rows)
tot_imp = sum(len(r['imps']) for r in rows)
print(f"\nparsed {len(rows)} class_ro_t")
print(f"methods {tot_meth}  (encrypted relative-list {tot_rel}, IMP-recoverable {tot_imp})")
print(f"ivars {sum(r['nivar'] for r in rows)}  properties {sum(r['nprop'] for r in rows)}")
print(f"superclass resolved in-image: {sum(1 for r in rows if r['sup'] in known)}")

print("\n--- 12 biggest classes by method count (anonymous addresses) ---")
for r in sorted(rows, key=lambda x: -x['nmeth'])[:12]:
    code = sum(filter(None, (fsize(i) for i in r['imps'])))
    print(f"  {r['va']:#012x} meth={r['nmeth']:<5} rel={r['rel']:<5} ivar={r['nivar']:<3} "
          f"prop={r['nprop']:<3} instSize={r['instSize']:<6} own-code={code}B subs={children.get(r['va'],0)}")

print("\n--- widest base classes by direct subclass count ---")
for cva, n in children.most_common(8):
    r = next((x for x in rows if x['va'] == cva), None)
    print(f"  {cva:#012x} subs={n:<4} own methods={r['nmeth'] if r else '?'} instSize={r['instSize'] if r else '?'}")

dist = collections.Counter()
for r in rows:
    m = r['nmeth']
    b = '0' if m == 0 else '1-4' if m < 5 else '5-19' if m < 20 else '20-99' if m < 100 else '100-299' if m < 300 else '300+'
    dist[b] += 1
print("\nmethod-count distribution:", {k: dist[k] for k in ['0','1-4','5-19','20-99','100-299','300+']})

# instance-size histogram -> reveals their model layer
isz = collections.Counter()
for r in rows:
    v = r['instSize'] or 0
    b = '0' if v == 0 else '<=16' if v <= 16 else '17-64' if v <= 64 else '65-256' if v <= 256 else '257-1K' if v <= 1024 else '>1K'
    isz[b] += 1
print("instance-size distribution:", {k: isz[k] for k in ['0','<=16','17-64','65-256','257-1K','>1K']})

json.dump(dict(functions=len(starts), classes=len(rows), methods=tot_meth, relative=tot_rel,
               ivars=sum(r['nivar'] for r in rows), props=sum(r['nprop'] for r in rows),
               categories=len(cats), protocols=len(protos)),
          open('/tmp/ll-re/analysis/objc-census.json', 'w'), indent=1)
