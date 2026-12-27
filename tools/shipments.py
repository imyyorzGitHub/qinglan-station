#!/usr/bin/env python3
"""Partition this project's unencrypted Godot 4.7.2 Web export.

Keep scene data, textures and imported audio byte-for-byte. The second package is
always mounted before player input. Godot can set up the town and compile
its first frame while that last shipment is crossing the network.

Transfer the two packs in small, individually verified parts. This keeps
them within common HTTP cache limits. In a Web build index.pck and
supper.pck hold the *first* parts. The browser restores both full PCKs
in memory, so a static host needs the goods/ directory as well.
"""
from __future__ import annotations

import argparse
import collections
import hashlib
import json
import mmap
import os
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[1]
SCENES = set("""
airletter apron attic biscuit cabinet confluence courier dinghy dining firstferry flowerboat goodmorning
keepsakecity lastsummer milkround oldcoach sea_book parlour peal pressed presshands pressure
printing railway rockpool sailor signallamp silverwing skywhale summer
sunveil swallow tallybox twilight wetday windtheatre workshop
""".split())
ILLUSTRATIONS = {"move_the_sea"}
SCORES = {"kitchen","evening","coda","lee","nocturne","bunting","tealight","handinhand"}
HEADER = struct.Struct('<4sIIIIIQQ')
UINT = struct.Struct('<I')
ENTRY = struct.Struct('<QQ16sI')
Row = collections.namedtuple("Row", "name label start size digest")

def require(ok, message):
    if not ok:
        raise ValueError(message)

def index(raw):
    magic, rev, major, minor, patch, mode, anchor, table = HEADER.unpack_from(raw)
    require((magic,rev,major,minor,mode,anchor)==(b"GDPC",4,4,7,2,112),
            'Expected the plain standalone PCK from Godot 4.7')
    count, = UINT.unpack_from(raw,table)
    cursor = table + 4
    rows = {}
    for _ in range(count):
        length, = UINT.unpack_from(raw,cursor)
        cursor += 4
        label = raw[cursor:cursor+length]
        name = label.rstrip(b'\0').decode('utf8')
        cursor += length
        offset, size, stamp, flags = ENTRY.unpack_from(raw,cursor)
        cursor += ENTRY.size
        require(flags==0 and offset%16==0 and offset+size<=table-anchor and name not in rows,
                'Unexpected packed file entry '+name)
        rows[name]=Row(name,label,anchor+offset,size,stamp)
    require(cursor==len(raw),'Unexpected data after file list')
    return rows

def selection(rows):
    mesh, audio, art, later=set(), set(), set(), set()
    for name in rows:
        if not name.startswith('.godot/imported/'):
            continue
        key = Path(name).name
        base,ext=key.split('.',1)
        if base in SCENES and ext.startswith('glb-') and ext.endswith('.scn'):
            mesh.add(base)
            later.add(name)
        if base in SCORES and ext.startswith('ogg-') and ext.endswith('.oggvorbisstr'):
            audio.add(base)
            later.add(name)
        if base in ILLUSTRATIONS and ext.startswith('png-') and ext.endswith('.ctex'):
            art.add(base)
            later.add(name)
    require(mesh==SCENES and audio==SCORES and art==ILLUSTRATIONS and
            len(later)==len(mesh)+len(audio)+len(art),
            f'Missing or ambiguous stock. Scenes {SCENES-mesh}, music {SCORES-audio}, art {ILLUSTRATIONS-art}')
    return later

def family(item):
    # Keep script changes out of the blocks of Blender meshes and music.
    return {'gdc':1,'field':2,'fontdata':3,'scn':4,'ctex':5,'oggvorbisstr':6}.get(
        item.name.rsplit('.',1)[-1],0)

def emit(raw,chosen,dest):
    _,_,_,_,_,_,anchor,_ = HEADER.unpack_from(raw)
    with dest.open("wb") as out:
        out.write(raw[:anchor])
        offsets = {}
        for item in sorted(chosen,key=lambda r:(family(r),r.name)):
            out.write(b'\0'*(-out.tell()%16))
            offsets[item.name] = out.tell()-anchor
            out.write(raw[item.start:item.start+item.size])
        out.write(b'\0'*(-out.tell()%16))
        end=out.tell()
        out.write(UINT.pack(len(chosen)))
        for item in chosen:
            out.write(UINT.pack(len(item.label)))
            out.write(item.label)
            out.write(ENTRY.pack(offsets[item.name],item.size,item.digest,0))
        out.seek(32)
        out.write(struct.pack('<Q',end))
    # The two rebuilt tables must form a disjoint partition of the
    # original. Compare all payloads, not just their directory stamps.
    with dest.open('rb') as source, mmap.mmap(source.fileno(),0,access=mmap.ACCESS_READ) as copied:
        found = index(copied)
        require(len(found)==len(chosen),'Changed file count')
        for item in chosen:
            twin=found[item.name]
            require(twin.digest==item.digest and copied[twin.start:twin.start+twin.size]==raw[item.start:item.start+item.size],
                    "Resource changed: "+item.name)


