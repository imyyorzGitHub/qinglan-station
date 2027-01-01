"""Inspect a first-party production ZIP without executing the packed scripts.

The CLI performs the platform preflight. This separate test also checks the
game's model streams, shader build, speech and entry-point dependencies.
"""
import argparse
import base64
import hashlib
from html.parser import HTMLParser
import json
from pathlib import Path, PurePosixPath
import re
import stat
import subprocess
import zipfile
import zlib

MiB=1024**2
FORMATS=".html .css .js .png .jpg .jpeg .gif .webp .svg .woff .woff2 .json".split()
TEXT=".html .js .css .json".split()


class Entry(HTMLParser):
    def __init__(self,names):
        super().__init__()
        self.names=names
        self.links=set()
        self.scripts=[]
        self.visible=[]
        self.in_js=False
        self.viewport=False
        self.body=False

    def reference(self,path):
        assert path.startswith("./") and path[2:] in self.names,path
        self.links.add(path[2:])

    def handle_starttag(self,tag,attrs):
        d=dict(attrs)
        assert tag not in ("base","iframe","frame","object","embed","form","source","video","audio")
        if tag=="body":self.body=True
        if tag=="script":
            assert "src" in d and "type" not in d and "defer" in d
            self.in_js=True
            self.scripts.append(d['src'][2:])
        if tag=="meta" and d.get("name")=="viewport":
            self.viewport="width=device-width" in d["content"]
        for k,v in attrs:
            assert not k.lower().startswith("on")
            if k=="href" and tag=="link" and d.get("rel")=="icon":
                assert v.startswith("data:image/svg+xml;base64,")
                svg=base64.b64decode(v.split(",",1)[1],validate=True)
                assert svg.startswith(b"<svg") and len(svg)<2048
                assert not re.search(br"<script|\shref=|\bon\w+=",svg,re.I)
            elif k in ("src","href","xlink:href"):self.reference(v)
            assert "javascript:" not in (v or "").lower()

    def handle_endtag(self,tag):
        if tag=="script":self.in_js=False
        if tag=="body":self.body=False

    def handle_data(self,txt):
        if self.in_js:assert not txt.strip()
        if self.body:self.visible.append(txt)


def check_references(data,n):
    """Each record either introduces one item or reuses a preceding one."""
    refs=len(data)//2
    seen=0
    for index in range(refs):
        back=data[index]+256*data[refs+index]
        assert back<=seen
        seen+=int(back==0)
    assert seen==n,(seen,n)


