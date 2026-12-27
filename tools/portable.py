"""Bundle a trusted Windbell Web export into one self-contained desktop HTML file.

    python3 tools/portable.py build/site Windbell-Offline.html
    python3 tools/portable.py Windbell-0.1.0-Web.zip Windbell-Offline.html

Uses only the Python standard library, portable.js beside this file and the
Godot Web release. Runs locally. It processes the source in memory, never
extracts paths from the archive and refuses to replace an existing destination.
"""
import argparse
import base64
import gzip
import hashlib
import html
import json
import os
import re
import shutil
import tempfile
from contextlib import contextmanager
from pathlib import Path
from zipfile import Path as ArchivePath, ZipFile

SITE = "Windbell-Web/build/site/"
LOADER = Path(__file__).with_name("portable.js")
CSP = """<meta http-equiv="Content-Security-Policy" content="connect-src blob:; base-uri 'none'; object-src 'none'; form-action 'none'">"""
RECEIVE = """    function receive(pack,size,lanes,onProgress,onProblem,onDone){
        let cancelled=false;
        const first=performance.now();
        WindbellPocket.unpack(pack,size,onProgress).then(bytes=>{
            if(!cancelled)onDone({bytes,elapsed:performance.now()-first});
        }).catch(error=>{if(!cancelled)onProblem(error);});
        return ()=>{cancelled=true;};
    }
"""


def once(text, old, new):
    if text.count(old) != 1:
        raise ValueError("This export has a different loader: " + old[:65])
    return text.replace(old, new)


def between(text, start, end, replacement):
    a = text.index(start)
    return text[:a] + replacement + text[text.index(end, a + len(start)):]


def digest(data):
    return hashlib.sha256(data).hexdigest()


def encode(data):
    return base64.b64encode(data).decode("ascii")


def script(source, key=""):
    if "</script" in source.lower():
        raise ValueError("Unsafe inline script")
    tag = f' type="text/plain" id="{key}"' if key else ""
    return f"<script{tag}>\n{source}\n</script>\n"


def engine(js):
    # This Godot 4.7.2 export is single-threaded. Keep the original WebAssembly
    # API and both audio worklets. Substitute in-memory sources for their URLs.
    for name, key in [("audio", "sound"), ("audio.position", "space")]:
        js = once(js, "return `${loadPath}." + name + ".worklet.js`;",
                  "return WindbellPocket.script('windbell-" + key + "');")
    return once(js, "loadPromise = preloader.loadPromise(`${loadPath}.wasm`, size, true);",
                "loadPromise = WindbellPocket.response();")


def adapt(page):
    page = once(page, '<meta charset="utf-8">', '<meta charset="utf-8">\n' + CSP)
    page = between(page, "// Reassemble two standard Godot PCKs", "    const info=",
                   "// Two in-memory Godot packs, exactly as exported.\n(()=>{\n")
    page = between(page, "    // This function can run in a dedicated worker",
                   "    window.windbellShipment=", RECEIVE)
    page = between(page, "        function wait(kind,error,resume)", "        function stage()",
                   "        function wait(kind,error){fail(error);}\n")
    page = once(page, "window.windbellShipment=(engine,config,show,retry,fatal)=>{",
                "window.windbellShipment=async(engine,config,show,retry,fatal)=>{\n"
                "        try{await WindbellPocket.prepare();}catch(e){fatal(e);return;}")
    page = once(page, "const p=Math.floor((port+room)*96/total);",
                "const p=24+Math.floor((port+room)*72/total);")
    page = once(page, "failed=false,shown=0;", "failed=false,shown=22;")
    page = between(page, "    $('msg').innerText=location.protocol==='file:'?", "\n",
                   "    $('msg').innerText='行李没能打开。请下载完整的单文件，"
                   "用支持 WebGL 2 的新版桌面浏览器重试。';")
    return page


@contextmanager
def site(source):
    if source.is_dir():
        yield source.resolve()
    else:
        with ZipFile(source) as book:
            yield ArchivePath(book, at=SITE)


