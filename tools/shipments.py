#!/usr/bin/env python3
"""Partition this project's unencrypted Godot 4.7.2 Web export.

Keep scene data and imported audio byte-for-byte. The second package is
always mounted before player input. Godot can set up the town and compile
its first frame while that last shipment is crossing the network.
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
airletter apron attic cabinet confluence courier dinghy dining firstferry flowerboat
keepsakecity lastsummer milkround parlour peal pressed presshands pressure
printing railway rockpool sailor signallamp silverwing skywhale summer
sunveil swallow tallybox twilight wetday windtheatre workshop
""".split())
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
    mesh, audio, later=set(), set(), set()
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
    require(mesh==SCENES and audio==SCORES and len(later)==len(mesh)+len(audio),
            f'Missing or ambiguous stock. Scenes {SCENES-mesh}, music {SCORES-audio}')
    return later

def emit(raw,chosen,dest):
    _,_,_,_,_,_,anchor,_ = HEADER.unpack_from(raw)
    with dest.open("wb") as out:
        out.write(raw[:anchor])
        offsets = {}
        for item in sorted(chosen,key=lambda r:r.start):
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
    with second.open('rb') as f:
        digest=hashlib.file_digest(f,'sha256').hexdigest()
    manifest=dict(primary=after,size=length,sha256=digest,url="supper.pck?"+digest[:16])
    require(html.count('"index.pck":'+str(before))==1,'Missing engine preload size')
    html=html.replace('"index.pck":'+str(before),'"index.pck":'+str(after))
    require(loader.count('/*SHIPMENT*/null')==1,'Missing shipment slot')
    cargo=loader.replace('/*SHIPMENT*/null',json.dumps(manifest,separators=(',',':')))
    page.write_text(html.replace(marker,'<script>\n'+cargo+'\n</script>'),encoding='utf-8')
    os.replace(second,folder/'supper.pck')
    os.replace(first,main)
    print('PCK',before,'bytes,',len(rows),'verified entries,',after,'for the harbour,',length,'for rooms and outings')

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('site',type=Path)
    ship(parser.parse_args().site)