# Drive HTTP transfers without relying on service workers, range requests,
# a persistent player profile, or a writable IndexedDB. Cut only between
# files, so the following block starts at a stable boundary after an edit.
LIMIT = 6 * 1024 * 1024

def boundaries(raw):
    rows=sorted(index(raw).values(),key=lambda r:r.start)
    cuts=[0]
    last=0
    for item in rows:
        section=family(item)
        if item.start>112 and (item.start+item.size-cuts[-1]>LIMIT or
                                (section!=last and (last>=1 or section>=2))):
            cuts.append(item.start)
        require(item.start+item.size-cuts[-1]<=LIMIT,
                'Oversized Web resource '+item.name)
        last=section
    # The directory contains offsets and stamps for the whole pack. A
    # change to e.g. character animation must not invalidate a music file.
    tail=HEADER.unpack_from(raw)[-1]
    if tail-cuts[-1]>65536:
        cuts.append(tail)
    return cuts+[len(raw)]

def boxes(src,first,family_name):
    parts=[]
    with src.open('rb') as f, mmap.mmap(f.fileno(),0,access=mmap.ACCESS_READ) as raw:
        cuts=boundaries(raw)
        for i,(a,b) in enumerate(zip(cuts,cuts[1:])):
            require(0<b-a<=LIMIT,'Bad block size')
            payload=raw[a:b]
            tag=hashlib.sha256(payload).hexdigest()
            path=first if i==0 else 'goods/'+family_name+'-%02d.bin'%i
            parts.append([path+'?'+tag[:24],len(payload),tag])
            dest=src.parent/path
            stage=dest.with_suffix('.partial')
            stage.write_bytes(payload)
            os.replace(stage,dest)
        verify(src.parent,parts,raw)
    src.unlink()
    return parts

def verify(folder,parts,raw):
    pos=0
    for link,length,digest in parts:
        data=(folder/link.split('?',1)[0]).read_bytes()
        require(len(data)==length and hashlib.sha256(data).hexdigest()==digest and
                raw[pos:pos+length]==data,'Transfer part does not match PCK')
        pos+=length
    require(pos==len(raw),'Incomplete Web shipment')

def ship(folder):
    main = folder/'index.pck'
    first = folder/'first.part'
    second = folder/'supper.part'
    page = folder/'index.html'
    html = page.read_text(encoding='utf-8')
    marker = '<!-- WIND:CARGO -->'
    require(html.count(marker)==1,'Re-export the Web game before splitting the shipment')
    loader = (ROOT/'web/cargo.js').read_text(encoding='utf-8')
    before = main.stat().st_size
    with main.open('rb') as f, mmap.mmap(f.fileno(),0,access=mmap.ACCESS_READ) as original:
        rows=index(original)
        later=selection(rows)
        lead=[row for name,row in rows.items() if name not in later]
        tail=[row for name,row in rows.items() if name in later]
        emit(original,lead,first)
        emit(original,tail,second)
    after=first.stat().st_size
    length=second.stat().st_size
    (folder/'goods').mkdir(exist_ok=True)
    quay=boxes(first,'index.pck','quay')
    rooms=boxes(second,'supper.pck','rooms')
    manifest=dict(primary=after,size=length,quay=quay,rooms=rooms)
    print('Web delivery:',len(quay),'town parts,',len(rooms),'room parts,',
          max(r[1] for r in quay+rooms),'bytes in the largest transfer')
    require(html.count('"index.pck":'+str(before))==1,'Missing engine preload size')
    html=html.replace('"index.pck":'+str(before),'"index.pck":'+str(after))
    require(loader.count('/*SHIPMENT*/null')==1,'Missing shipment slot')
    cargo=loader.replace('/*SHIPMENT*/null',json.dumps(manifest,separators=(',',':')))
    page.write_text(html.replace(marker,'<script>\n'+cargo+'\n</script>'),encoding='utf-8')
    print('PCK',before,'bytes,',len(rows),'verified entries,',after,'for the harbour,',length,'for rooms and outings')

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('site',type=Path)
    ship(parser.parse_args().site)