def build(root, out):
    def raw(name):
        if not re.fullmatch(r"(?:goods/|licenses/)?[a-zA-Z0-9][a-zA-Z0-9_.-]*", name):
            raise ValueError("Unexpected package name")
        src = root / name
        if isinstance(root, Path) and not src.resolve().is_relative_to(root):
            raise ValueError("Package is outside the Web export")
        return src.read_bytes()

    def read(name):
        return raw(name).decode("utf-8")

    page = adapt(read("index.html"))
    info = json.loads(re.search(r"const info=({.+});", page)[1])
    wasm = raw("index.wasm")
    parts = [("index.wasm", len(wasm), digest(wasm))]
    for cargo, capacity in [("quay", "primary"), ("rooms", "size")]:
        if sum(item[1] for item in info[cargo]) != info[capacity]:
            raise ValueError("Incomplete package listing")
        for url, length, checksum in info[cargo]:
            parts.append((url.split("?")[0], length, checksum))
    names = {part[0] for part in parts}
    if len(parts) != len(names):
        raise ValueError("Repeated package")
    loader = once(LOADER.read_text(encoding="utf-8"), "/*PARTS*/0", str(len(parts)))
    loader = once(loader, "/*WASMINFO*/0", f'{len(wasm)},"{parts[0][2]}"')
    del wasm
    intro = between(read("firstlight.js"), "    const response=await fetch('sill.bin'",
                    "    if(stopped)return;",
                    "    const bytes=Uint8Array.from(atob('" + encode(raw("sill.bin")) +
                    "'),c=>c.charCodeAt(0)).buffer;\n")
    prelude = (script(intro, "windbell-eaves") +
               script(read("index.audio.worklet.js"), "windbell-sound") +
               script(read("index.audio.position.worklet.js"), "windbell-space") +
               script(loader))
    page = once(page, "<script>\n(()=>{\n    const gate=",
                prelude + "<script>\n(()=>{\n    const gate=")
    page = once(page, re.search(r"new Worker\('firstlight\.js\?[0-9a-f]+'\)", page)[0],
                "new Worker(WindbellPocket.script('windbell-eaves'))")
    for filename, mime in [("morning.ttf", "font/ttf"), ("harbour.jpg", "image/jpeg")]:
        original = re.search(r"url\(" + re.escape(filename) + r"\?[0-9a-f]+\)", page)[0]
        page = once(page, original, "url(data:" + mime + ";base64," + encode(raw(filename)) + ")")
    for icon in ("index.icon.png", "index.apple-touch-icon.png"):
        page = once(page, 'href="' + icon + '"', 'href="data:image/png;base64,' + encode(raw(icon)) + '"')
    page = once(page, '<script src="index.js"></script>', script(engine(read("index.js"))))
    split = page.index("<script>\n'use strict';\nconst config=")
    out.write(page[:split].encode())
    # Leave all original notices available in the document, without executing
    # or rendering their contents on the loading screen.
    notices = sorted("licenses/" + i.name for i in (root / "licenses").iterdir() if i.is_file())
    if len(notices) < 7:
        raise ValueError("Missing licence files")
    out.write(b'<template id="windbell-licences"><pre>\n')
    for name in notices:
        notice = name + "\n\n" + read(name) + "\n\n"
        out.write(html.escape(notice).encode())
    out.write(b'</pre></template>\n')
    for number, (name, length, checksum) in enumerate(parts, 1):
        data = raw(name)
        if len(data) != length or digest(data) != checksum:
            raise ValueError("Incomplete or damaged package: " + name)
        compressed = gzip.compress(data, compresslevel=6, mtime=0)
        flag = int(len(compressed) < len(data))
        out.write((f'<script type="application/octet-stream" data-name="{html.escape(name)}" '
                   f'data-gzip="{flag}">').encode())
        out.write(base64.b64encode(compressed if flag else data))
        out.write(b'</script><script>WindbellPocket.take();</script>\n')
        print(f"{number:2}/{len(parts)} {name} {length:,} bytes", flush=True)
        del data, compressed
    out.write(page[split:].encode())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="build/site folder or internal Windbell Web ZIP")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    if args.output.suffix.lower() != ".html":
        parser.error("Choose an output name ending in .html")
    if args.output.exists() or args.output.is_symlink():
        parser.error("Choose a new filename")
    with tempfile.TemporaryDirectory(dir=args.output.parent) as tmp:
        staging = Path(tmp) / "bundle.html"
        with site(args.source) as root, staging.open("xb") as out:
            build(root, out)
        try:
            os.link(staging, args.output)
        except FileExistsError:
            raise
        except OSError:
            # FAT and similar filesystems may not support hard links.
            with staging.open("rb") as src, args.output.open("xb") as out:
                shutil.copyfileobj(src, out, 1048576)
    print(f"Saved {args.output.name} ({args.output.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