def inspect_bundle(src):
    size=src.stat().st_size
    assert 0<size<=10*MiB
    with zipfile.ZipFile(src) as z:
        names=z.namelist()
        assert len(names)<=2000 and names==sorted(set(names))
        assert [k for k in names if k.endswith(".html")]==["index.html"]
        raw=sum(i.file_size for i in z.infolist())
        assert raw<=30*MiB
        text=0
        for item in z.infolist():
            key=item.filename
            path=PurePosixPath(key)
            assert not (item.flag_bits&1) and not path.is_absolute()
            assert len(path.parts)==1 and not key.startswith(".")
            assert not re.search(r'[^a-z0-9._-]',key)
            assert path.suffix in FORMATS and item.file_size
            assert not stat.S_ISLNK(item.external_attr>>16)
            if path.suffix in TEXT:
                text+=item.file_size
                assert item.file_size<=2*MiB
        assert z.testzip() is None
        page=Entry(names)
        page.feed(z.read("index.html").decode())
        assert page.viewport and "风铃面包房" in ''.join(page.visible)
        assert len(set(page.scripts))==len(page.scripts)
        assert page.scripts[:2]==['cargo01.js','harbour.js']
        assert page.scripts.count('harbour.js')==1
        css=z.read("sea.css").decode()
        assert "@import" not in css
        assert not re.search(r"#[a-fA-F0-9]{4}(?:[a-fA-F0-9]{4})?\b",css),"alpha hex needs Chromium 62"
        for link in re.findall(r"url\(([^)]+)\)",css):page.reference(link.strip("'\" "))
        program=z.read("harbour.js").decode()
        assert not re.search(r"Pocket\b|extendProbe|renderNow|requestIdleCallback\(",program)
        assert not re.search(r"\b(?:eval|fetch|importScripts|openDatabase|postMessage|import)\s*\(",program)
        assert not re.search(r"\b(?:Function|WebSocket|XMLHttpRequest|EventSource|WebAssembly|localStorage|sessionStorage|indexedDB|Worker)\b",program)
        assert not re.search(r"\b(?:window|document)\.(?:location|cookie|open)\b",program)
        for key in ("sky","canopy","meadow","ochre","headland","copse","island","porch"):
            assert key in program
            page.reference('./'+key+'.webp')
            assert z.read(key+'.webp')[8:12]==b'WEBP'
        assert z.read('seal.woff2')[:4]==b'wOF2'
        assert page.links==set(names)-{"index.html"},set(names)-page.links-{"index.html"}
        cargo={}
        blobs=[]
        for key in page.scripts:
            if key=="harbour.js":continue
            assert re.fullmatch(r"cargo\d+.js",key)
            for line in z.read(key).decode().splitlines():
                if key=="cargo01.js" and line=="window.Tides=Object.create(null);":continue
                match=re.fullmatch(r'window\.Tides\["([A-Za-z0-9_-]+)"\]=(.*);',line)
                assert match,(key,line[:64])
                name,value=match.groups()
                assert name not in cargo
                cargo[name]=json.loads(value)
        deck=cargo['deck']
        audio={k[2:] for k in cargo if k.startswith("s_")}
        stereo=set("dawn kitchen evening coda nocturne bunting porcelain harbor mill hearth".split())
        if "SunCake" in deck["meshes"]:
            assert not ({"ToyFoot", "Engine", "CoachCase"} & set(deck["meshes"]))
            assert "porcelain" not in audio
            stereo.remove("porcelain")
            assert not re.search(r"data:audio/|createObjectURL|new Audio\(",program)
            reels=cargo["reels"]
            assert reels["rate"]==48000 and reels["lap"]==3840
            assert set(reels["sheets"])==stereo
            for song,parts in reels["sheets"].items():
                assert all(48000<n<=6*48000 for n in parts)
                stereo.update(f"{song}_{j}" for j in range(1,len(parts)))
            assert size < 10_000_000, "seaside volume exceeds its decimal 10 MB budget"
        assert stereo<=audio
        extra={"reels"} if "SunCake" in deck["meshes"] else set()
        assert set(cargo)=={'deck','steps','volumes'}|extra|set(deck['meshes'])|{'s_'+k for k in audio}
        for key,record in cargo.items():
            if key in ('deck','volumes','reels'):continue
            spans=record if key.startswith('s_') else record[1]
            decoded=[base64.b64decode(chunk,validate=True) for chunk in spans]
            assert all(len(part)%3==0 for part in decoded[:-1])
            if key.startswith("s_"):assert sum(map(len,decoded))<=MiB
            blobs.extend(map(len,decoded))
            data=b''.join(decoded)
            if key.startswith('s_'):
                assert data.startswith(b'OggS') and b'OpusHead' in data[:96]
                header=data.index(b'OpusHead')
                assert data[header+9]==(2 if key[2:] in stereo else 1)
                assert int.from_bytes(data[header+12:header+16],"little")==48000
            else:
                payload=zlib.decompress(data,-15)
                assert len(payload)==record[0]
                if key=="steps":
                    n=sum(a*(4*len(deck["bones"])+3*len(shift))*2 for a,_,_,shift in deck["motion"].values())
                else:
                    nv,ni,_,_,fmt,m=deck['meshes'][key]
                    assert 0<m<=nv<=65535 and ni%3==0 and ni>0
                    n=m*(11+3*(fmt&1)+2*(fmt&2))
                    if m<nv:
                        check_references(payload[n:n+nv*2],m)
                        n+=nv*2
                    n+=(nv+ni)*2
                    check_references(payload[-2*ni:],nv)
                assert record[0]==n,(key,n)
        assert max(blobs)<=100*1024
        voices={info[0] for group in deck["voices"].values() for info in group.values()}
        assert voices<=audio and len(audio)>=100 and len(voices)>=14
        check="""const src=require("fs").readFileSync(0,"utf8");
require("acorn").parse(src,{ecmaVersion:2017,sourceType:"script"});
"""
        subprocess.run(["node","-e",check],input=program,text=True,check=True)
    return dict(sha256=hashlib.sha256(src.read_bytes()).hexdigest(),files=len(names),compressed=size,
        decompressed=raw,script_style_and_text=text,compressed_spare=10*MiB-size,
        largest_chunk_decoded=max(blobs),models=len(deck["meshes"]),joints=len(deck["bones"]),
        clips=len(deck["motion"]),sounds=len(audio),mandarin=len(voices),
        advisory="Measure parse cost and device memory: over 2 MiB ZIP or 5 MiB text" if size>2*MiB or text>5*MiB else None)


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("archive",type=Path)
    args=parser.parse_args()
    print(json.dumps(inspect_bundle(args.archive),indent=2))
